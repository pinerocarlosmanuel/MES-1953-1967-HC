// lighting.go - 13 rigs de iluminación por ambiente

package main

type LightData struct {
	Pos       [3]float32
	Color     [3]float32
	Intensity float32
	LightType int     // 0=dir, 1=point, 2=spot, 3=hemi
	Range     float32
	InnerCone float32
	OuterCone float32
	CastShadow float32
}

type LightRig struct {
	Sun      LightData
	HemiSky  [3]float32
	HemiGround [3]float32
	HemiIntensity float32
	FogColor [3]float32
	FogNear, FogFar float32
	Ambient [3]float32
	AmbientIntensity float32
}

var LightRigs = map[string]LightRig{
	"moncada": {
		Sun: LightData{Pos: [3]float32{30, 50, -20}, Color: [3]float32{1.0, 0.85, 0.6}, Intensity: 1.3, LightType: 0, Range: 0, InnerCone: 0, OuterCone: 0, CastShadow: 1},
		HemiSky: [3]float32{1.0, 0.4, 0.2}, HemiGround: [3]float32{0.16, 0.1, 0.04}, HemiIntensity: 0.6,
		FogColor: [3]float32{0.2, 0.1, 0.04}, FogNear: 40, FogFar: 120,
		Ambient: [3]float32{1.0, 0.9, 0.7}, AmbientIntensity: 0.25,
	},
	"playa": {
		Sun: LightData{Pos: [3]float32{15, 60, 30}, Color: [3]float32{0.95, 1.0, 1.05}, Intensity: 1.2, LightType: 0, CastShadow: 1},
		HemiSky: [3]float32{0.53, 0.81, 0.92}, HemiGround: [3]float32{0.76, 0.65, 0.27}, HemiIntensity: 0.65,
		FogColor: [3]float32{0.2, 0.35, 0.55}, FogNear: 35, FogFar: 140,
		Ambient: [3]float32{0.9, 1.0, 1.1}, AmbientIntensity: 0.3,
	},
	"sierra": {
		Sun: LightData{Pos: [3]float32{25, 50, 15}, Color: [3]float32{1.0, 0.95, 0.85}, Intensity: 1.1, CastShadow: 1},
		HemiSky: [3]float32{0.42, 0.54, 0.54}, HemiGround: [3]float32{0.16, 0.23, 0.10}, HemiIntensity: 0.55,
		FogColor: [3]float32{0.15, 0.25, 0.15}, FogNear: 30, FogFar: 100,
		Ambient: [3]float32{0.8, 1.0, 0.8}, AmbientIntensity: 0.2,
	},
	"ciudad": {
		Sun: LightData{Pos: [3]float32{20, 55, -18}, Color: [3]float32{1.0, 0.95, 0.9}, Intensity: 1.0, CastShadow: 1},
		HemiSky: [3]float32{0.53, 0.6, 0.67}, HemiGround: [3]float32{0.29, 0.29, 0.23}, HemiIntensity: 0.5,
		FogColor: [3]float32{0.25, 0.25, 0.35}, FogNear: 25, FogFar: 90,
		Ambient: [3]float32{0.9, 0.9, 1.0}, AmbientIntensity: 0.25,
	},
	"campamento": {
		Sun: LightData{Pos: [3]float32{8, 22, -35}, Color: [3]float32{0.9, 0.75, 0.55}, Intensity: 0.7, CastShadow: 1},
		HemiSky: [3]float32{0.29, 0.23, 0.16}, HemiGround: [3]float32{0.10, 0.06, 0.0}, HemiIntensity: 0.25,
		FogColor: [3]float32{0.1, 0.08, 0.04}, FogNear: 20, FogFar: 70,
		Ambient: [3]float32{0.7, 0.6, 0.5}, AmbientIntensity: 0.15,
	},
	"fortaleza": {
		Sun: LightData{Pos: [3]float32{-10, 28, 6}, Color: [3]float32{0.8, 0.85, 0.95}, Intensity: 0.85, CastShadow: 1},
		HemiSky: [3]float32{0.29, 0.29, 0.35}, HemiGround: [3]float32{0.16, 0.16, 0.16}, HemiIntensity: 0.4,
		FogColor: [3]float32{0.15, 0.15, 0.2}, FogNear: 18, FogFar: 60,
		Ambient: [3]float32{0.6, 0.6, 0.7}, AmbientIntensity: 0.1,
	},
	"palacio": {
		Sun: LightData{Pos: [3]float32{8, 35, 10}, Color: [3]float32{1.0, 0.98, 0.92}, Intensity: 1.15, CastShadow: 1},
		HemiSky: [3]float32{0.67, 0.67, 0.8}, HemiGround: [3]float32{0.35, 0.29, 0.23}, HemiIntensity: 0.45,
		FogColor: [3]float32{0.25, 0.25, 0.35}, FogNear: 25, FogFar: 100,
		Ambient: [3]float32{0.95, 0.95, 1.0}, AmbientIntensity: 0.25,
	},
	"bosque": {
		Sun: LightData{Pos: [3]float32{4, 22, -18}, Color: [3]float32{0.8, 0.95, 0.8}, Intensity: 0.9, CastShadow: 1},
		HemiSky: [3]float32{0.23, 0.35, 0.23}, HemiGround: [3]float32{0.10, 0.16, 0.04}, HemiIntensity: 0.35,
		FogColor: [3]float32{0.12, 0.2, 0.1}, FogNear: 15, FogFar: 55,
		Ambient: [3]float32{0.7, 0.9, 0.7}, AmbientIntensity: 0.18,
	},
	"escuela": {
		Sun: LightData{Pos: [3]float32{0, 45, 0}, Color: [3]float32{0.95, 0.95, 0.9}, Intensity: 1.0, CastShadow: 1},
		HemiSky: [3]float32{0.54, 0.54, 0.48}, HemiGround: [3]float32{0.29, 0.23, 0.16}, HemiIntensity: 0.55,
		FogColor: [3]float32{0.25, 0.25, 0.2}, FogNear: 20, FogFar: 80,
		Ambient: [3]float32{0.9, 0.9, 0.85}, AmbientIntensity: 0.2,
	},
	"plaza": {
		Sun: LightData{Pos: [3]float32{12, 32, 7}, Color: [3]float32{0.95, 1.0, 0.9}, Intensity: 1.05, CastShadow: 1},
		HemiSky: [3]float32{0.48, 0.54, 0.48}, HemiGround: [3]float32{0.29, 0.23, 0.16}, HemiIntensity: 0.5,
		FogColor: [3]float32{0.2, 0.22, 0.18}, FogNear: 22, FogFar: 90,
		Ambient: [3]float32{0.85, 0.9, 0.8}, AmbientIntensity: 0.22,
	},
	"internacional": {
		Sun: LightData{Pos: [3]float32{0, 40, 0}, Color: [3]float32{0.95, 0.95, 0.95}, Intensity: 1.0, CastShadow: 1},
		HemiSky: [3]float32{0.54, 0.54, 0.54}, HemiGround: [3]float32{0.29, 0.29, 0.29}, HemiIntensity: 0.55,
		FogColor: [3]float32{0.25, 0.25, 0.25}, FogNear: 20, FogFar: 80,
		Ambient: [3]float32{0.9, 0.9, 0.9}, AmbientIntensity: 0.2,
	},
	"mar": {
		Sun: LightData{Pos: [3]float32{15, 60, 30}, Color: [3]float32{0.95, 1.0, 1.05}, Intensity: 1.2, CastShadow: 1},
		HemiSky: [3]float32{0.53, 0.81, 0.92}, HemiGround: [3]float32{0.76, 0.65, 0.27}, HemiIntensity: 0.65,
		FogColor: [3]float32{0.2, 0.35, 0.55}, FogNear: 35, FogFar: 140,
		Ambient: [3]float32{0.9, 1.0, 1.1}, AmbientIntensity: 0.3,
	},
	"campo": {
		Sun: LightData{Pos: [3]float32{25, 50, 15}, Color: [3]float32{1.0, 0.95, 0.85}, Intensity: 1.1, CastShadow: 1},
		HemiSky: [3]float32{0.42, 0.54, 0.40}, HemiGround: [3]float32{0.16, 0.23, 0.10}, HemiIntensity: 0.55,
		FogColor: [3]float32{0.15, 0.25, 0.15}, FogNear: 30, FogFar: 100,
		Ambient: [3]float32{0.8, 1.0, 0.8}, AmbientIntensity: 0.2,
	},
}

func GetLightRig(envType string) LightRig {
	if r, ok := LightRigs[envType]; ok {
		return r
	}
	return LightRigs["sierra"]
}

func WriteLighting(fd *FrameData, envType string) {
	rig := GetLightRig(envType)

	// Sun (dir light)
	fd.SetLight(0,
		rig.Sun.Pos[0], rig.Sun.Pos[1], rig.Sun.Pos[2],
		rig.Sun.Color[0], rig.Sun.Color[1], rig.Sun.Color[2],
		rig.Sun.Intensity, 0, 0, 0, 0, 1)

	// Hemisphere sky
	fd.SetLight(1,
		0, 0, 0,
		rig.HemiSky[0], rig.HemiSky[1], rig.HemiSky[2],
		rig.HemiIntensity, 2, 0, 0, 0, 0)

	// Hemisphere ground / ambient fill
	fd.SetLight(2,
		0, 0, 0,
		rig.HemiGround[0], rig.HemiGround[1], rig.HemiGround[2],
		rig.HemiIntensity, 3, 0, 0, 0, 0)

	// Ambient
	fd.SetLight(3,
		0, 0, 0,
		rig.Ambient[0], rig.Ambient[1], rig.Ambient[2],
		rig.AmbientIntensity, 3, 0, 0, 0, 0)
}