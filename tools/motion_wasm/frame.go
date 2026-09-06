// frame.go - Layout unificado de datos por frame (zero-copy)
// JS lee directamente del buffer WASM: wasm.GetFrameData() -> Float32Array

package main

const (
	// Offsets en el buffer principal (float32)
	OffsetFrameID   = 0
	OffsetBeatIndex = 1
	OffsetDT        = 2
	OffsetSimTime   = 3

	// Cámara
	OffsetViewMatrix = 4   // 16 floats
	OffsetProjMatrix = 20  // 16 floats
	OffsetCamPos     = 36  // 3
	OffsetCamTarget  = 39  // 3
	OffsetCamUp      = 42  // 3

	// Luces (4 luces x 12 floats = 48)
	OffsetLights = 45

	// Sky (14 floats)
	OffsetSky = 92 // top(3), horizon(3), bottom(3), sunPos(3), sunSize(1), exposure(1) = 14

	// Huesos (18 x 16 = 288)
	OffsetBones = 106

	// Shaders
	OffsetShaderWater  = 394 // 14: uTime, useWasmWaves, deepRGB(3), shallowRGB(3), foamRGB(3), sunDir(3)
	OffsetShaderGrass  = 408 // 8: uTime, wind, baseRGB(3), tipRGB(3)
	OffsetShaderCloth  = 416 // 5: uTime, waveAmp, colorRGB(3)
	OffsetShaderGodRay = 421 // 8: lightX, lightY, intensity, density, weight, decay, samples, _pad

	// Instancias dinámicas (resto del buffer)
	OffsetInstances = 429

	// Tamaños
	SizeViewMatrix   = 16
	SizeProjMatrix   = 16
	SizeCamPos       = 3
	SizeCamTarget    = 3
	SizeCamUp        = 3
	SizeLights       = 48
	SizeSky          = 14
	SizeBones        = 288
	SizeShaderWater  = 14
	SizeShaderGrass  = 8
	SizeShaderCloth  = 5
	SizeShaderGodRay = 8

	FrameHeaderSize = OffsetInstances // 429
	BufferFloats    = 32768
	MaxInstances    = (BufferFloats - FrameHeaderSize) / 8 // 8 floats/instancia
)

// FrameData da acceso tipado al buffer compartido
type FrameData struct {
	buf []float32
}

func NewFrameData(buf []float32) *FrameData {
	return &FrameData{buf: buf}
}

func (f *FrameData) SetFrameID(id uint32)   { f.buf[OffsetFrameID] = float32(id) }
func (f *FrameData) SetBeatIndex(b int32)   { f.buf[OffsetBeatIndex] = float32(b) }
func (f *FrameData) SetDT(dt float32)       { f.buf[OffsetDT] = dt }
func (f *FrameData) SetSimTime(t float32)   { f.buf[OffsetSimTime] = t }

func (f *FrameData) ViewMatrix() []float32 { return f.buf[OffsetViewMatrix : OffsetViewMatrix+SizeViewMatrix] }
func (f *FrameData) ProjMatrix() []float32 { return f.buf[OffsetProjMatrix : OffsetProjMatrix+SizeProjMatrix] }
func (f *FrameData) CamPos() []float32     { return f.buf[OffsetCamPos : OffsetCamPos+SizeCamPos] }
func (f *FrameData) CamTarget() []float32  { return f.buf[OffsetCamTarget : OffsetCamTarget+SizeCamTarget] }
func (f *FrameData) CamUp() []float32      { return f.buf[OffsetCamUp : OffsetCamUp+SizeCamUp] }

func (f *FrameData) Light(i int) []float32 {
	base := OffsetLights + i*12
	return f.buf[base : base+12]
}

func (f *FrameData) Sky() []float32 { return f.buf[OffsetSky : OffsetSky+SizeSky] }

func (f *FrameData) BoneMatrix(i int) []float32 {
	base := OffsetBones + i*16
	return f.buf[base : base+16]
}

func (f *FrameData) ShaderWater() []float32  { return f.buf[OffsetShaderWater : OffsetShaderWater+SizeShaderWater] }
func (f *FrameData) ShaderGrass() []float32  { return f.buf[OffsetShaderGrass : OffsetShaderGrass+SizeShaderGrass] }
func (f *FrameData) ShaderCloth() []float32  { return f.buf[OffsetShaderCloth : OffsetShaderCloth+SizeShaderCloth] }
func (f *FrameData) ShaderGodRay() []float32 { return f.buf[OffsetShaderGodRay : OffsetShaderGodRay+SizeShaderGodRay] }

func (f *FrameData) Instances() []float32 { return f.buf[OffsetInstances:] }
func (f *FrameData) MaxInstances() int    { return MaxInstances }

func writeMat4(dst []float32, m [16]float32) {
	copy(dst, m[:])
}

func (f *FrameData) SetViewMatrix(m [16]float32)  { writeMat4(f.ViewMatrix(), m) }
func (f *FrameData) SetProjMatrix(m [16]float32)  { writeMat4(f.ProjMatrix(), m) }
func (f *FrameData) SetCamPos(x, y, z float32)    { p := f.CamPos(); p[0], p[1], p[2] = x, y, z }
func (f *FrameData) SetCamTarget(x, y, z float32) { p := f.CamTarget(); p[0], p[1], p[2] = x, y, z }
func (f *FrameData) SetCamUp(x, y, z float32)     { p := f.CamUp(); p[0], p[1], p[2] = x, y, z }

func (f *FrameData) SetLight(i int, posX, posY, posZ, colR, colG, colB, intensity, ltype, r, inner, outer, castShadow float32) {
	l := f.Light(i)
	l[0], l[1], l[2] = posX, posY, posZ
	l[3], l[4], l[5] = colR, colG, colB
	l[6] = intensity
	l[7] = ltype
	l[8] = r
	l[9] = inner
	l[10] = outer
	l[11] = castShadow
}

func (f *FrameData) SetSky(topR, topG, topB, horizonR, horizonG, horizonB, botR, botG, botB, sunX, sunY, sunZ, sunSize, exposure float32) {
	s := f.Sky()
	s[0], s[1], s[2] = topR, topG, topB
	s[3], s[4], s[5] = horizonR, horizonG, horizonB
	s[6], s[7], s[8] = botR, botG, botB
	s[9], s[10], s[11] = sunX, sunY, sunZ
	s[12] = sunSize
	s[13] = exposure
}

func (f *FrameData) SetBoneMatrix(i int, m [16]float32) { writeMat4(f.BoneMatrix(i), m) }

func (f *FrameData) SetShaderWater(uTime, useWasmWaves, deepR, deepG, deepB, shallowR, shallowG, shallowB, foamR, foamG, foamB, sunX, sunY, sunZ float32) {
	s := f.ShaderWater()
	s[0] = uTime
	s[1] = useWasmWaves
	s[2], s[3], s[4] = deepR, deepG, deepB
	s[5], s[6], s[7] = shallowR, shallowG, shallowB
	s[8], s[9], s[10] = foamR, foamG, foamB
	s[11], s[12], s[13] = sunX, sunY, sunZ
}

func (f *FrameData) SetShaderGrass(uTime, windStrength, baseR, baseG, baseB, tipR, tipG, tipB float32) {
	s := f.ShaderGrass()
	s[0] = uTime
	s[1] = windStrength
	s[2], s[3], s[4] = baseR, baseG, baseB
	s[5], s[6], s[7] = tipR, tipG, tipB
}

func (f *FrameData) SetShaderCloth(uTime, waveAmp, colR, colG, colB float32) {
	s := f.ShaderCloth()
	s[0] = uTime
	s[1] = waveAmp
	s[2], s[3], s[4] = colR, colG, colB
}

func (f *FrameData) SetShaderGodRay(lightX, lightY, intensity, density, weight, decay float32, samples float32) {
	s := f.ShaderGodRay()
	s[0], s[1] = lightX, lightY
	s[2] = intensity
	s[3] = density
	s[4] = weight
	s[5] = decay
	s[6] = samples
}

// Instancia: 8 floats = pos(3), rot(1 yaw), scale(1), color(3)
func (f *FrameData) SetInstance(i int, posX, posY, posZ, rotY, scale, colR, colG, colB float32) {
	base := OffsetInstances + i*8
	if base+8 > len(f.buf) {
		return
	}
	f.buf[base] = posX
	f.buf[base+1] = posY
	f.buf[base+2] = posZ
	f.buf[base+3] = rotY
	f.buf[base+4] = scale
	f.buf[base+5] = colR
	f.buf[base+6] = colG
	f.buf[base+7] = colB
}
