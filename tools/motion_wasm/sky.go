// sky.go - Sky dome 13 presets por ambiente

package main

type SkyPreset struct {
	Top, Horizon, Bottom [3]float32
	SunPos               [3]float32
	SunSize, Exposure    float32
}

var SkyPresets = map[string]SkyPreset{
	"moncada":    {Top: [3]float32{0.10, 0.04, 0.02}, Horizon: [3]float32{1.0, 0.42, 0.27}, Bottom: [3]float32{1.0, 0.6, 0.27}, SunPos: [3]float32{0.7, 0.3, -0.5}, SunSize: 0.05, Exposure: 1.0},
	"playa":      {Top: [3]float32{0.04, 0.16, 0.29}, Horizon: [3]float32{0.53, 0.81, 0.92}, Bottom: [3]float32{0.63, 0.85, 0.94}, SunPos: [3]float32{0.2, 0.8, 0.5}, SunSize: 0.04, Exposure: 1.1},
	"sierra":     {Top: [3]float32{0.05, 0.16, 0.10}, Horizon: [3]float32{0.42, 0.54, 0.54}, Bottom: [3]float32{0.54, 0.67, 0.54}, SunPos: [3]float32{0.5, 0.7, 0.3}, SunSize: 0.04, Exposure: 1.0},
	"ciudad":     {Top: [3]float32{0.10, 0.10, 0.16}, Horizon: [3]float32{0.53, 0.6, 0.67}, Bottom: [3]float32{0.67, 0.8, 0.8}, SunPos: [3]float32{0.3, 0.6, -0.4}, SunSize: 0.04, Exposure: 0.95},
	"campamento": {Top: [3]float32{0.04, 0.04, 0.02}, Horizon: [3]float32{0.29, 0.23, 0.16}, Bottom: [3]float32{0.42, 0.35, 0.23}, SunPos: [3]float32{0.1, 0.2, -0.8}, SunSize: 0.05, Exposure: 0.9},
	"fortaleza":  {Top: [3]float32{0.04, 0.04, 0.04}, Horizon: [3]float32{0.29, 0.29, 0.35}, Bottom: [3]float32{0.42, 0.42, 0.48}, SunPos: [3]float32{-0.3, 0.5, 0.2}, SunSize: 0.05, Exposure: 0.85},
	"palacio":    {Top: [3]float32{0.10, 0.16, 0.23}, Horizon: [3]float32{0.67, 0.67, 0.8}, Bottom: [3]float32{0.8, 0.8, 0.93}, SunPos: [3]float32{0.2, 0.7, 0.3}, SunSize: 0.04, Exposure: 1.05},
	"bosque":     {Top: [3]float32{0.04, 0.10, 0.04}, Horizon: [3]float32{0.23, 0.35, 0.23}, Bottom: [3]float32{0.35, 0.48, 0.35}, SunPos: [3]float32{0.1, 0.4, -0.6}, SunSize: 0.05, Exposure: 0.9},
	"escuela":    {Top: [3]float32{0.10, 0.10, 0.10}, Horizon: [3]float32{0.54, 0.54, 0.48}, Bottom: [3]float32{0.67, 0.67, 0.6}, SunPos: [3]float32{0, 0.9, 0}, SunSize: 0.04, Exposure: 1.0},
	"plaza":      {Top: [3]float32{0.10, 0.16, 0.10}, Horizon: [3]float32{0.48, 0.54, 0.48}, Bottom: [3]float32{0.6, 0.67, 0.6}, SunPos: [3]float32{0.3, 0.6, 0.2}, SunSize: 0.04, Exposure: 1.0},
	"internacional": {Top: [3]float32{0.10, 0.10, 0.10}, Horizon: [3]float32{0.54, 0.54, 0.54}, Bottom: [3]float32{0.67, 0.67, 0.67}, SunPos: [3]float32{0, 0.9, 0}, SunSize: 0.04, Exposure: 1.0},
	"mar":           {Top: [3]float32{0.04, 0.16, 0.29}, Horizon: [3]float32{0.53, 0.81, 0.92}, Bottom: [3]float32{0.63, 0.85, 0.94}, SunPos: [3]float32{0.2, 0.8, 0.5}, SunSize: 0.04, Exposure: 1.1},
	"campo":         {Top: [3]float32{0.05, 0.18, 0.10}, Horizon: [3]float32{0.45, 0.58, 0.40}, Bottom: [3]float32{0.55, 0.68, 0.45}, SunPos: [3]float32{0.5, 0.7, 0.3}, SunSize: 0.04, Exposure: 1.0},
}

func GetSkyPreset(envType string) SkyPreset {
	if p, ok := SkyPresets[envType]; ok {
		return p
	}
	return SkyPresets["sierra"]
}

func WriteSky(fd *FrameData, envType string) {
	p := GetSkyPreset(envType)
	fd.SetSky(
		p.Top[0], p.Top[1], p.Top[2],
		p.Horizon[0], p.Horizon[1], p.Horizon[2],
		p.Bottom[0], p.Bottom[1], p.Bottom[2],
		p.SunPos[0], p.SunPos[1], p.SunPos[2],
		p.SunSize, p.Exposure,
	)
}

func GetSunPosition(envType string) [3]float32 {
	return GetSkyPreset(envType).SunPos
}