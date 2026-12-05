#building codes from WMO
$codes = @{
    0  = "Clear sky";
    1  = "Mainly clear";
    2  = "Partly cloudy";
    3  = "Overcast";
    45 = "Fog";
    48 = "Depositing rime fog";
    51 = "Light drizzle";
    53 = "Moderate drizzle";
    55 = "Dense drizzle";
    56 = "Freezing drizzle: light";
    57 = "Freezing drizzle: dense";
    61 = "Slight rain";
    63 = "Moderate rain";
    65 = "Heavy rain";
    66 = "Freezing rain: light";
    67 = "Freezing rain: heavy";
    71 = "Light snow fall";
    73 = "Moderate snow fall";
    75 = "Heavy snow fall";
    77 = "Snow grains";
    80 = "Slight rain showers";
    81 = "Moderate rain showers";
    82 = "Violent rain showers";
    85 = "Slight snow showers";
    86 = "Heavy snow showers";
    95 = "Thunderstorm";
    96 = "Thunderstorm with slight hail";
    97 = "Heavy thunderstorm"
    99 = "Thunderstorm with heavy hail";
}

#get weather function
function Get-Weather {
    param(
        $longitude,
        $latitude,
        $codes
    )
    #url and API setup
    $url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&current=temperature_2m,wind_speed_10m,weather_code"
    $data = Invoke-RestMethod -Uri $url
    #getting weather from codes list
    $current = $data.current
    $condition = $current.weather_code

    #printing the weather
    Write-Host ("Temperature: {0} C" -f $current.temperature_2m)
    Write-Host ("Wind Speed: {0} km/h" -f $current.wind_speed_10m)
    Write-Host ("Conditions: {0}" -f $codes[$condition])
}

#london
Get-Weather -latitude "51.5085" -longitude "-0.1257" -codes $codes

#paris
Get-Weather -latitude "48.85" -longitude "2.35" -codes $codes