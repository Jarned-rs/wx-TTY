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

#compass function to show wind direction
function Get-Compass {
    param (
        $degrees
    )
    $points = @("N", "NE", "E", "SE", "S", "SW", "W", "NW")
    $index = [int][System.Math]::Floor(($degrees + 22.5) / 45) % 8
    return $points[$index]
}

#unit functions
function ConvertTo-Celsius {
    param (
        $temp,
        $units
    )
    if ($units -eq "imperial") {
        return ($temp - 32) * 5 / 9
    }
    else {
        return $temp
    }
}

function ConvertTo-Kmh {
    param (
        $speed,
        $units
    )
    if ($units -eq "imperial") {
        return $speed * 1.609
    }
    else {
        return $speed
    }
}

function Get-TempColor {
    param (
        $tempC
    )
    if ($tempC -le 0) {
        return "Cyan"
    }
    elseif ($tempC -le 12) {
        return "Green"
    }
    elseif ($tempC -le 24) {
        return "Yellow"
    }
    else {
        return "Red"
    }
}

#get weather function
function Get-Weather {
    param(
        $longitude,
        $latitude,
        $codes,
        $units
    )

    if ($units -eq "imperial") {
        $tUnit = "fahrenheit"
        $wUnit = "mph"
        $tLabel = "F"
        $wLabel = "mph"
    }
    else {
        $tUnit = "celsius"
        $wUnit = "kmh"
        $tLabel = "C"
        $wLabel = "km/h"
    }
    
    #url and API setup
    $url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&current=temperature_2m,wind_speed_10m,weather_code,apparent_temperature,relative_humidity_2m,wind_direction_10m&temperature_unit=$tUnit&wind_speed_unit=$wUnit"
    $data = Invoke-RestMethod -Uri $url -ErrorAction Stop
    #getting weather from codes list
    $current = $data.current
    $condition = [int]$current.weather_code
    $tempC = ConvertTo-Celsius -temp $current.temperature_2m -units $units
    $feelsC = ConvertTo-Celsius -temp $current.apparent_temperature -units $units
    $windKmh = ConvertTo-Kmh -speed $current.wind_speed_10m -units $units
    $color = Get-TempColor -tempC $tempC
    $advice = Get-Advice -feelslike $feelsC -wind $windKmh -code $condition

    #printing the weather
    Write-Host ("Temperature: {0} {1}" -f $current.temperature_2m, $tLabel) -ForegroundColor $color
    Write-Host ("Wind Speed: {0} {1}" -f $current.wind_speed_10m, $wLabel) -ForegroundColor DarkCyan
    Write-Host ("Feels like: {0} {1}" -f $current.apparent_temperature, $tLabel)
    Write-Host ("Humidity: {0}%" -f $current.relative_humidity_2m) -ForegroundColor Cyan
    Write-Host ("Wind from {0}" -f (Get-Compass -degrees $current.wind_direction_10m)) -ForegroundColor DarkCyan
    Write-Host ("Conditions: {0}" -f $codes[$condition]) -ForegroundColor White
    Write-Host ("Advice for the day: {0}" -f $advice) -ForegroundColor Yellow
}

#find city function
function Find-City {
    param (
        $name
    )
    $url = "https://geocoding-api.open-meteo.com/v1/search?name=$($name)&count=5"
    $geo = Invoke-RestMethod -Uri $url -ErrorAction Stop
    return $geo.results
}
#function to add a press enter prompt before returing to the menu
function Wait-ForEnter {
    $null = Read-Host "Press enter to return to the main menu"
}

#daily forecast
function Get-Forecast {
    param (
        $latitude,
        $longitude,
        $codes,
        $units
    )
    
    if ($units -eq "imperial") {
        $tUnit = "fahrenheit"
        $wUnit = "mph"
        $tLabel = "F"
    }
    else {
        $tUnit = "celsius"
        $wUnit = "kmh"
        $tLabel = "C"
    }

    $url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&daily=weather_code,temperature_2m_min,temperature_2m_max,precipitation_probability_max,sunrise,sunset&timezone=auto&forecast_days=7&temperature_unit=$tUnit&wind_speed_unit=$wUnit"
    $data = Invoke-RestMethod -Uri $url -ErrorAction Stop
    $daily = $data.daily

    for ($i = 0; $i -lt $daily.time.count; $i++) {
        $condition = [int]$daily.weather_code[$i]
        $rise = [datetime]$daily.sunrise[$i]
        $set = [datetime]$daily.sunset[$i]
        $highC = ConvertTo-Celsius -temp $daily.temperature_2m_max[$i] -units $units
        $color = Get-TempColor -tempC $highC
        $risetext = $rise.ToString("HH:mm")
        $settext = $set.ToString("HH:mm")
        $daylight = ($set - $rise).ToString("hh\:mm")
        Write-Host ("{0}: high {1} {5}, low {2} {5}, rain chance {3}%, {4}" -f $daily.time[$i], $daily.temperature_2m_max[$i], $daily.temperature_2m_min[$i], $daily.precipitation_probability_max[$i], $codes[$condition], $tLabel) -ForegroundColor $color
        Write-Host ("Sunrise: {0}, Sunset: {1}, Daylight: {2}" -f $risetext, $settext, $daylight) -ForegroundColor DarkYellow
    }
}

function Get-Hourly {
    param (
        $latitude,
        $longitude,
        $units
    )
    if ($units -eq "imperial") {
        $tUnit = "fahrenheit"
        $tLabel = "F"
    }
    else {
        $tUnit = "celsius"
        $tLabel = "C"
    }
    
    $url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&hourly=temperature_2m,precipitation_probability&timezone=auto&forecast_hours=6&temperature_unit=$tUnit"
    $data = Invoke-RestMethod -Uri $url -ErrorAction Stop
    $hourly = $data.hourly

    for ($i = 0; $i -lt $hourly.time.count; $i++) {
        $t = [datetime]$hourly.time[$i]
        $timeText = $t.ToString("HH:mm")
        Write-Host ("{0}, {1} {3}, {2}% chance of rain" -f $timeText, $hourly.temperature_2m[$i], $hourly.precipitation_probability[$i], $tLabel) -ForegroundColor DarkCyan
    }
}

#advice function
function Get-Advice {
    param (
        $feelslike,
        $wind,
        $code
    )
    $tips = @()
    if ($feelslike -le 0) {
        $tips += "Wrap up warm!"
    }
    elseif ($feelslike -ge 25) {
        $tips += "Stay hydrated!"
    }
    if (($code -ge 51 -and $code -le 67) -or ($code -ge 80 -and $code -le 82) -or $code -ge 95) {
        $tips += "Take an umbrella!"
    }
    if (($code -ge 71 -and $code -le 77) -or ($code -ge 85 -and $code -le 86)) {
        $tips += "Snow expected, watch your footing"
    }
    if ($wind -ge 40) {
        $tips += "Windy today!"
    }
    if ($tips.Count -eq 0) {
        return "No special advice to give for today"
    }
    return ($tips -join " ")
}

#function to select a city
function Select-City {
    $cityname = Read-Host "Enter a city"

    #error handling
    try {
        $places = Find-City -name $cityname
    }
    catch {
        Write-Host "Could not search: $($_.Exception.Message)"
        return $null
    }

    if ($null -eq $places) {
        Write-Host "No city found!" -ForegroundColor Red
        return $null
    }

    #assigning counter
    $counter = 1

    foreach ($place in $places) {
        Write-Host ("{0}) {1}, {2}" -f $counter, $place.name, $place.country_code)
        $counter++
    }

    try {
        $pick = [int](Read-Host "Pick a number")
    }
    catch {
        Write-Host "Please type a number!" -ForegroundColor Red
        return $null
    }

    if ($pick -lt 1 -or $pick -gt $places.count) {
        Write-Host "Enter a number within the valid range" -ForegroundColor Red
        return $null
    }

    return $places[$pick - 1]

}

#saving cities
$savedFile = Join-Path $PSScriptRoot "saved-cities.json"

function Get-SavedCities {
    if (Test-Path $savedFile) {
        $json = Get-Content $savedFile -raw
    }
    if ([string]::IsNullOrWhiteSpace($json)) {
        return @()
    }
    else {
        return ConvertFrom-Json $json
    }
}

function Save-City {
    param (
        $city
    )
    $list = @(Get-SavedCities)
    foreach ($item in $list) {
        if ($item.name -eq $city.name -and $item.country_code -eq $city.country_code) {
            Write-Host "Already Saved" -ForegroundColor Yellow
            return
        }
    }
    $list += [PSCustomObject]@{"Name" = $city.name; "Country_Code" = $city.country_code; "Latitude" = $city.latitude; "Longitude" = $city.longitude }
    Set-Content -Path $savedFile -value (ConvertTo-Json -InputObject $list)
}

#deleting cities that are saved
function Remove-SavedCity {
    param (
        $index
    )
    $list = @(Get-SavedCities)
    $keep = @()
    for ($i = 0; $i -lt $list.Count; $i++) {
        if ($i -ne $index) {
            $keep += $list[$i]
        }
    }
    Set-Content -Path $savedFile -Value (ConvertTo-Json -InputObject $keep)
}

#Comparing cities function
function Get-Snapshot {
    param (
        $latitude,
        $longitude,
        $units
    )
    if ($units -eq "imperial") {
        $tUnit = "fahrenheit"
        $wUnit = "mph"
    }
    else {
        $tUnit = "celsius"
        $wUnit = "kmh"
    }
    $url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&current=temperature_2m,wind_speed_10m,weather_code,relative_humidity_2m&temperature_unit=$tUnit&wind_speed_unit=$wUnit"
    $data = Invoke-RestMethod -Uri $url -ErrorAction Stop
    $current = $data.current
    return [PSCustomObject]@{Temp = $current.temperature_2m; Wind = $current.wind_speed_10m; Humidity = $current.relative_humidity_2m; Code = $current.weather_code }
}

function Show-Comparison {
    param (
        $cityA,
        $cityB,
        $codes,
        $units
    )
    $a = Get-Snapshot -latitude $cityA.latitude -longitude $cityA.longitude -units $units
    $b = Get-Snapshot -latitude $cityB.latitude -longitude $cityB.longitude -units $units
    if ($units -eq "imperial") {
        $tLabel = "F"
        $wLabel = "mph"
    }
    else {
        $tLabel = "C"
        $wLabel = "km/h"
    }

    $codeA = [int]$a.Code
    $codeB = [int]$b.Code

    Write-Host "Comparison" -ForegroundColor Green
    Write-Host ("{0,14} {1,16} {2,16}" -f "", $cityA.name, $cityB.name ) -ForegroundColor Yellow
    $rows = @(
        [PSCustomObject]@{Name = "Temperature"; CityA = "$($a.Temp) $($tLabel)"; CityB = "$($b.Temp) $($tLabel)" }
        [PSCustomObject]@{Name = "Wind"; CityA = "$($a.Wind) $($wLabel)"; CityB = "$($b.Wind) $($wLabel)" }
        [PSCustomObject]@{Name = "Humidity"; CityA = "$($a.Humidity) %"; CityB = "$($b.Humidity) %" }
        [PSCustomObject]@{Name = "Condition"; CityA = "$($codes[$codeA])"; CityB = "$($codes[$codeB])" }
    )
    foreach ($r in $rows) {
        Write-Host ("{0,14} {1,16} {2,16}" -f $r.Name, $r.CityA, $r.CityB)
    }
    if ($a.temp -gt $b.temp) {
        Write-Host "$($cityA.name) is warmer" -ForegroundColor Green
    }
    elseif ($a.temp -lt $b.temp) {
        Write-Host "$($cityB.name) is warmer" -ForegroundColor Green
    }
    else {
        Write-Host "Same temperature"
    }
}

#week summary
function Get-WeekSummary {
    param (
        $latitude,
        $longitude,
        $units
    )
    if ($units -eq "imperial") {
        $tUnit = "fahrenheit"
        $tLabel = "F"
    }
    else {
        $tUnit = "celsius"
        $tLabel = "C"
    }
    $url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto&forecast_days=7&temperature_unit=$tUnit"
    $data = Invoke-RestMethod -Uri $url -ErrorAction Stop
    $daily = $data.daily

    $warmest = 0
    $coldest = 0
    $wettest = 0
    $dryDays = 0

    for ($i = 0; $i -lt $daily.time.Count; $i++) {
        if ($daily.temperature_2m_max[$i] -gt $daily.temperature_2m_max[$warmest]) {
            $warmest = $i
        }
        if ($daily.temperature_2m_min[$i] -lt $daily.temperature_2m_min[$coldest]) {
            $coldest = $i
        }
        if ($daily.precipitation_probability_max[$i] -gt $daily.precipitation_probability_max[$wettest]) {
            $wettest = $i
        }
        if ($daily.precipitation_probability_max[$i] -lt 30) {
            $dryDays++
        }
    }

    $avgHigh = [math]::Round(($daily.temperature_2m_max | Measure-Object -Average).Average, 1)

    $warmDate = ([datetime]$daily.time[$warmest]).ToString("ddd dd MMM")
    $coldDate = ([datetime]$daily.time[$coldest]).ToString("ddd dd MMM")
    $wetDate = ([datetime]$daily.time[$wettest]).ToString("ddd dd MMM")

    $rows = @(
        [PSCustomObject]@{Label = "Warmest Day"; Value = "$warmDate ($($daily.temperature_2m_max[$warmest]) $tLabel)" }
        [PSCustomObject]@{Label = "Coldest Day"; Value = "$coldDate ($($daily.temperature_2m_min[$coldest]) $tLabel)" }
        [PSCustomObject]@{Label = "Wettest Day"; Value = "$wetDate ($($daily.precipitation_probability_max[$wettest])%)" }
        [PSCustomObject]@{Label = "Average High"; Value = "$avgHigh $tLabel" }
        [PSCustomObject]@{Label = "Dry Days"; Value = "$dryDays of $($daily.time.Count)" }
    )

    Write-Host "Week Summary" -ForegroundColor Green

    foreach ($r in $rows) {
        Write-Host ("{0,-14}" -f $r.Label) -NoNewline -ForegroundColor Cyan
        Write-Host $r.Value
    }
}

#setting units for later
$units = "metric"

#menu
$chosen = $null
$running = $true

while ($running -eq $true) {
    Write-Host "Welcome to the best terminal news client: wx-tty!" -ForegroundColor DarkBlue
    Write-Host "0) Quit" -ForegroundColor Red
    Write-Host "1) Current Weather" -ForegroundColor Cyan
    Write-Host "2) Forecast" -ForegroundColor Cyan
    Write-Host "3) Change City" -ForegroundColor Yellow
    Write-Host "4) Next 6 Hours" -ForegroundColor Cyan
    Write-Host "5) Change Units" -ForegroundColor Magenta
    Write-Host "6) Saved Cities" -ForegroundColor Yellow
    Write-Host "7) Save Current City" -ForegroundColor Yellow
    Write-Host "8) Compare Two Cities" -ForegroundColor Green
    Write-Host "9) Week Summary" -ForegroundColor Green

    $choice = Read-Host "Choose an option"

    switch ($choice) {
        "0" {
            $running = $false
        }
        "1" {
            if ( $null -eq $chosen ) {
                Write-Host "Choose a city first (option 3)" -ForegroundColor Yellow
            }
            else {
                try {
                    Get-Weather -longitude $chosen.longitude -latitude $chosen.latitude -codes $codes -units $units
                }
                catch {
                    Write-Host "Couldn't get weather: $($_.Exception.Message)" -ForegroundColor Red
                }
                Wait-ForEnter
            }
        }
        "2" {
            if ( $null -eq $chosen ) {
                Write-Host "Choose a city first (option 3)" -ForegroundColor Yellow
            }
            else {
                try {
                    Get-Forecast -longitude $chosen.longitude -latitude $chosen.latitude -codes $codes -units $units
                }
                catch {
                    Write-Host "Couldn't get weather: $($_.Exception.Message)" -ForegroundColor Red
                }
                Wait-ForEnter
            }
        }
        "3" {
            $result = Select-City
            if ($null -ne $result) {
                $chosen = $result
            }
        }
        "4" {
            if ( $null -eq $chosen ) {
                Write-Host "Choose a city first (option 3)" -ForegroundColor Yellow
            }
            else {
                try {
                    Get-Hourly -longitude $chosen.longitude -latitude $chosen.latitude -units $units
                }
                catch {
                    Write-Host "Couldn't get weather: $($_.Exception.Message)" -ForegroundColor Red
                }
                Wait-ForEnter
            }
        }
        "5" {
            if ($units -eq "metric") {
                $units = "imperial"
            }
            else {
                $units = "metric"
            }
            Write-Host "Units set to $($units)" -ForegroundColor Green
        }
        "6" {
            $list = @(Get-SavedCities)
            if ($list.count -eq 0) {
                Write-Host "No cities saved yet!" -ForegroundColor Red
            }
            else {
                $counter = 1
                foreach ($city in $list) {
                    Write-Host ("{0}) {1}, {2}" -f $counter, $city.Name, $city.Country_Code)
                    $counter++
                }
                $answer = Read-Host "Pick a number, D to delete or 0 to cancel"
                $pick = 0
                if ($answer -eq "d") {
                    $del = 0
                    try {
                        $del = [int](Read-Host "Which city number would you like to delete?")
                    }
                    catch {
                        Write-Host "Enter a number!" -ForegroundColor Red
                    }
                    if ($del -ge 1 -and $del -le $list.Count) {
                        $confirm = Read-Host "Delete $($list[$del-1].Name) (y/n)"
                        if ($confirm -eq "y") {
                            Remove-SavedCity -index ($del - 1)
                            Write-Host "Deleted" -ForegroundColor Yellow
                        }
                    }
                }
                else {
                    try {
                        $pick = [int]$answer
                    }
                    catch {
                        Write-Host "Enter a number!" -ForegroundColor Red
                    }
                }
                if ($pick -ge 1 -and $pick -le $list.count) {
                    $chosen = $list[$pick - 1]
                    Write-Host "Selected" -ForegroundColor DarkGreen
                }
                else {
                    continue
                }
            }
        }
        "7" {
            if ($null -eq $chosen) {
                Write-Host "Choose a city first!" -ForegroundColor Yellow
            }
            else {
                try {
                    Save-City -city $chosen
                    Write-Host "Saved" -ForegroundColor Green
                }
                catch {
                    Write-Host $($_.Exception.Message)
                }
            }
        }
        "8" {
            if ($null -eq $chosen) {
                Write-Host "Choose a city first!" -ForegroundColor Yellow
            }
            else {
                $second = Select-City
                if ($null -ne $second) {
                    try {
                        Show-Comparison -cityA $chosen -cityB $second -codes $codes -units $units
                    }
                    catch {
                        Write-Host "Couldn't get Weather: $($_.Exception.Message)" -ForegroundColor Red
                    }
                    Wait-ForEnter
                }
            }
        }
        "9" {
            if ($null -eq $chosen) {
                Write-Host "Choose a city first" -ForegroundColor Yellow
            }
            else {
                try {
                    Get-WeekSummary -latitude $chosen.latitude -longitude $chosen.longitude -units $units
                }
                catch {
                    Write-Host "Couldn't get weather $($_.Exception.Message)" -ForegroundColor Red
                }
                Wait-ForEnter
            }
        }

        default {
            Write-Host "Choose a valid option" -ForegroundColor Red
        }
    }
}