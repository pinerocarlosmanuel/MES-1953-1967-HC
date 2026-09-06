// animator.go - CharacterAnimator: create, play, update, crossfade

package main

import "math"

var STYLES = [5][4][3]uint8{
	{{0x3e, 0x6b, 0x3e}, {0x5a, 0x46, 0x30}, {0x2d, 0x4d, 0x2d}, {0xc9, 0x8d, 0x5f}}, // verde militar
	{{0x8d, 0x6e, 0x63}, {0x4e, 0x34, 0x2e}, {0x6d, 0x4c, 0x41}, {0xc4, 0x9a, 0x6c}}, // marrón
	{{0x75, 0x75, 0x75}, {0x37, 0x47, 0x4f}, {0x45, 0x5a, 0x64}, {0xc9, 0x8d, 0x5f}}, // gris
	{{0xb7, 0x1c, 0x1c}, {0x26, 0x32, 0x38}, {0x1b, 0x1b, 0x1b}, {0xc4, 0x9a, 0x6c}}, // rojo
	{{0xf5, 0xf5, 0xf5}, {0x26, 0x32, 0x38}, {0x37, 0x47, 0x4f}, {0xc9, 0x8d, 0x5f}}, // blanco
}

type AnimState struct {
	Name       string
	StartTime  float32
	Weight     float32
	ActionIdx  int
}

type Character struct {
	StyleIdx     int
	Skeleton     *Skeleton
	Geometry     *SkinnedGeometry
	Clips        [4]AnimClip
	Mixer        *AnimationMixer
	CurrentAnim  int
	PrevAnim     int
	Action       *AnimationAction
	PrevAction   *AnimationAction
	CrossfadeTime float32
	CrossfadeDur  float32
	Phase         float32
}

type AnimationMixer struct {
	Root *Skeleton
	Time float32
}

type AnimationAction struct {
	Clip       *AnimClip
	Weight     float32
	Time       float32
	Paused     bool
	Loop       bool
	EffectiveWeight float32
}

func NewAnimationMixer(root *Skeleton) *AnimationMixer {
	return &AnimationMixer{Root: root, Time: 0}
}

func (m *AnimationMixer) Update(dt float32) {
	m.Time += dt
}

func (m *AnimationMixer) ClipAction(clip *AnimClip) *AnimationAction {
	return &AnimationAction{
		Clip: clip,
		Weight: 1.0,
		Time: 0,
		Loop: true,
	}
}

func CreateCharacter(styleIdx int, opts CharacterOpts) *Character {
	if styleIdx < 0 || styleIdx >= len(STYLES) {
		styleIdx = 0
	}

	skel := NewSkeleton()
	geo := CreateSkinnedGeometry()
	clips := CreateClips()
	mixer := NewAnimationMixer(skel)

	c := &Character{
		StyleIdx:  styleIdx,
		Skeleton:  skel,
		Geometry:  geo,
		Clips:     clips,
		Mixer:     mixer,
		CurrentAnim: AnimIdle,
		Phase:       float32(math.Mod(float64(styleIdx*13), 6.2831853)),
	}

	// Play idle by default
	idleAction := mixer.ClipAction(&c.Clips[AnimIdle])
	idleAction.Play()
	c.Action = idleAction
	c.CurrentAnim = AnimIdle

	return c
}

type CharacterOpts struct {
	Weapon bool
}

func (c *Character) Play(name string, transitionTime float32) {
	animIdx := -1
	switch name {
	case "idle": animIdx = AnimIdle
	case "walk": animIdx = AnimWalk
	case "talk": animIdx = AnimTalk
	case "run": animIdx = AnimRun
	}
	if animIdx < 0 || animIdx >= NumAnims {
		return
	}
	if c.CurrentAnim == animIdx {
		return
	}

	newAction := c.Mixer.ClipAction(&c.Clips[animIdx])
	newAction.Reset()
	newAction.Weight = 0
	newAction.Play()

	if c.Action != nil {
		c.Action.CrossFadeTo(newAction, transitionTime, true)
		c.PrevAction = c.Action
		c.PrevAnim = c.CurrentAnim
	} else {
		newAction.Weight = 1
	}
	c.Action = newAction
	c.CurrentAnim = animIdx
	c.CrossfadeDur = transitionTime
	c.CrossfadeTime = 0
}

func (c *Character) Update(dt float32) {
	c.Mixer.Update(dt)
	c.Phase += dt

	clip := &c.Clips[c.CurrentAnim]
	dur := clip.Duration

	var wCur float32 = 1
	if c.PrevAction != nil {
		c.CrossfadeTime += dt
		t := c.CrossfadeTime / c.CrossfadeDur
		if t >= 1.0 {
			c.PrevAction.Stop()
			c.PrevAction = nil
		} else {
			wCur = t
		}
	}

	for i := 0; i < NumBones; i++ {
		q := SampleTrack(clip.Tracks[i], c.Mixer.Time, dur)
		if c.PrevAction != nil && c.PrevAnim >= 0 && c.PrevAnim < NumAnims {
			pq := SampleTrack(c.Clips[c.PrevAnim].Tracks[i], c.Mixer.Time, c.Clips[c.PrevAnim].Duration)
			q = QuatSlerp(pq, q, wCur)
		}
		c.Skeleton.Bones[i].Rot = q
	}

	c.Skeleton.UpdateBoneMatrices()
}

func (c *Character) GetBoneMatrices() [][16]float32 {
	return c.Skeleton.GetBoneMatrices()
}

func (c *Character) GetGeometry() *SkinnedGeometry {
	return c.Geometry
}

func (c *Character) GetStyle() [4][3]uint8 {
	return STYLES[c.StyleIdx]
}

/* AnimationAction methods */

func (a *AnimationAction) Play() {
	a.Paused = false
}
func (a *AnimationAction) Stop() {
	a.Paused = true
}
func (a *AnimationAction) Reset() {
	a.Time = 0
}
func (a *AnimationAction) CrossFadeTo(target *AnimationAction, duration float32, loop bool) {
	target.Loop = loop
	// Weight interpolation handled by caller
}