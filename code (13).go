package main

import (
	"fmt"
	"math"
)

type WeatherState struct {
	Hour        float64
	AmbientTemp float64 // 真の外気温 (℃)
	SolarRad    float64 // 日射量 (W/m^2)
	WindSpeed   float64 // 風速 (m/s)
}

func getWeather(hour float64) WeatherState {
	// 14時に最高気温(26℃)、2時に最低気温(14℃)となる正弦波
	ambient := 20.0 + 6.0*math.Sin((hour-8.0)*math.Pi/12.0)

	// 6時〜18時の間に日射あり（12時にピーク 800 W/m^2）
	solar := 0.0
	if hour >= 6.0 && hour <= 18.0 {
		solar = 800.0 * math.Sin((hour-6.0)*math.Pi/12.0)
	}

	// 風速の緩やかな変動 (1.0 〜 3.0 m/s)
	wind := 2.0 + 1.0*math.Cos((hour-15.0)*math.Pi/12.0)

	return WeatherState{hour, ambient, solar, wind}
}

func main() {
	dt := 0.5 // 30分刻み
	boxTemp := getWeather(0).AmbientTemp
	rawTemp := boxTemp

	fmt.Println("時刻  | 外気温 | 日射量  | 風速  | 百葉箱内 | 直射日光下")
	fmt.Println("------+--------+---------+-------+----------+-----------")

	for h := 0.0; h <= 24.0; h += dt {
		w := getWeather(h)

		// 1. 直射日光下の温度計（日射の影響を強く受け、熱容量が小さい）
		rawTarget := w.AmbientTemp + (0.015*w.SolarRad)/(1.0+0.5*w.WindSpeed)
		rawTemp += (rawTarget - rawTemp) * (dt / 0.15)

		// 2. 百葉箱（日射を95%遮蔽し、風速に応じた換気と筐体の熱容量を持つ）
		ventilation := 1.2 + 0.8*w.WindSpeed
		boxTarget := w.AmbientTemp + (0.0008*w.SolarRad)/ventilation
		timeConstant := 0.6 / (1.0 + 0.3*w.WindSpeed)
		boxTemp += (boxTarget - boxTemp) * (dt / timeConstant)

		if math.Mod(h, 2.0) == 0 {
			fmt.Printf("%02.0f:00 | %5.1f℃ | %5.0fW  | %4.1fm |  %5.1f℃  |   %5.1f℃\n",
				h, w.AmbientTemp, w.SolarRad, w.WindSpeed, boxTemp, rawTemp)
		}
	}
}
