// skeleton.go - Esqueleto 18 huesos, jerarquía, matrices

package main

const NumBones = 18

var BoneNames = [NumBones]string{
	"root", "hips", "spine", "chest", "neck", "head",
	"leftUpperArm", "leftLowerArm", "leftHand",
	"rightUpperArm", "rightLowerArm", "rightHand",
	"leftUpperLeg", "leftLowerLeg", "leftFoot",
	"rightUpperLeg", "rightLowerLeg", "rightFoot",
}

var BoneParents = [NumBones]int{
	-1, 0, 1, 2, 3, 4,
	3, 6, 7,
	3, 9, 10,
	1, 12, 13,
	1, 15, 16,
}

var BoneOffsets = [NumBones][3]float32{
	{0, 0, 0},
	{0, 0.42, 0},
	{0, 0.55, 0},
	{0, 0.72, 0},
	{0, 0.88, 0},
	{0, 0.95, 0},
	{-0.22, 0.72, 0},
	{-0.22, 0.55, 0},
	{-0.22, 0.42, 0},
	{0.22, 0.72, 0},
	{0.22, 0.55, 0},
	{0.22, 0.42, 0},
	{-0.08, 0.32, 0},
	{-0.08, 0.16, 0},
	{-0.08, 0.02, 0},
	{0.08, 0.32, 0},
	{0.08, 0.16, 0},
	{0.08, 0.02, 0},
}

type Bone struct {
	Name   string
	Parent int
	Offset [3]float32
	Pos    [3]float32
	Rot    [4]float32 // quaternion
	Scale  [3]float32
	Matrix [16]float32 // world matrix
}

type Skeleton struct {
	Bones     [NumBones]Bone
	InvBindM  [NumBones][16]float32
	worldMats [NumBones][16]float32
}

func NewSkeleton() *Skeleton {
	s := &Skeleton{}
	for i := 0; i < NumBones; i++ {
		s.Bones[i].Name = BoneNames[i]
		s.Bones[i].Parent = BoneParents[i]
		s.Bones[i].Offset = BoneOffsets[i]
		s.Bones[i].Pos = [3]float32{0, 0, 0}
		s.Bones[i].Rot = [4]float32{0, 0, 0, 1}
		s.Bones[i].Scale = [3]float32{1, 1, 1}
	}
	s.computeInvBind()
	return s
}

func (s *Skeleton) computeInvBind() {
	// Build world matrices in bind pose, then invert
	for i := 0; i < NumBones; i++ {
		b := &s.Bones[i]
		b.Pos = b.Offset
		b.Rot = [4]float32{0, 0, 0, 1}
	}

	for i := 0; i < NumBones; i++ {
		s.updateWorldMatrix(i, &s.worldMats)
	}

	for i := 0; i < NumBones; i++ {
		s.InvBindM[i] = invertMat4(s.worldMats[i])
	}
}

func (s *Skeleton) updateWorldMatrix(i int, worldMats *[NumBones][16]float32) [16]float32 {
	b := &s.Bones[i]
	local := mat4FromTRS(b.Pos, b.Rot, b.Scale)
	if b.Parent >= 0 {
		parentMat := s.updateWorldMatrix(b.Parent, worldMats)
		mulMat4(parentMat, local, &(*worldMats)[i])
	} else {
		(*worldMats)[i] = local
	}
	return (*worldMats)[i]
}

func (s *Skeleton) UpdateBoneMatrices() {
	for i := 0; i < NumBones; i++ {
		s.updateWorldMatrix(i, &s.worldMats)
	}
	// Multiply by inverse bind
	for i := 0; i < NumBones; i++ {
		mulMat4(s.worldMats[i], s.InvBindM[i], &s.Bones[i].Matrix)
	}
}

func (s *Skeleton) GetBoneMatrices() [][16]float32 {
	mats := make([][16]float32, NumBones)
	for i := 0; i < NumBones; i++ {
		mats[i] = s.Bones[i].Matrix
	}
	return mats
}

/* ---------------- Math helpers ---------------- */

func mat4FromTRS(pos [3]float32, rot [4]float32, scale [3]float32) [16]float32 {
	var m [16]float32
	// Quaternion to matrix
	x, y, z, w := rot[0], rot[1], rot[2], rot[3]
	xx, yy, zz := x*x, y*y, z*z
	xy, xz, yz := x*y, x*z, y*z
	wx, wy, wz := w*x, w*y, w*z

	m[0] = (1 - 2*(yy+zz)) * scale[0]
	m[1] = 2 * (xy + wz) * scale[1]
	m[2] = 2 * (xz - wy) * scale[2]
	m[3] = 0

	m[4] = 2 * (xy - wz) * scale[0]
	m[5] = (1 - 2*(xx+zz)) * scale[1]
	m[6] = 2 * (yz + wx) * scale[2]
	m[7] = 0

	m[8] = 2 * (xz + wy) * scale[0]
	m[9] = 2 * (yz - wx) * scale[1]
	m[10] = (1 - 2*(xx+yy)) * scale[2]
	m[11] = 0

	m[12] = pos[0]
	m[13] = pos[1]
	m[14] = pos[2]
	m[15] = 1
	return m
}

func mulMat4(a, b [16]float32, dst *[16]float32) {
	for i := 0; i < 4; i++ {
		for j := 0; j < 4; j++ {
			sum := float32(0)
			for k := 0; k < 4; k++ {
				sum += a[i*4+k] * b[k*4+j]
			}
			dst[i*4+j] = sum
		}
	}
}

func invertMat4(m [16]float32) [16]float32 {
	var inv [16]float32
	// Simplified: assume affine (no shear), invert rotation+translation
	// For bind pose inverse, we can use transpose for rotation part
	r := [9]float32{
		m[0], m[1], m[2],
		m[4], m[5], m[6],
		m[8], m[9], m[10],
	}
	// Transpose rotation
	inv[0], inv[1], inv[2] = r[0], r[3], r[6]
	inv[4], inv[5], inv[6] = r[1], r[4], r[7]
	inv[8], inv[9], inv[10] = r[2], r[5], r[8]
	// Translation
	tx, ty, tz := m[12], m[13], m[14]
	inv[12] = -(inv[0]*tx + inv[1]*ty + inv[2]*tz)
	inv[13] = -(inv[4]*tx + inv[5]*ty + inv[6]*tz)
	inv[14] = -(inv[8]*tx + inv[9]*ty + inv[10]*tz)
	inv[3], inv[7], inv[11] = 0, 0, 0
	inv[15] = 1
	return inv
}