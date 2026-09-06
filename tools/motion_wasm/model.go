// ModelManager portado a Go - Generación procedural de geometría
// Devuelve buffers de vértices (position, normal, uv, index) que JS sube a GPU

package main

import (
	"math"
)

// MeshData contiene buffers de geometría listos para GPU
type MeshData struct {
	Positions  []float32 // x, y, z * count
	Normals    []float32 // nx, ny, nz * count
	UVs        []float32 // u, v * count
	Indices    []uint32  // triángulos
	IndexCount int
}

// ModelConfig define qué modelo generar
type ModelConfig struct {
	Type      string  // "palm", "tree", "tree_cone", "building", "boat", "fortress_wall", "fortress_tower", "palace_column", "school_desk"
	Scale     float32
	Width     float32
	Height    float32
	Depth     float32
	CrownType string
	Length    float32
	Seed      int
}

/* ---------------- Utilidades de geometría ---------------- */

func addBox(positions, normals, uvs *[]float32, indices *[]uint32, w, h, d float32, cx, cy, cz float32, baseIndex uint32) {
	hw, hh, hd := w/2, h/2, d/2
	verts := [8][3]float32{
		{cx - hw, cy - hh, cz - hd}, {cx + hw, cy - hh, cz - hd},
		{cx + hw, cy + hh, cz - hd}, {cx - hw, cy + hh, cz - hd},
		{cx - hw, cy - hh, cz + hd}, {cx + hw, cy - hh, cz + hd},
		{cx + hw, cy + hh, cz + hd}, {cx - hw, cy + hh, cz + hd},
	}
	faceIndices := [36]int{0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 7, 6, 0, 4, 5, 0, 5, 1, 2, 6, 7, 2, 7, 3, 0, 3, 7, 0, 7, 4, 1, 5, 6, 1, 6, 2}
	faceNormals := [6][3]float32{
		{0, 0, -1}, {0, 0, 1}, {-1, 0, 0}, {1, 0, 0}, {0, -1, 0}, {0, 1, 0},
	}

	start := uint32(len(*positions) / 3)
	for fi := 0; fi < 6; fi++ {
		n := faceNormals[fi]
		for _, vi := range faceIndices[fi*6 : fi*6+6] {
			v := verts[vi]
			*positions = append(*positions, v[0], v[1], v[2])
			*normals = append(*normals, n[0], n[1], n[2])
			*uvs = append(*uvs, 0, 0)
		}
		for j := 0; j < 6; j++ {
			*indices = append(*indices, start+uint32(faceIndices[fi*6+j]))
		}
	}
}

func makeColor(r, g, b uint8) [3]float32 {
	return [3]float32{float32(r) / 255.0, float32(g) / 255.0, float32(b) / 255.0}
}

/* ---------------- Modelos ---------------- */

func CreatePalm(scale float32) MeshData {
	var positions, normals, uvs []float32
	var indices []uint32
	s := scale

	// Tronco curvado - aproximado con segmentos rectos
	points := [][3]float32{
		{0, 0, 0},
		{0.05 * s, 1.0 * s, 0},
		{0.1 * s, 2.0 * s, 0.03 * s},
		{0.08 * s, 3.0 * s, 0},
	}
	// Tronco como cilindros segmentados
	for i := 0; i < len(points)-1; i++ {
		p1, p2 := points[i], points[i+1]
		dx, dy, dz := p2[0]-p1[0], p2[1]-p1[1], p2[2]-p1[2]
		length := float32(math.Sqrt(float64(dx*dx + dy*dy + dz*dz)))
		midX, midY, midZ := (p1[0]+p2[0])/2, (p1[1]+p2[1])/2, (p1[2]+p2[2])/2
		// Cilindro orientado - simplificado: caja
		addBox(&positions, &normals, &uvs, &indices, 0.1*s, length, 0.1*s, midX, midY, midZ, 0)
	}

	// Hojas - 8 palmas (simplificado: omitidas geometría lámina)

	// Cocos
	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreateTree(scale float32, crownType string) MeshData {
	var positions, normals, uvs []float32
	var indices []uint32
	s := scale

	// Tronco
	trunkRBot := 0.18 * s
	trunkRTop := 0.12 * s
	trunkH := 2.0 * s
	// Cilindro del tronco - simplificado: caja
	addBox(&positions, &normals, &uvs, &indices, (trunkRBot+trunkRTop)/2*2, trunkH, (trunkRBot+trunkRTop)/2*2, 0, trunkH/2, 0, 0)

	// Copa
	if crownType == "cone" {
		// Cono
	} else {
		// Esfera
	}
	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreateBuilding(w, h, d float32, seed int) MeshData {
	var positions, normals, uvs []float32
	var indices []uint32

	// Cuerpo principal
	addBox(&positions, &normals, &uvs, &indices, w, h, d, 0, h/2, 0, 0)

	// Ventanas
	winW, winH := 0.3, 0.4
	floors := int(h / 1.2)
	winPerFloor := int(w / 0.8)
	if winPerFloor < 1 {
		winPerFloor = 1
	}
	d2 := d / 2
	for f := 0; f < floors; f++ {
		for wi := 0; wi < winPerFloor; wi++ {
			wx := -w/2 + 0.4 + float32(wi)*w/float32(winPerFloor)
			wy := 0.6 + float32(f)*1.2
			// Frente
			addBox(&positions, &normals, &uvs, &indices, float32(winW), float32(winH), 0.05, wx, wy, d2+0.03, 0)
			// Atrás
			addBox(&positions, &normals, &uvs, &indices, float32(winW), float32(winH), 0.05, wx, wy, -d2-0.03, 0)
		}
	}
	// Techo
	addBox(&positions, &normals, &uvs, &indices, w+0.2, 0.15, d+0.2, 0, h+0.075, 0, 0)

	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreateBoat() MeshData {
	var positions, normals, uvs []float32
	var indices []uint32

	// Casco - forma de barco simplificada
	// Casco como caja alargada
	addBox(&positions, &normals, &uvs, &indices, 2.2, 0.7, 0.8, 0, 0.35, 0, 0)
	// Mástil
	addBox(&positions, &normals, &uvs, &indices, 0.06, 2.5, 0.06, 0, 1.4, 0.1, 0)
	// Vela
	addBox(&positions, &normals, &uvs, &indices, 1.2, 1.5, 0.02, 0, 1.6, 0.15, 0)
	// Cubierta
	addBox(&positions, &normals, &uvs, &indices, 1.4, 0.06, 0.7, 0, 0.18, 0, 0)

	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreateFortressWall(length float32) MeshData {
	var positions, normals, uvs []float32
	var indices []uint32

	// Muro principal
	addBox(&positions, &normals, &uvs, &indices, length, 3.2, 0.7, 0, 1.6, 0, 0)

	// Almenas
	for x := -length/2 + 0.5; x < length/2; x += 1.2 {
		addBox(&positions, &normals, &uvs, &indices, 0.5, 0.55, 0.75, x, 3.45, 0, 0)
	}
	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreateFortressTower(h float32) MeshData {
	var positions, normals, uvs []float32
	var indices []uint32

	// Base
	addBox(&positions, &normals, &uvs, &indices, 2.2, 1.5, 2.2, 0, 0.75, 0, 0)
	// Eje
	addBox(&positions, &normals, &uvs, &indices, 1.4, h-1.5, 1.4, 0, h/2, 0, 0)
	// Corona
	addBox(&positions, &normals, &uvs, &indices, 2.0, 0.4, 2.0, 0, h+0.2, 0, 0)

	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreatePalaceColumn(h float32) MeshData {
	var positions, normals, uvs []float32
	var indices []uint32

	// Base
	addBox(&positions, &normals, &uvs, &indices, 0.56, 0.15, 0.56, 0, 0.075, 0, 0)
	// Fuste
	addBox(&positions, &normals, &uvs, &indices, 0.4, h, 0.4, 0, h/2+0.15, 0, 0)
	// Capital
	addBox(&positions, &normals, &uvs, &indices, 0.56, 0.25, 0.56, 0, h+0.275, 0, 0)

	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

func CreateSchoolDesk() MeshData {
	var positions, normals, uvs []float32
	var indices []uint32

	// Tabla
	addBox(&positions, &normals, &uvs, &indices, 1.2, 0.04, 0.6, 0, 0.5, 0, 0)
	// Patas
	legPositions := [4][2]float32{{-0.5, -0.25}, {0.5, -0.25}, {-0.5, 0.25}, {0.5, 0.25}}
	for _, p := range legPositions {
		addBox(&positions, &normals, &uvs, &indices, 0.04, 0.5, 0.04, p[0], 0.25, p[1], 0)
	}

	return MeshData{Positions: positions, Normals: normals, UVs: uvs, Indices: indices}
}

/* ---------------- API pública ---------------- */

func BuildModel(cfg ModelConfig) MeshData {
	switch cfg.Type {
	case "palm":
		return CreatePalm(cfg.Scale)
	case "tree":
		return CreateTree(cfg.Scale, cfg.CrownType)
	case "tree_cone":
		return CreateTree(cfg.Scale, "cone")
	case "building":
		return CreateBuilding(cfg.Width, cfg.Height, cfg.Depth, cfg.Seed)
	case "boat":
		return CreateBoat()
	case "fortress_wall":
		return CreateFortressWall(cfg.Length)
	case "fortress_tower":
		return CreateFortressTower(cfg.Height)
	case "palace_column":
		return CreatePalaceColumn(cfg.Height)
	case "school_desk":
		return CreateSchoolDesk()
	default:
		return MeshData{}
	}
}