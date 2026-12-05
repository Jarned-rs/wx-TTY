#setting latitude and longitdude for one city
$latitude = "51.5085"
$longitude = "-0.1257"

$url = "https://api.open-meteo.com/v1/forecast?latitude=$($latitude)&longitude=$($longitude)&current=temperature_2m"
$data = Invoke-RestMethod -Uri $url
$data.current.temperature_2m
$data.current.time