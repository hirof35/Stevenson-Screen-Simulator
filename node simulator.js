function getWeather(hour) {
  // 14時に最高気温(26℃)、2時に最低気温(14℃)
  const ambientTemp = 20.0 + 6.0 * Math.sin(((hour - 8.0) * Math.PI) / 12.0);

  // 6時〜18時の間に日射あり（12時にピーク 800 W/m^2）
  const solarRad =
    hour >= 6.0 && hour <= 18.0
      ? 800.0 * Math.sin(((hour - 6.0) * Math.PI) / 12.0)
      : 0.0;

  // 風速の変動 (1.0 〜 3.0 m/s)
  const windSpeed = 2.0 + 1.0 * Math.cos(((hour - 15.0) * Math.PI) / 12.0);

  return { hour, ambientTemp, solarRad, windSpeed };
}

function runSimulation() {
  const dt = 0.5;
  let boxTemp = getWeather(0).ambientTemp;
  let rawTemp = boxTemp;
  const results = [];

  for (let h = 0.0; h <= 24.0; h += dt) {
    const w = getWeather(h);

    // 1. 直射日光下の温度計
    const rawTarget =
      w.ambientTemp + (0.015 * w.solarRad) / (1.0 + 0.5 * w.windSpeed);
    rawTemp += (rawTarget - rawTemp) * (dt / 0.15);

    // 2. 百葉箱内部
    const ventilation = 1.2 + 0.8 * w.windSpeed;
    const boxTarget = w.ambientTemp + (0.0008 * w.solarRad) / ventilation;
    const timeConstant = 0.6 / (1.0 + 0.3 * w.windSpeed);
    boxTemp += (boxTarget - boxTemp) * (dt / timeConstant);

    if (h % 2.0 === 0) {
      results.push({
        時刻: `${String(h).padStart(2, "0")}:00`,
        外気温: `${w.ambientTemp.toFixed(1)}℃`,
        日射量: `${w.solarRad.toFixed(0)}W/m²`,
        風速: `${w.windSpeed.toFixed(1)}m/s`,
        百葉箱内: `${boxTemp.toFixed(1)}℃`,
        直射日光下: `${rawTemp.toFixed(1)}℃`,
      });
    }
  }

  console.table(results);
}

runSimulation();
