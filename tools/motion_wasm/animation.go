// animation.go - 4 clips: Idle, Walk, Talk, Run con keyframes Quaternion

package main

import "math"

const (
	FPS      = 24
	AnimIdle = 0
	AnimWalk = 1
	AnimTalk = 2
	AnimRun  = 3
	NumAnims = 4
)

type Quaternion [4]float32

func QuatIdentity() Quaternion         { return [4]float32{0, 0, 0, 1} }
func QuatFromEuler(x, y, z float32) Quaternion {
	cx, sx := float32(math.Cos(float64(x/2))), float32(math.Sin(float64(x/2)))
	cy, sy := float32(math.Cos(float64(y/2))), float32(math.Sin(float64(y/2)))
	cz, sz := float32(math.Cos(float64(z/2))), float32(math.Sin(float64(z/2)))
	return [4]float32{
		sx * cy * cz - cx * sy * sz,
		cx * sy * cz + sx * cy * sz,
		cx * cy * sz - sx * sy * sz,
		cx * cy * cz + sx * sy * sz,
	}
}
func QuatSlerp(q1, q2 Quaternion, t float32) Quaternion {
	dot := q1[0]*q2[0] + q1[1]*q2[1] + q1[2]*q2[2] + q1[3]*q2[3]
	if dot < 0 {
		q2 = [4]float32{-q2[0], -q2[1], -q2[2], -q2[3]}
		dot = -dot
	}
	if dot > 0.9995 {
		return QuatLerp(q1, q2, t)
	}
	theta := float32(math.Acos(float64(dot)))
	sinTheta := float32(math.Sin(float64(theta)))
	w1 := float32(math.Sin(float64((1-t)*theta))) / sinTheta
	w2 := float32(math.Sin(float64(t*theta))) / sinTheta
	return Quaternion{
		q1[0]*w1 + q2[0]*w2,
		q1[1]*w1 + q2[1]*w2,
		q1[2]*w1 + q2[2]*w2,
		q1[3]*w1 + q2[3]*w2,
	}
}
func QuatLerp(q1, q2 Quaternion, t float32) Quaternion {
	return Quaternion{
		q1[0] + t*(q2[0]-q1[0]),
		q1[1] + t*(q2[1]-q1[1]),
		q1[2] + t*(q2[2]-q1[2]),
		q1[3] + t*(q2[3]-q1[3]),
	}
}

type Keyframe struct {
	Time float32
	Rot  Quaternion
}

type BoneTrack struct {
	BoneIndex int
	Keyframes []Keyframe
}

type AnimClip struct {
	Name      string
	Duration  float32
	Tracks    [NumBones][]Keyframe
}

func CreateClips() [NumAnims]AnimClip {
	var clips [NumAnims]AnimClip

	// --- IDLE: respiración suave (1s loop) ---
	idle := AnimClip{Name: "idle", Duration: 1.0}
	idle.Tracks[2] = []Keyframe{ // spine
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.02, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0.02, 0, 0)}, {1.0, QuatIdentity()},
	}
	idle.Tracks[6] = []Keyframe{ // leftUpperArm
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0, 0, 0.05)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0, 0, 0.05)}, {1.0, QuatIdentity()},
	}
	idle.Tracks[9] = []Keyframe{ // rightUpperArm
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0, 0, -0.05)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0, 0, -0.05)}, {1.0, QuatIdentity()},
	}
	clips[AnimIdle] = idle

	// --- WALK: caminata (1s loop) ---
	walk := AnimClip{Name: "walk", Duration: 1.0}
	walk.Tracks[12] = []Keyframe{ // leftUpperLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(-0.5, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0.5, 0, 0)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[13] = []Keyframe{ // leftLowerLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.3, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(-0.2, 0, 0)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[15] = []Keyframe{ // rightUpperLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.5, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(-0.5, 0, 0)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[16] = []Keyframe{ // rightLowerLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(-0.2, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0.3, 0, 0)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[6] = []Keyframe{ // leftUpperArm
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.4, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(-0.4, 0, 0)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[9] = []Keyframe{ // rightUpperArm
		{0, QuatIdentity()}, {0.25, QuatFromEuler(-0.4, 0, 0)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0.4, 0, 0)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[2] = []Keyframe{ // spine
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.03, 0, 0.02)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0.03, 0, -0.02)}, {1.0, QuatIdentity()},
	}
	walk.Tracks[5] = []Keyframe{ // head
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0, 0, 0.01)}, {0.5, QuatIdentity()}, {0.75, QuatFromEuler(0, 0, -0.01)}, {1.0, QuatIdentity()},
	}
	clips[AnimWalk] = walk

	// --- TALK: gestos al hablar (1s loop, 8 keyframes) ---
	talk := AnimClip{Name: "talk", Duration: 1.0}
	talk.Tracks[9] = []Keyframe{ // rightUpperArm
		{0, QuatIdentity()}, {0.125, QuatFromEuler(-0.15, 0.1, 0)}, {0.25, QuatIdentity()}, {0.375, QuatFromEuler(-0.1, -0.1, 0.1)},
		{0.5, QuatIdentity()}, {0.625, QuatFromEuler(-0.15, 0.1, 0)}, {0.75, QuatIdentity()}, {0.875, QuatFromEuler(-0.1, -0.1, 0.1)}, {1.0, QuatIdentity()},
	}
	talk.Tracks[10] = []Keyframe{ // rightLowerArm
		{0, QuatIdentity()}, {0.125, QuatFromEuler(-0.2, 0, 0)}, {0.25, QuatIdentity()}, {0.375, QuatFromEuler(-0.1, 0, 0.1)},
		{0.5, QuatIdentity()}, {0.625, QuatFromEuler(-0.2, 0, 0)}, {0.75, QuatIdentity()}, {0.875, QuatFromEuler(-0.1, 0, 0.1)}, {1.0, QuatIdentity()},
	}
	talk.Tracks[2] = []Keyframe{ // spine
		{0, QuatIdentity()}, {0.125, QuatFromEuler(0.02, 0.03, 0)}, {0.25, QuatIdentity()}, {0.375, QuatFromEuler(0.02, -0.03, 0)},
		{0.5, QuatIdentity()}, {0.625, QuatFromEuler(0.02, 0.03, 0)}, {0.75, QuatIdentity()}, {0.875, QuatFromEuler(0.02, -0.03, 0)}, {1.0, QuatIdentity()},
	}
	talk.Tracks[5] = []Keyframe{ // head
		{0, QuatIdentity()}, {0.125, QuatFromEuler(0.03, 0.05, 0)}, {0.25, QuatIdentity()}, {0.375, QuatFromEuler(-0.02, -0.05, 0)},
		{0.5, QuatIdentity()}, {0.625, QuatFromEuler(0.03, 0.05, 0)}, {0.75, QuatIdentity()}, {0.875, QuatFromEuler(-0.02, -0.05, 0)}, {1.0, QuatIdentity()},
	}
	clips[AnimTalk] = talk

	// --- RUN: carrera (0.5s loop) ---
	run := AnimClip{Name: "run", Duration: 0.5}
	run.Tracks[12] = []Keyframe{ // leftUpperLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(-0.8, 0, 0)}, {0.5, QuatIdentity()},
	}
	run.Tracks[13] = []Keyframe{ // leftLowerLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.5, 0, 0)}, {0.5, QuatIdentity()},
	}
	run.Tracks[15] = []Keyframe{ // rightUpperLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.8, 0, 0)}, {0.5, QuatIdentity()},
	}
	run.Tracks[16] = []Keyframe{ // rightLowerLeg
		{0, QuatIdentity()}, {0.25, QuatFromEuler(-0.3, 0, 0)}, {0.5, QuatIdentity()},
	}
	run.Tracks[6] = []Keyframe{ // leftUpperArm
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.6, 0, 0)}, {0.5, QuatIdentity()},
	}
	run.Tracks[9] = []Keyframe{ // rightUpperArm
		{0, QuatIdentity()}, {0.25, QuatFromEuler(-0.6, 0, 0)}, {0.5, QuatIdentity()},
	}
	run.Tracks[2] = []Keyframe{ // spine
		{0, QuatIdentity()}, {0.25, QuatFromEuler(0.06, 0, 0.04)}, {0.5, QuatIdentity()},
	}
	clips[AnimRun] = run

	return clips
}

/* ---------------- Evaluación de clips ---------------- */

func SampleTrack(tracks []Keyframe, time float32, duration float32) [4]float32 {
	if len(tracks) == 0 {
		return [4]float32{0, 0, 0, 1}
	}
	// Loop time
	time = float32(math.Mod(float64(time), float64(duration)))
	if time < 0 {
		time += duration
	}
	// Find keyframes
	for i := 0; i < len(tracks)-1; i++ {
		if time >= tracks[i].Time && time <= tracks[i+1].Time {
			t := (time - tracks[i].Time) / (tracks[i+1].Time - tracks[i].Time)
			return QuatSlerp(tracks[i].Rot, tracks[i+1].Rot, t)
		}
	}
	return tracks[len(tracks)-1].Rot
}

func GetAllClips() [4]AnimClip {
	return CreateClips()
}