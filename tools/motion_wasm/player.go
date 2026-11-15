// player.go - Máquina de estados del reproductor (timeline de beats)

package main

type BeatInfo struct {
	Env      string
	Shot     ShotType
	TalkChar int
	Duration float32
	IsQuiz   bool
}

type Player struct {
	beats   []BeatInfo
	idx     int
	timer   float32
	changed bool
}

func NewPlayer(beats []BeatInfo) *Player {
	return &Player{beats: beats, idx: 0, timer: 0, changed: true}
}

func (p *Player) Current() BeatInfo {
	if p.idx < 0 || p.idx >= len(p.beats) {
		return BeatInfo{Env: "sierra", Shot: ShotHold}
	}
	return p.beats[p.idx]
}

func (p *Player) Index() int { return p.idx }

func (p *Player) Update(dt float32) (idx int, changed bool) {
	if len(p.beats) == 0 {
		return 0, false
	}
	p.timer += dt
	cur := p.beats[p.idx]
	if p.timer >= cur.Duration {
		p.idx = (p.idx + 1) % len(p.beats)
		p.timer = 0
		p.changed = true
	}
	return p.idx, p.changed
}

func (p *Player) IsQuiz() bool {
	return p.Current().IsQuiz
}
