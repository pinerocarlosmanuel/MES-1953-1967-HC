// Simulador del Cine Histórico Inmersivo (WebAssembly / TinyGo).
//
// Un único buffer de frame compartido con JavaScript (zero-copy) donde Go
// calcula TODO y JS solo renderiza con Three.js.
//
// Exports (ver cine_engine.js):
//   init_sim()
//   setAspect(aspect float32)
//   addBeat(envPtr *uint8, envLen, shot, talkChar int32, duration float32, isQuiz int32)
//   setBeat(idx int32)
//   step_sim(dt float32)
//   getBufferPointer() int32 / getBufferLength() int32
//   getCharCount() int32 / getCharBonePointer(i int32) int32 / getCharStyle(i int32) int32
//   getSkinGeomPointer() int32 / getSkinGeomLength() int32
//   generateTexture(id, size int32, br,bg,bb,mr,mg,mb,vr,vg,vb uint8, seed int32)
//   getTexPointer() int32 / getTexLength() int32
//   buildModel(id int32, scale, w, h, d, length float32, seed int32)
//   getModelPointer() int32 / getModelLength() int32

package main

import (
	"unsafe"
)

var (
	frameBuf    []float32
	fd          *FrameData
	boneBuf     []float32
	skinGeomBuf []float32
	texBuf      []uint8
	modelBuf    []float32
	modelLen    int32
	texLen      int32

	director *Director
	player   *Player
	simTime  float32
)

const (
	TexTypes = "brick stone wood sand grass concrete marble waterFoam tileGrid canvasBump"
)

func texTypeName(id int32) string {
	switch id {
	case 0: return "brick"
	case 1: return "stone"
	case 2: return "wood"
	case 3: return "sand"
	case 4: return "grass"
	case 5: return "concrete"
	case 6: return "marble"
	case 7: return "waterFoam"
	case 8: return "tileGrid"
	case 9: return "canvasBump"
	}
	return "stone"
}

func modelTypeName(id int32) string {
	switch id {
	case 0: return "palm"
	case 1: return "tree"
	case 2: return "tree_cone"
	case 3: return "building"
	case 4: return "boat"
	case 5: return "fortress_wall"
	case 6: return "fortress_tower"
	case 7: return "palace_column"
	case 8: return "school_desk"
	}
	return "building"
}

//export init_sim
func init_sim() {
	frameBuf = make([]float32, BufferFloats)
	fd = NewFrameData(frameBuf)
	boneBuf = make([]float32, MaxChars*NumBones*16)
	skinGeomBuf = make([]float32, 200000)
	texBuf = make([]uint8, 256*256*4)
	modelBuf = make([]float32, 600000)
	director = NewDirector()
	player = NewPlayer(nil)
	simTime = 0
}

//export setAspect
func setAspect(aspect float32) {
	if director != nil {
		director.SetAspect(aspect)
	}
}

//export addBeat
func addBeat(envPtr *uint8, envLen, shot, talkChar int32, duration float32, isQuiz int32) {
	env := readString(envPtr, envLen)
	b := BeatInfo{Env: env, Shot: ShotType(shot), TalkChar: int(talkChar), Duration: duration, IsQuiz: isQuiz != 0}
	player.beats = append(player.beats, b)
}

//export setBeat
func setBeat(idx int32) {
	if player != nil && int(idx) < len(player.beats) {
		player.idx = int(idx)
		player.timer = 0
	}
}

//export step_sim
func step_sim(dt float32) {
	if director == nil || player == nil {
		return
	}
	idx, changed := player.Update(dt)
	if changed {
		beat := player.Current()
		director.SetEnvironment(beat.Env)
		director.SetBeat(idx, beat.Shot, beat.TalkChar)
		if beat.Shot == ShotBoom {
			director.AddShake(1.0)
		}
	}
	director.Update(dt, simTime)

	// Escribir frame
	fd.SetFrameID(uint32(idx))
	fd.SetBeatIndex(int32(idx))
	fd.SetDT(dt)
	fd.SetSimTime(simTime)

	vm := director.CamView()
	pm := director.CamProj()
	fd.SetViewMatrix(vm)
	fd.SetProjMatrix(pm)
	p := director.CamPos(); t := director.CamTarget(); u := director.CamUp()
	fd.SetCamPos(p[0], p[1], p[2])
	fd.SetCamTarget(t[0], t[1], t[2])
	fd.SetCamUp(u[0], u[1], u[2])

	env := director.envType
	WriteLighting(fd, env)
	WriteSky(fd, env)

	sun := GetSunPosition(env)
	UpdateShaderWater(fd, simTime, sun, true)
	UpdateShaderGrass(fd, simTime, 0.6)
	UpdateShaderCloth(fd, simTime, [3]uint8{0xc9, 0x1c, 0x1c})
	UpdateShaderGodRay(fd, [2]float32{0.5, 0.5}, 0.6, 0.9, 0.5, 0.96, 30)

	// Huesos de personajes -> boneBuf
	for i := 0; i < director.CharCount(); i++ {
		base := i * NumBones * 16
		director.WriteBones(i, boneBuf[base:base+NumBones*16])
	}

	director.UpdateInstances(fd, simTime)

	simTime += dt
}

//export getBufferPointer
func getBufferPointer() int32 {
	return int32(uintptr(unsafe.Pointer(&frameBuf[0])))
}

//export getBufferLength
func getBufferLength() int32 {
	return int32(len(frameBuf))
}

//export getCharCount
func getCharCount() int32 {
	if director == nil {
		return 0
	}
	return int32(director.CharCount())
}

//export getCharBonePointer
func getCharBonePointer(i int32) int32 {
	base := int(i) * NumBones * 16
	return int32(uintptr(unsafe.Pointer(&boneBuf[base])))
}

//export getCharStyle
func getCharStyle(i int32) int32 {
	if director == nil {
		return 0
	}
	return int32(director.CharStyle(int(i)))
}

//export getSkinGeomPointer
func getSkinGeomPointer() int32 {
	return int32(uintptr(unsafe.Pointer(&skinGeomBuf[0])))
}

//export getSkinGeomLength
func getSkinGeomLength() int32 {
	geo := CreateSkinnedGeometry()
	n := len(geo.Positions) / 3
	ni := geo.IndexCount
	// Pack: [nVerts, nIdx, positions, normals, uvs, skinIndex(4), skinWeight(4), indices]
	off := 0
	modelBuf[off] = float32(n); off++
	modelBuf[off] = float32(ni); off++
	copy(modelBuf[off:off+n*3], geo.Positions); off += n * 3
	copy(modelBuf[off:off+n*3], geo.Normals); off += n * 3
	copy(modelBuf[off:off+n*2], geo.UVs); off += n * 2
	for v := 0; v < n; v++ {
		modelBuf[off] = float32(geo.SkinIndex[v*4])
		modelBuf[off+1] = float32(geo.SkinIndex[v*4+1])
		modelBuf[off+2] = float32(geo.SkinIndex[v*4+2])
		modelBuf[off+3] = float32(geo.SkinIndex[v*4+3])
		off += 4
	}
	copy(modelBuf[off:off+n*4], geo.SkinWeight); off += n * 4
	for v := 0; v < ni; v++ {
		modelBuf[off] = float32(geo.Indices[v])
		off++
	}
	return int32(off)
}

//export generateTexture
func generateTexture(id, size int32, br, bg, bb, mr, mg, mb, vr, vg, vb uint8, seed int32) {
	cfg := TextureConfig{
		Type:        texTypeName(id),
		Size:        int(size),
		BaseColor:   [3]uint8{br, bg, bb},
		MortarColor: [3]uint8{mr, mg, mb},
		VeinColor:   [3]uint8{vr, vg, vb},
		Seed:        int(seed),
	}
	tex := GenerateTexture(cfg)
	copy(texBuf, tex.Data)
	texLen = int32(len(tex.Data))
}

//export getTexPointer
func getTexPointer() int32 {
	return int32(uintptr(unsafe.Pointer(&texBuf[0])))
}

//export getTexLength
func getTexLength() int32 {
	return texLen
}

//export buildModel
func buildModel(id int32, scale, w, h, d, length float32, seed int32) int32 {
	cfg := ModelConfig{
		Type:   modelTypeName(id),
		Scale:  scale,
		Width:  w,
		Height: h,
		Depth:  d,
		Length: length,
		Seed:   int(seed),
	}
	mesh := BuildModel(cfg)
	n := len(mesh.Positions) / 3
	ni := mesh.IndexCount
	off := 0
	modelBuf[off] = float32(n); off++
	modelBuf[off] = float32(ni); off++
	copy(modelBuf[off:off+n*3], mesh.Positions); off += n * 3
	copy(modelBuf[off:off+n*3], mesh.Normals); off += n * 3
	copy(modelBuf[off:off+n*2], mesh.UVs); off += n * 2
	for v := 0; v < ni; v++ {
		modelBuf[off] = float32(mesh.Indices[v])
		off++
	}
	modelLen = int32(off)
	return modelLen
}

//export getModelPointer
func getModelPointer() int32 {
	return int32(uintptr(unsafe.Pointer(&modelBuf[0])))
}

//export getModelLength
func getModelLength() int32 {
	return modelLen
}

func readString(ptr *uint8, length int32) string {
	if ptr == nil || length <= 0 {
		return ""
	}
	b := make([]byte, length)
	base := uintptr(unsafe.Pointer(ptr))
	for i := int32(0); i < length; i++ {
		b[i] = *(*uint8)(unsafe.Pointer(base + uintptr(i)))
	}
	return string(b)
}

func main() {}
