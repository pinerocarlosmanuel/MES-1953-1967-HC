// camera.go - Cámara cinematográfica: lookAt + perspective + shots

package main

import "math"

type CameraController struct {
	Pos    [3]float32
	Target [3]float32
	Up     [3]float32
	Fov    float32
	Aspect float32
	Near   float32
	Far    float32
	Shake  float32
}

func NewCamera() *CameraController {
	return &CameraController{
		Pos:    [3]float32{0, 1.6, 6},
		Target: [3]float32{0, 1, 0},
		Up:     [3]float32{0, 1, 0},
		Fov:    50,
		Aspect: 16.0 / 9.0,
		Near:   0.1,
		Far:    500,
	}
}

// ViewMatrix construye matriz lookAt (column-major para Three.js)
func (c *CameraController) ViewMatrix() [16]float32 {
	var m [16]float32
	// Calcular base
	zx := c.Pos[0] - c.Target[0]
	zy := c.Pos[1] - c.Target[1]
	zz := c.Pos[2] - c.Target[2]
	zl := float32(math.Sqrt(float64(zx*zx + zy*zy + zz*zz)))
	if zl < 1e-5 {
		zl = 1
	}
	zx /= zl; zy /= zl; zz /= zl

	// x = up x z
	xx := c.Up[1]*zz - c.Up[2]*zy
	xy := c.Up[2]*zx - c.Up[0]*zz
	xz := c.Up[0]*zy - c.Up[1]*zx
	xl := float32(math.Sqrt(float64(xx*xx + xy*xy + xz*xz)))
	if xl < 1e-5 {
		xl = 1
	}
	xx /= xl; xy /= xl; xz /= xl

	// y = z x x
	yx := zy*xz - zz*xy
	yy := zz*xx - zx*xz
	yz := zx*xy - zy*xx

	m[0], m[1], m[2] = xx, yx, zx
	m[4], m[5], m[6] = xy, yy, zy
	m[8], m[9], m[10] = xz, yz, zz
	m[12] = -(xx*c.Pos[0] + xy*c.Pos[1] + xz*c.Pos[2])
	m[13] = -(yx*c.Pos[0] + yy*c.Pos[1] + yz*c.Pos[2])
	m[14] = -(zx*c.Pos[0] + zy*c.Pos[1] + zz*c.Pos[2])
	m[3], m[7], m[11] = 0, 0, 0
	m[15] = 1
	return m
}

func (c *CameraController) ProjMatrix() [16]float32 {
	var m [16]float32
	f := 1.0 / float32(math.Tan(float64(c.Fov*3.14159265/180.0)/2.0))
	m[0] = f / c.Aspect
	m[5] = f
	nf := 1.0 / (c.Near - c.Far)
	m[10] = (c.Far + c.Near) * nf
	m[11] = -1
	m[14] = 2 * c.Far * c.Near * nf
	m[15] = 0
	return m
}

func (c *CameraController) AddShake(amount float32) {
	c.Shake = amount
}

// Shots cinematográficos
func (c *CameraController) ApplyShot(shot ShotType, envType string, t float32) {
	switch shot {
	case ShotBoom:
		c.Pos = [3]float32{0, 4 + float32(math.Sin(float64(t*0.5)))*0.5, 8}
		c.Target = [3]float32{0, 1, 0}
	case ShotOrbit:
		ang := t * 0.3
		c.Pos = [3]float32{float32(math.Cos(float64(ang))) * 7, 2, float32(math.Sin(float64(ang))) * 7}
		c.Target = [3]float32{0, 1, 0}
	case ShotAdvance:
		c.Pos = [3]float32{0, 1.6, 6 - float32(math.Min(float64(t*0.5), 4))}
		c.Target = [3]float32{0, 1, 0}
	case ShotPan:
		c.Pos = [3]float32{float32(math.Sin(float64(t*0.2)))*4, 1.8, 5}
		c.Target = [3]float32{float32(math.Sin(float64(t*0.2+1)))*2, 1, 0}
	case ShotHold:
		c.Pos = [3]float32{0, 1.6, 6}
		c.Target = [3]float32{0, 1, 0}
	}
	// Aplicar shake
	if c.Shake > 0.001 {
		c.Pos[0] += float32(math.Sin(float64(t*37.0)))*c.Shake*0.1
		c.Pos[1] += float32(math.Cos(float64(t*41.0)))*c.Shake*0.1
		c.Shake *= 0.9
	}
}

type ShotType int

const (
	ShotHold ShotType = iota
	ShotBoom
	ShotOrbit
	ShotAdvance
	ShotPan
)
