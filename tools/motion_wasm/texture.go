// TextureFactory portado a Go - Generación procedural de texturas
// Devuelve datos de píxeles RGBA que JS sube a GPU con THREE.DataTexture

package main

import (
	"math"
)

// TextureConfig define parámetros de una textura
type TextureConfig struct {
	Type        string  // "brick", "stone", "wood", "sand", "grass", "concrete", "marble", "waterFoam", "tileGrid", "canvasBump"
	Size        int     // 256 o 128
	BaseColor   [3]uint8
	MortarColor [3]uint8
	VeinColor   [3]uint8
	Seed        int
}

// TextureData contiene los píxeles RGBA generados
type TextureData struct {
	Width  int
	Height int
	Data   []uint8 // RGBA, length = Width * Height * 4
}

// GenerateTexture genera una textura procedural y devuelve píxeles RGBA
func GenerateTexture(cfg TextureConfig) TextureData {
	size := cfg.Size
	if size == 0 {
		size = 256
	}
	data := make([]uint8, size*size*4)
	rand := newSeededRand(cfg.Seed)

	br := float64(cfg.BaseColor[0])
	bg := float64(cfg.BaseColor[1])
	bb := float64(cfg.BaseColor[2])

	switch cfg.Type {
	case "brick":
		generateBrick(data, size, cfg, rand, br, bg, bb)
	case "stone":
		generateStone(data, size, cfg, rand, br, bg, bb)
	case "wood":
		generateWood(data, size, cfg, rand, br, bg, bb)
	case "sand":
		generateSand(data, size, cfg, rand, br, bg, bb)
	case "grass":
		generateGrass(data, size, cfg, rand, br, bg, bb)
	case "concrete":
		generateConcrete(data, size, cfg, rand, br, bg, bb)
	case "marble":
		vr := float64(cfg.VeinColor[0])
		vg := float64(cfg.VeinColor[1])
		vb := float64(cfg.VeinColor[2])
		generateMarble(data, size, cfg, rand, br, bg, bb, vr, vg, vb)
	case "waterFoam":
		generateWaterFoam(data, size, cfg, rand)
	case "tileGrid":
		mr := float64(cfg.MortarColor[0])
		mg := float64(cfg.MortarColor[1])
		mb := float64(cfg.MortarColor[2])
		generateTileGrid(data, size, cfg, rand, br, bg, bb, mr, mg, mb)
	case "canvasBump":
		generateCanvasBump(data, size, cfg, rand)
	default:
		generateStone(data, size, cfg, rand, br, bg, bb)
	}

	return TextureData{Width: size, Height: size, Data: data}
}

/* ---------------- Ruido y utilidades ---------------- */

type seededRand struct {
	x float64
}

func newSeededRand(seed int) *seededRand {
	return &seededRand{x: math.Sin(float64(seed)) * 10000}
}

func (r *seededRand) next() float64 {
	r.x = math.Sin(r.x) * 10000
	return r.x - math.Floor(r.x)
}

func seededHash(x, y int, seed int) float64 {
	// Hash determinístico simple
	h := x*1619 + y*31337 + seed*7919
	h = (h ^ (h >> 13)) * 127
	h = (h ^ (h >> 7)) * 127
	return float64(h&0x7FFFFFFF) / 0x7FFFFFFF
}

func noise2DHash(x, y float64, seed int) float64 {
	X := math.Floor(x)
	Y := math.Floor(y)
	xf := x - X
	yf := y - Y
	u := xf * xf * (3 - 2*xf)
	v := yf * yf * (3 - 2*yf)

	a := seededHash(int(X), int(Y), seed)
	b := seededHash(int(X)+1, int(Y), seed)
	c := seededHash(int(X), int(Y)+1, seed)
	d := seededHash(int(X)+1, int(Y)+1, seed)

	x1 := a + u*(b-a)
	x2 := c + u*(d-c)
	return x1 + v*(x2-x1)
}

func fbmHash(x, y float64, octaves int, seed int) float64 {
	value := 0.0
	amplitude := 0.5
	frequency := 1.0
	for i := 0; i < octaves; i++ {
		value += amplitude * noise2DHash(x*frequency, y*frequency, seed+i*17)
		amplitude *= 0.5
		frequency *= 2.0
	}
	return value
}

/* ---------------- Generadores ---------------- */

func generateBrick(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb float64) {
	mr := float64(cfg.MortarColor[0])
	mg := float64(cfg.MortarColor[1])
	mb := float64(cfg.MortarColor[2])
	brickW := float64(size) / 10.0
	brickH := float64(size) / 20.0
	mortar := 2.0

	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			row := int(float64(y) / brickH)
			col := int((float64(x) - float64(row%2)*(brickW/2.0)) / brickW)
			xInBrick := float64(x) - float64(col)*brickW - float64(row%2)*(brickW/2.0)
			yInBrick := float64(y) - float64(row)*brickH

			if xInBrick < mortar || yInBrick < mortar {
				data[idx] = uint8(mr)
				data[idx+1] = uint8(mg)
				data[idx+2] = uint8(mb)
			} else {
				v := 0.95 + seededHash(x, y, cfg.Seed)*0.1
				data[idx] = uint8(br * v)
				data[idx+1] = uint8(bg * v)
				data[idx+2] = uint8(bb * v)
			}
			data[idx+3] = 255
		}
	}
}

func generateStone(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb float64) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.05, float64(y)*0.05, 4, cfg.Seed)
			v := 0.7 + n*0.3
			data[idx] = uint8(br * v)
			data[idx+1] = uint8(bg * v)
			data[idx+2] = uint8(bb * v)
			data[idx+3] = 255
		}
	}
}

func generateWood(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb float64) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			grain := math.Sin(float64(x)*0.1+fbmHash(float64(x)*0.02, float64(y)*0.005, 3, cfg.Seed)*20)*0.5 + 0.5
			rings := math.Sin(float64(y)*0.05+fbmHash(float64(x)*0.01, float64(y)*0.01, 2, cfg.Seed)*10)*0.3 + 0.7
			v := grain * rings
			data[idx] = uint8(br * v)
			data[idx+1] = uint8(bg * v)
			data[idx+2] = uint8(bb * v)
			data[idx+3] = 255
		}
	}
}

func generateSand(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb float64) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.08, float64(y)*0.08, 3, cfg.Seed)
			sparkle := 1.0
			if seededHash(x, y, cfg.Seed) > 0.995 {
				sparkle = 1.3
			}
			v := 0.85 + n*0.15
			data[idx] = uint8(math.Min(255, br*v*sparkle))
			data[idx+1] = uint8(math.Min(255, bg*v*sparkle))
			data[idx+2] = uint8(math.Min(255, bb*v*sparkle))
			data[idx+3] = 255
		}
	}
}

func generateGrass(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb float64) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.06, float64(y)*0.06, 4, cfg.Seed)
			blades := math.Sin(float64(x)*0.3+float64(y)*0.1) * 0.1
			v := 0.7 + n*0.2 + blades
			data[idx] = uint8(br * v)
			data[idx+1] = uint8(bg * v)
			data[idx+2] = uint8(bb * v)
			data[idx+3] = 255
		}
	}
}

func generateConcrete(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb float64) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.04, float64(y)*0.04, 5, cfg.Seed)
			cracks := 1.0
			if fbmHash(float64(x)*0.2, float64(y)*0.2, 2, cfg.Seed) > 0.95 {
				cracks = 0.3
			}
			v := 0.8 + n*0.2
			data[idx] = uint8(br * v * cracks)
			data[idx+1] = uint8(bg * v * cracks)
			data[idx+2] = uint8(bb * v * cracks)
			data[idx+3] = 255
		}
	}
}

func generateMarble(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb, vr, vg, vb float64) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.01, float64(y)*0.01, 6, cfg.Seed)
			veins := math.Abs(math.Sin(float64(x)*0.03+n*10)) * 0.5
			data[idx] = uint8(br*(1-veins) + vr*veins)
			data[idx+1] = uint8(bg*(1-veins) + vg*veins)
			data[idx+2] = uint8(bb*(1-veins) + vb*veins)
			data[idx+3] = 255
		}
	}
}

func generateWaterFoam(data []uint8, size int, cfg TextureConfig, rand *seededRand) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.05, float64(y)*0.05, 4, cfg.Seed)
			foam := 0.0
			if n > 0.7 {
				foam = (n - 0.7) / 0.3
			}
			data[idx] = 255
			data[idx+1] = 255
			data[idx+2] = 255
			data[idx+3] = uint8(foam * 200)
		}
	}
}

func generateTileGrid(data []uint8, size int, cfg TextureConfig, rand *seededRand, br, bg, bb, mr, mg, mb float64) {
	tileSize := float64(size) / 8.0
	grout := 3.0
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			row := int(float64(y) / tileSize)
			col := int(float64(x) / tileSize)
			xInTile := float64(x) - float64(col)*tileSize
			yInTile := float64(y) - float64(row)*tileSize

			if xInTile < grout || yInTile < grout {
				data[idx] = uint8(mr)
				data[idx+1] = uint8(mg)
				data[idx+2] = uint8(mb)
			} else {
				v := 0.9 + seededHash(x, y, cfg.Seed)*0.2
				data[idx] = uint8(br * v)
				data[idx+1] = uint8(bg * v)
				data[idx+2] = uint8(bb * v)
			}
			data[idx+3] = 255
		}
	}
}

func generateCanvasBump(data []uint8, size int, cfg TextureConfig, rand *seededRand) {
	for y := 0; y < size; y++ {
		for x := 0; x < size; x++ {
			idx := (y*size + x) * 4
			n := fbmHash(float64(x)*0.1, float64(y)*0.1, 3, cfg.Seed)
			weave := (math.Sin(float64(x)*0.5) + math.Cos(float64(y)*0.5)) * 0.1
			v := 0.5 + n*0.3 + weave
			val := uint8(v * 255)
			data[idx] = val
			data[idx+1] = val
			data[idx+2] = val
			data[idx+3] = 255
		}
	}
}