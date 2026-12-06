# wx-TTY

wx-TTY is a basic weather client made using the OpenMeteo API. It allows you to view weather data in 100+ countries and give accurate weather reports.

# Why I made it?
I made this project to build upon the basic skills of powershell before moving on to more techical projects in the future. It uses a similar style of coding as hn-TTY but it uses some new commands to widen my knowlegde.

# Features
- Current Weather Data for over 100+ cities worldwide
- Weekly forecasts with accurate data
- Saving and deleting cities that is stored locally between sessions
- 6hr forecasts
- Basic advice given based on the weather
- City comparisons 
- Both metric and imperial units supported

# Requirements
- Powershell 7 or later (not tested on an older version yet)
- An internet connection
- Windows has been tested (not tested with other OS;s)
- This execution policy "Set-ExecutionPolicy RemoteSigned -Scope CurrentUser"

# Install & Run
Run this command:
``` Powershell
Invoke-WebRequest -Uri "https://raw.githubusercontent.com/Jarned-rs/wx-TTY/refs/heads/main/wx.ps1" -OutFile wx.ps1
```
or

``` Powerhshell
curl.exe -L -o wx.ps1 https://raw.githubusercontent.com/Jarned-rs/wx-TTY/refs/heads/main/wx.ps1
```

Then use this to run it:
.\wx.ps1

# How to use
- When the program is started, go to the change city section (3) and select your city.
- When comparing 2 cities, it will ask you to select a city. The city you select wil be then compared with the selected city from earlier

# Photos