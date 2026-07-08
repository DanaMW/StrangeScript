==================================================
; TinyWeather for MasterBot and StrangeScript
; Code by d3t0x and recess. v0.1.17 2-3-2026
; ==================================================
alias wz.weather {

  ; setup
  set %wz.room. [ $+ [ $network ] ] $1
  set %wz.nick. [ $+ [ $network ] ] $2
  set %wz.city. [ $+ [ $network ] ] $replace($3-,$chr(32),+)
  set %wz.file. [ $+ [ $network ] ] wz_weather. [ $+ [ $network ] ] $+ .txt
  set %tt. [ $+ [ $network ] ] 1
  msg %wz.room. [ $+ [ $network ] ] $report(TinyWeather,$null,is grabbing your weather report for you)
  if ($exists(%wz.file. [ $+ [ $network ] ])) { .remove %wz.file. [ $+ [ $network ] ] }

  ; grabbing the weather
  ; -s = silent, -L = follow redirects, 2>&1 = merge stderr
  ;run cmd /c curl -s -L "https://wttr.in/ $+ %wz.city. [ $+ [ $network ] ] $+ ?format=3" > %wz.file. [ $+ [ $network ] ] 2>&1
  run curl -s -L -o %wz.file. [ $+ [ $network ] ] "http://wttr.in/ $+ %wz.city. [ $+ [ $network ] ] $+ ?format=3"

  ; poll until file has data or time expires
  .timerwzpoll. $+ $network 1 1 wz.check
}

alias wz.check {

  ; increment the count
  inc %tt. [ $+ [ $network ] ]

  ; if we don't find the file in 60 seconds it's time to give up
  if (%tt. [ $+ [ $network ] ] == 60) {
    msg %wz.room. [ $+ [ $network ] ] $report(TinyWeather,$null,Ran An Error,I was unable to retrieve your weather data.)
    msg %wz.room. [ $+ [ $network ] ] $report(TinyWeather,$null,Suggests,You should try again or just fucing quit.)
    .timerwzpoll. $+ $network off
    ;.remove %wz.file. [ $+ [ $network ] ]
    return
  }
  ; look for the created file if it's there read it to the user
  if ($exists(%wz.file. [ $+ [ $network ] ])) {
    var %line = $read(%wz.file. [ $+ [ $network ] ])
    msg %wz.room. [ $+ [ $network ] ] $report(TinyWeather,$null,$replace(%line,+,$chr(32)))
    if ($read($mircdirtext\wz_save.txt,w,* $+ %wz.nick. [ $+ [ $network ] ] $+ *) == $null) {
      write $mircdirtext\wz_save.txt %wz.nick. [ $+ [ $network ] ] $+ .OFF. $+ %wz.city
    }
    .timergoask $+ $network 1 5 wz.question 
  }
  ; if we don't find it, cycle back and try again.
  else { .timerwzpoll. $+ $network 1 1 wz.check }
}

; where the user file is
;$mircdirtext\wz_save.txt

alias wz.save {
  if ($2 == AUTO) {}
  if ($2 == CITY) {}
}

alias wz.question {
  return
  msg %wz.room. [ $+ [ $network ] ] Would you like to save $replace(%wz.city. [ $+ [ $network ] ],+,$chr(32)) as your default city, %wz.nick. [ $+ [ $network ] ] $+ ?

}
