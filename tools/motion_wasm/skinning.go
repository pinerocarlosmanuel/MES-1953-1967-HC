// skinning.go - Geometría skinned (box-based) con skinIndex/weight

package main

import "math"

type SkinnedGeometry struct {
	Positions  []float32
	Normals    []float32
	UVs        []float32
	SkinIndex  []uint16
	SkinWeight []float32
	Indices    []uint32
	IndexCount int
}

func CreateSkinnedGeometry() *SkinnedGeometry {
	g := &SkinnedGeometry{}

	var positions, normals, uvs []float32
	var skinIndex []uint16
	var skinWeight []float32
	var indices []uint32

	// Helper: add a box with bone weights
	addBox := func(w, h, d, cx, cy, cz float32, boneName string, weight float32) {
		hw, hh, hd := w/2, h/2, d/2
		verts := [8][3]float32{
			{cx - hw, cy - hh, cz - hd}, {cx + hw, cy - hh, cz - hd},
			{cx + hw, cy + hh, cz - hd}, {cx - hw, cy + hh, cz - hd},
			{cx - hw, cy - hh, cz + hd}, {cx + hw, cy - hh, cz + hd},
			{cx + hw, cy + hh, cz + hd}, {cx - hw, cy + hh, cz + hd},
		}
		faceIndices := [36]int{0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 7, 6, 0, 4, 5, 0, 5, 1, 2, 6, 7, 2, 7, 3, 0, 3, 7, 0, 7, 4, 1, 5, 6, 1, 6, 2}
		boneIdx := -1
		for i, n := range [18]string{"root", "hips", "spine", "chest", "neck", "head", "leftUpperArm", "leftLowerArm", "leftHand", "rightUpperArm", "rightLowerArm", "rightHand", "leftUpperLeg", "leftLowerLeg", "leftFoot", "rightUpperLeg", "rightLowerLeg", "rightFoot"} {
			if n == boneName {
				boneIdx = i
				break
			}
		}
		if boneIdx == -1 {
			boneIdx = 0
		}

		baseIdx := uint32(len(positions) / 3)
		for _, vi := range faceIndices {
			v := verts[vi]
			positions = append(positions, v[0], v[1], v[2])
			normals = append(normals, 0, 0, 0)
			uvs = append(uvs, 0, 0)
			skinIndex = append(skinIndex, uint16(boneIdx), 0, 0, 0)
			skinWeight = append(skinWeight, weight, 0, 0, 0)
		}
		for _, vi := range faceIndices {
			indices = append(indices, baseIdx+uint32(vi))
		}
	}

	// Piernas
	addBox(0.14, 0.32, 0.14, -0.08, 0.16, 0, "leftLowerLeg", 1.0)
	addBox(0.14, 0.32, 0.14, 0.08, 0.16, 0, "rightLowerLeg", 1.0)
	// Torso
	addBox(0.34, 0.42, 0.2, 0, 0.55, 0, "chest", 1.0)
	// Brazos
	addBox(0.08, 0.3, 0.08, -0.24, 0.62, 0, "leftUpperArm", 1.0)
	addBox(0.08, 0.3, 0.08, 0.24, 0.62, 0, "rightUpperArm", 1.0)
	// Cabeza
	addBox(0.2, 0.22, 0.2, 0, 0.95, 0, "head", 1.0)
	// Sombrero
	addBox(0.26, 0.08, 0.26, 0, 1.08, 0, "head", 1.0)

	g.Positions = positions
	g.Normals = normals
	g.UVs = uvs
	g.SkinIndex = skinIndex
	g.SkinWeight = skinWeight
	g.Indices = indices
	g.IndexCount = len(indices)

	// Compute normals
	g.computeNormals()
	return g
}

func (g *SkinnedGeometry) computeNormals() {
	if g.Normals == nil || len(g.Normals) != len(g.Positions) {
		g.Normals = make([]float32, len(g.Positions))
	}
	// Reset
	for i := range g.Normals {
		g.Normals[i] = 0
	}
	// Accumulate face normals
	for i := 0; i < len(g.Indices); i += 3 {
		i0 := g.Indices[i] * 3
		i1 := g.Indices[i+1] * 3
		i2 := g.Indices[i+2] * 3

		v0x, v0y, v0z := g.Positions[i0], g.Positions[i0+1], g.Positions[i0+2]
		v1x, v1y, v1z := g.Positions[i1], g.Positions[i1+1], g.Positions[i1+2]
		v2x, v2y, v2z := g.Positions[i2], g.Positions[i2+1], g.Positions[i2+2]

		ux, uy, uz := v1x-v0x, v1y-v0y, v1z-v0z
		vx, vy, vz := v2x-v0x, v2y-v0y, v2z-v0z

		nx := uy*vz - uz*vy
		ny := uz*vx - ux*vz
		nz := ux*vy - uy*vx

		g.Normals[i0] += nx; g.Normals[i0+1] += ny; g.Normals[i0+2] += nz
		g.Normals[i1] += nx; g.Normals[i1+1] += ny; g.Normals[i1+2] += nz
		g.Normals[i2] += nx; g.Normals[i2+1] += ny; g.Normals[i2+2] += nz
	}
	// Normalize
	for i := 0; i < len(g.Normals); i += 3 {
		l := float32(math.Sqrt(float64(g.Normals[i]*g.Normals[i] + g.Normals[i+1]*g.Normals[i+1] + g.Normals[i+2]*g.Normals[i+2])))
		if l > 0 {
			g.Normals[i] /= l; g.Normals[i+1] /= l; g.Normals[i+2] /= l
		}
	}
}