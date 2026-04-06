//
//  WeatherData.swift
//  Weather
//
//  Created by User on 04.04.2026.
//

import Foundation

// MARK: - Models
 
struct WeatherData {
    let city: String
    let temperature: Int
    let condition: String
    let high: Int
    let low: Int
    let humidity: Int
    let windSpeed: Int
    let windDir: String
    let visibility: Int
    let visibilityDesc: String
    let feelsLike: Int
    let feelsLikeDesc: String
    let humidityDesc: String
    let hourly: [HourlyWeather]
    let daily: [DailyWeather]
}

 
struct HourlyWeather {
    let time: String
    let icon: String
    let temperature: Int
    let isNow: Bool
    let isTomorrow: Bool
}
 
struct DailyWeather {
    let day: String
    let icon: String
    let low: Int
    let high: Int
    let fillPercent: CGFloat
}

// MARK: - WeatherResponse extension create WeatherData

extension WeatherResponse {
    
    func toWeatherData() -> WeatherData {
        
        let hourlyWeathers = buildHourly()
        let dailyWeathers = buildDaily()
        
        return WeatherData(
            city:           location.name,
            temperature:    Int(current.tempC.rounded()),
            condition:      current.condition.text,
            high:           Int((forecast.forecastday.first?.day.maxtempC ?? 0).rounded()),
            low:            Int((forecast.forecastday.first?.day.mintempC ?? 0).rounded()),
            humidity:       current.humidity,
            windSpeed:      Int(current.windKph.rounded()),
            windDir:        windDir(current.windDir),
            visibility:     Int(current.visKm.rounded()),
            visibilityDesc: visibilityDescription(current.visKm),
            feelsLike:      Int(current.feelslikeC.rounded()),
            feelsLikeDesc:  feelsLikeDescription(actual: current.tempC, feelsLike: current.feelslikeC),
            humidityDesc:   humidityDescription(current.humidity),
            hourly:         hourlyWeathers,
            daily:          dailyWeathers
        )
    }
    
    // MARK: Влажность
    private func humidityDescription(_ humidity: Int) -> String {
        switch humidity {
        case 0..<30:   return String.localized("humidity.low")
        case 30..<50:  return String.localized("humidity.comfortable")
        case 50..<70:  return String.localized("humidity.normal")
        case 70..<85:  return String.localized("humidity.high")
        default:       return String.localized("humidity.very_high")
        }
    }
    
    // MARK: Направление ветра
    private func windDir(_ dir: String) -> String {
        switch dir {
        case "N":   return String.localized("wind_direction_N")
        case "NNE": return String.localized("wind_direction_NNE")
        case "NE":  return String.localized("wind_direction_NE")
        case "ENE": return String.localized("wind_direction_ENE")
        case "E":   return String.localized("wind_direction_E")
        case "ESE": return String.localized("wind_direction_ESE")
        case "SE":  return String.localized("wind_direction_SE")
        case "SSE": return String.localized("wind_direction_SSE")
        case "S":   return String.localized("wind_direction_S")
        case "SSW": return String.localized("wind_direction_SSW")
        case "SW":  return String.localized("wind_direction_SW")
        case "WSW": return String.localized("wind_direction_WSW")
        case "W":   return String.localized("wind_direction_W")
        case "WNW": return String.localized("wind_direction_WNW")
        case "NW":  return String.localized("wind_direction_NW")
        case "NNW": return String.localized("wind_direction_NNW")
            
        default:    return dir
        }
    }
    
    // MARK: - Видимость
    private func visibilityDescription(_ visKm: Double) -> String {
        switch visKm {
        case 0..<1:   return String.localized("visibility_very_poor")
        case 1..<4:   return String.localized("visibility_poor")
        case 4..<7:   return String.localized("visibility_moderate")
        case 7..<10:  return String.localized("visibility_good")
        default:      return String.localized("visibility_excellent")
        }
    }
    
    // MARK: - Ощущается
    private func feelsLikeDescription(actual: Double, feelsLike: Double) -> String {
        let diff = feelsLike - actual
        switch diff {
        case ..<(-5):   return String.localized("feels_like.much_colder")
        case -5..<(-2): return String.localized("feels_like.colder")
        case -2..<2:    return String.localized("feels_like.same")
        case 2..<5:     return String.localized("feels_like.warmer")
        default:        return String.localized("feels_like.much_warmer")
        }
    }
    
    
    // MARK: - Build Hourly
    
    private func buildHourly() -> [HourlyWeather] {
        guard forecast.forecastday.count >= 2 else { return [] }

        let timeZone    = TimeZone(identifier: location.tzId) ?? .current
        var calendar    = Calendar.current
        calendar.timeZone = timeZone

        let now         = Date()
        let currentHour = calendar.component(.hour, from: now)

        var hourly: [HourlyWeather] = []

        // Сегодня
        for hour in forecast.forecastday[0].hour {
            let date    = Date(timeIntervalSince1970: TimeInterval(hour.timeEpoch))
            let hourNum = calendar.component(.hour, from: date)
            guard hourNum >= currentHour else { continue }

            let isNow = hourNum == currentHour

            hourly.append(HourlyWeather(
                time:        isNow ? String.localized("now") : "\(hourNum):00",
                icon:        WeatherEmojiMapper.emoji(for: hour.condition.code, isDay: hour.isDay == 1),
                temperature: Int(hour.tempC.rounded()),
                isNow:       isNow,
                isTomorrow:  false
            ))
        }

        // Разделитель
        hourly.append(HourlyWeather(
            time:        "—",
            icon:        "—",
            temperature: 0,
            isNow:       false,
            isTomorrow:  true
        ))

        // Завтра
        for hour in forecast.forecastday[1].hour {
            let date    = Date(timeIntervalSince1970: TimeInterval(hour.timeEpoch))
            let hourNum = calendar.component(.hour, from: date)

            hourly.append(HourlyWeather(
                time:        "\(hourNum):00",
                icon:        WeatherEmojiMapper.emoji(for: hour.condition.code, isDay: hour.isDay == 1),
                temperature: Int(hour.tempC.rounded()),
                isNow:       false,
                isTomorrow:  true
            ))
        }

        return hourly
    }
    
    // MARK: - Build Daily
    
    private func buildDaily() -> [DailyWeather] {
        // Берём все 3 дня (или сколько есть)
        let days = forecast.forecastday
        
        // Находим глобальный min/max для расчёта fillPercent
        let allMaxTemps = days.map { $0.day.maxtempC }
        let allMinTemps = days.map { $0.day.mintempC }
        let globalMax   = allMaxTemps.max() ?? 1
        let globalMin   = allMinTemps.min() ?? 0
        let globalRange = globalMax - globalMin
        
        return days.enumerated().map { index, forecastDay in
            let high = forecastDay.day.maxtempC
            let low  = forecastDay.day.mintempC
            
            // fillPercent — насколько тепло этот день относительно всех дней
            let fill: CGFloat = globalRange > 0
            ? CGFloat((high - globalMin) / globalRange)
            : 0.5
            
            return DailyWeather(
                day:         dayLabel(for: forecastDay.date, index: index),
                icon:        WeatherEmojiMapper.emoji(for: forecastDay.day.condition.code, isDay: true),
                low:         Int(low.rounded()),
                high:        Int(high.rounded()),
                fillPercent: min(max(fill, 0), 1) // зажимаем 0...1
            )
        }
    }
    
    // MARK: - Helpers
    
    /// "Today" / "Wed" / "Thu"
    private func dayLabel(for dateString: String, index: Int) -> String {
        switch index {
        case 0: return String.localized("Today")
        default:
            let f        = DateFormatter()
            f.dateFormat = "yyyy-MM-dd"
            guard let date = f.date(from: dateString) else { return dateString }
            let out        = DateFormatter()
            out.dateFormat = "EEE" // "Wed", "Thu"... 
            out.locale = .current
            return out.string(from: date)
        }
    }
}
