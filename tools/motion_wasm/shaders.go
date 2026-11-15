// shaders.go - Uniforms por frame para shaders GLSL

package main

import "math"

func UpdateShaderWater(fd *FrameData, simTime float32, sunDir [3]float32, useWasmWaves bool) {
	var wf float32
	if useWasmWaves {
		wf = 1
	}
	fd.SetShaderWater(
		float32(math.Mod(float64(simTime), 1000)),
		wf,
		0.039, 0.165, 0.353, // deep
		0.165, 0.478, 0.8,   // shallow
		0.91, 0.91, 0.94,    // foam
		sunDir[0], sunDir[1], sunDir[2],
	)
}

func UpdateShaderGrass(fd *FrameData, simTime float32, windStrength float32) {
	fd.SetShaderGrass(
		float32(math.Mod(float64(simTime), 1000)),
		windStrength,
		0.165, 0.353, 0.102, // base
		0.416, 0.667, 0.227, // tip
	)
}

func UpdateShaderCloth(fd *FrameData, simTime float32, color [3]uint8) {
	fd.SetShaderCloth(
		float32(math.Mod(float64(simTime), 1000)),
		0.15,
		float32(color[0])/255.0,
		float32(color[1])/255.0,
		float32(color[2])/255.0,
	)
}

func UpdateShaderGodRay(fd *FrameData, lightPos [2]float32, intensity, density, weight, decay float32, samples float32) {
	fd.SetShaderGodRay(
		lightPos[0], lightPos[1],
		intensity,
		density,
		weight,
		decay,
		samples,
	)
}
