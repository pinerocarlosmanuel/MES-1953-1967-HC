// director.go - Director cinematográfico: planifica shots y acciones de personajes

package main

import "math"

const MaxChars = 12

type Director struct {
	cam      *CameraController
	chars    []*Character
	envType  string
	shot     ShotType
	talkChar int
	simTime  float32
}

func NewDirector() *Director {
	d := &Director{
		cam:      NewCamera(),
		envType:  "sierra",
		shot:     ShotHold,
		talkChar: 0,
	}
	// Crear personajes por defecto
	for i := 0; i < 5; i++ {
		d.chars = append(d.chars, CreateCharacter(i%5, CharacterOpts{}))
	}
	return d
}

func (d *Director) CharCount() int { return len(d.chars) }

func (d *Director) SetEnvironment(env string) {
	d.envType = env
}

func (d *Director) SetBeat(beatIdx int, shot ShotType, talkChar int) {
	d.shot = shot
	d.talkChar = talkChar
}

func (d *Director) SetAspect(a float32) {
	d.cam.Aspect = a
}

func (d *Director) Update(dt float32, simTime float32) {
	d.simTime = simTime
	d.cam.ApplyShot(d.shot, d.envType, simTime)

	// Acciones de personajes por beat
	for i, c := range d.chars {
		switch {
		case i == d.talkChar:
			c.Play("talk", 0.3)
		case d.shot == ShotAdvance || d.shot == ShotOrbit:
			c.Play("walk", 0.4)
		default:
			c.Play("idle", 0.5)
		}
		c.Update(dt)
	}
}

func (d *Director) CamView() [16]float32 { return d.cam.ViewMatrix() }
func (d *Director) CamProj() [16]float32 { return d.cam.ProjMatrix() }
func (d *Director) CamPos() [3]float32   { return d.cam.Pos }
func (d *Director) CamTarget() [3]float32 { return d.cam.Target }
func (d *Director) CamUp() [3]float32     { return d.cam.Up }
func (d *Director) AddShake(a float32)    { d.cam.AddShake(a) }

func (d *Director) CharBoneMatrices(i int) [][16]float32 {
	if i < 0 || i >= len(d.chars) {
		return nil
	}
	return d.chars[i].GetBoneMatrices()
}

// WriteBones copia las matrices de hueso directamente al buffer destino (sin asignar)
func (d *Director) WriteBones(i int, dst []float32) {
	if i < 0 || i >= len(d.chars) {
		return
	}
	bones := d.chars[i].Skeleton.Bones
	for b := 0; b < NumBones; b++ {
		copy(dst[b*16:b*16+16], bones[b].Matrix[:])
	}
}

func (d *Director) CharStyle(i int) int {
	if i < 0 || i >= len(d.chars) {
		return 0
	}
	return d.chars[i].StyleIdx
}

// UpdateInstances llena el buffer de instancias (crowd/partículas) según entorno
func (d *Director) UpdateInstances(fd *FrameData, simTime float32) {
	switch d.envType {
	case "playa", "mar":
		// Olas de mar (instancias de agua animadas por shader)
		for i := 0; i < 60; i++ {
			fi := float32(i)
			x := float32(math.Mod(float64(simTime*0.5+fi*0.3), 100)) - 50
			z := -20 - fi*0.2
			fd.SetInstance(i, x, 0, z, 0, 1, 0.1, 0.4, 0.6)
		}
	case "moncada", "ciudad", "plaza", "palacio", "escuela", "internacional":
		// Multitud
		for i := 0; i < 80; i++ {
			fi := float32(i)
			ang := fi / 80 * 6.2831853
			r := 4 + float32(i%5)*0.8
			x := float32(math.Cos(float64(ang))) * r
			z := float32(math.Sin(float64(ang))) * r
			fd.SetInstance(i, x, 0, z, ang, 1, 0.5, 0.4, 0.3)
		}
	case "sierra", "bosque", "campo":
		// Hojas/partículas
		for i := 0; i < 100; i++ {
			fi := float32(i)
			x := float32(math.Sin(float64(simTime+fi)*0.5)) * 10
			y := float32(math.Mod(float64(simTime*2+fi), 8))
			z := float32(math.Cos(float64(simTime+fi)*0.3)) * 10
			fd.SetInstance(i, x, y, z, 0, 0.2, 0.6, 0.8, 0.3)
		}
	case "campamento", "fortaleza":
		// Polvo
		for i := 0; i < 60; i++ {
			fi := float32(i)
			x := float32(math.Sin(float64(simTime*0.7+fi))) * 8
			y := float32(math.Mod(float64(simTime*1.5+fi*1.3), 4))
			z := float32(math.Cos(float64(simTime*0.4+fi))) * 8
			fd.SetInstance(i, x, y, z, 0, 0.15, 0.7, 0.6, 0.4)
		}
	}
}
