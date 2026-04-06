//
//  WeatherResponse.swift
//  Weather
//
//  Created by User on 02.04.2026.
//


import Foundation
import CoreLocation


struct WeatherResponse: Codable {
    let location: WeatherLocation
    let current:  CurrentWeather
    let forecast: Forecast
}

// MARK: - Location
struct WeatherLocation: Codable {
    let name:           String   // "London"
    let region:         String   // "City of London"
    let country:        String   // "United Kingdom"
    let lat:            Double   // 51.52
    let lon:            Double   // -0.11
    let tzId:           String   // "Europe/London"
    let localtimeEpoch: Int      // Unix timestamp
    let localtime:      String   // "2024-04-01 14:30"

    enum CodingKeys: String, CodingKey {
        case name, region, country, lat, lon
        case tzId           = "tz_id"
        case localtimeEpoch = "localtime_epoch"
        case localtime
    }
}

// MARK: - Condition (используется в current и hour)
struct Condition: Codable {
    let text: String   // "Partly cloudy"
    let icon: String   // "//cdn.weatherapi.com/weather/64x64/day/116.png"
    let code: Int      // 1003
}

// MARK: - Текущая погода
struct CurrentWeather: Codable {
    let lastUpdatedEpoch: Int       // Unix timestamp
    let lastUpdated:      String    // "2024-04-01 14:15"
    let tempC:            Double    // 12.0
    let tempF:            Double    // 53.6
    let isDay:            Int       // 1 = день, 0 = ночь
    let condition:        Condition
    let windMph:          Double    // скорость ветра в mph
    let windKph:          Double    // скорость ветра в км/ч
    let windDegree:       Int       // направление в градусах
    let windDir:          String    // "WSW"
    let pressureMb:       Double    // давление в мбар
    let precipMm:         Double    // осадки в мм
    let humidity:         Int       // влажность %
    let cloud:            Int       // облачность %
    let feelslikeC:       Double    // ощущаемая температура °C
    let feelslikeF:       Double
    let visKm:            Double    // видимость в км
    let uv:               Double    // UV-индекс
    let gustKph:          Double    // порывы ветра км/ч

    enum CodingKeys: String, CodingKey {
        case lastUpdatedEpoch = "last_updated_epoch"
        case lastUpdated      = "last_updated"
        case tempC            = "temp_c"
        case tempF            = "temp_f"
        case isDay            = "is_day"
        case condition
        case windMph          = "wind_mph"
        case windKph          = "wind_kph"
        case windDegree       = "wind_degree"
        case windDir          = "wind_dir"
        case pressureMb       = "pressure_mb"
        case precipMm         = "precip_mm"
        case humidity, cloud
        case feelslikeC       = "feelslike_c"
        case feelslikeF       = "feelslike_f"
        case visKm            = "vis_km"
        case uv
        case gustKph          = "gust_kph"
    }
}

// MARK: - Forecast (обёртка)
struct Forecast: Codable {
    let forecastday: [ForecastDay]
}

// MARK: - Один день прогноза
struct ForecastDay: Codable {
    let date:      String     // "2024-04-01"
    let dateEpoch: Int        // Unix timestamp
    let day:       DaySummary
    let astro:     Astro
    let hour:      [HourWeather]

    enum CodingKeys: String, CodingKey {
        case date
        case dateEpoch = "date_epoch"
        case day, astro, hour
    }
}

// MARK: - Дневная сводка
struct DaySummary: Codable {
    let maxtempC:         Double   // макс. температура °C
    let mintempC:         Double   // мин. температура °C
    let avgtempC:         Double   // средняя температура °C
    let maxwindKph:       Double   // макс. скорость ветра
    let totalprecipMm:    Double   // суммарные осадки мм
    let avghumidity:      Double   // средняя влажность %
    let avgvisKm:         Double   // средняя видимость
    let uv:               Double   // UV-индекс
    let dailyChanceOfRain: Int     // вероятность дождя %
    let dailyChanceOfSnow: Int     // вероятность снега %
    let condition:        Condition

    enum CodingKeys: String, CodingKey {
        case maxtempC          = "maxtemp_c"
        case mintempC          = "mintemp_c"
        case avgtempC          = "avgtemp_c"
        case maxwindKph        = "maxwind_kph"
        case totalprecipMm     = "totalprecip_mm"
        case avghumidity
        case avgvisKm          = "avgvis_km"
        case uv
        case dailyChanceOfRain = "daily_chance_of_rain"
        case dailyChanceOfSnow = "daily_chance_of_snow"
        case condition
    }
}

// MARK: - Астрономия
struct Astro: Codable {
    let sunrise:          String   // "06:22 AM"
    let sunset:           String   // "07:51 PM"
    let moonrise:         String   // "10:15 PM"
    let moonset:          String   // "07:40 AM"
    let moonPhase:        String   // "Waning Gibbous"
    let moonIllumination: Int      // %

    enum CodingKeys: String, CodingKey {
        case sunrise, sunset, moonrise, moonset
        case moonPhase        = "moon_phase"
        case moonIllumination = "moon_illumination"
    }
}

// MARK: - Почасовые данные
struct HourWeather: Codable {
    let timeEpoch:   Int       // Unix timestamp
    let time:        String    // "2024-04-01 13:00"
    let tempC:       Double
    let tempF:       Double
    let isDay:       Int
    let condition:   Condition
    let windKph:     Double
    let windDegree:  Int
    let windDir:     String
    let pressureMb:  Double
    let precipMm:    Double
    let humidity:    Int
    let cloud:       Int
    let feelslikeC:  Double
    let feelslikeF:  Double
    let windchillC:  Double    // охлаждение ветром
    let heatindexC:  Double    // тепловой индекс
    let dewpointC:   Double    // точка росы
    let willItRain:  Int       // 0 или 1
    let chanceOfRain: Int      // вероятность %
    let willItSnow:  Int
    let chanceOfSnow: Int
    let visKm:       Double
    let gustKph:     Double
    let uv:          Double

    enum CodingKeys: String, CodingKey {
        case timeEpoch    = "time_epoch"
        case time
        case tempC        = "temp_c"
        case tempF        = "temp_f"
        case isDay        = "is_day"
        case condition
        case windKph      = "wind_kph"
        case windDegree   = "wind_degree"
        case windDir      = "wind_dir"
        case pressureMb   = "pressure_mb"
        case precipMm     = "precip_mm"
        case humidity, cloud
        case feelslikeC   = "feelslike_c"
        case feelslikeF   = "feelslike_f"
        case windchillC   = "windchill_c"
        case heatindexC   = "heatindex_c"
        case dewpointC    = "dewpoint_c"
        case willItRain   = "will_it_rain"
        case chanceOfRain = "chance_of_rain"
        case willItSnow   = "will_it_snow"
        case chanceOfSnow = "chance_of_snow"
        case visKm        = "vis_km"
        case gustKph      = "gust_kph"
        case uv
    }
}


extension HourWeather {
    var weatherEmoji: String {
        WeatherEmojiMapper.emoji(for: condition.code, isDay: isDay == 1)
    }
}

extension CurrentWeather {
    var weatherEmoji: String {
        WeatherEmojiMapper.emoji(for: condition.code, isDay: isDay == 1)
    }
}

struct WeatherEmojiMapper {
    static func emoji(for code: Int, isDay: Bool) -> String {
        switch code {

        // ✅ Ясно
        case 1000:
            return isDay ? "☀️" : "🌙"

        // ✅ Малооблачно
        case 1003:
            return isDay ? "🌤" : "🌙"

        // ✅ Облачно
        case 1006:
            return isDay ? "⛅" : "☁️"

        // ✅ Пасмурно
        case 1009:
            return "☁️"

        // ✅ Туман / дымка
        case 1030, 1135, 1147:
            return "🌫"

        // ✅ Морось
        case 1150, 1153, 1168, 1171:
            return "🌦"

        // ✅ Небольшой дождь / местами дождь
        case 1063, 1180, 1183:
            return isDay ? "🌦" : "🌧"

        // ✅ Умеренный / сильный дождь
        case 1186, 1189, 1192, 1195:
            return "🌧"

        // ✅ Ливень
        case 1240, 1243, 1246:
            return "🌧"

        // ✅ Снег / метель
        case 1066, 1210, 1213, 1216, 1219, 1222, 1225, 1255, 1258:
            return "🌨"

        // ✅ Снегопад сильный
        case 1114, 1117:
            return "❄️"

        // ✅ Слякоть / ледяной дождь
        case 1069, 1072, 1198, 1201, 1204, 1207, 1249, 1252:
            return "🌨"

        // ✅ Гроза
        case 1087, 1273, 1276:
            return "⛈"

        // ✅ Гроза со снегом
        case 1279, 1282:
            return "⛈"

        default:
            return isDay ? "🌡" : "🌙"
        }
    }
}
