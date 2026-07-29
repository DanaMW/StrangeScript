on *:ACTION:*:#:{
  if (%easy.room != $null) && (# == %easy.room) && ($left($strip($1-),1) != >) && ($left($strip($1-),1) != .) {
    if ($sock(Spy [ $+ [ %easy.server ] ] ) != $null) { .timer 1 0 sockwrite -n Spy $+ %easy.server privmsg $gettok(%server.spy.on. [ $+ [ %easy.server ] ] ,3,44) : $+ $chr(1) $+ ACTION ( $+ $nick $+ ) $1- $+ $chr(1) }
  }
}
alias point {
  if (%display. [ $+ [ $network ] ] == OFF) { halt }
  if (%display. [ $+ [ $network ] ] == CHAN) {
    if ($chan == $null) { return notice $nick }
    if ($chan != $null) { return msg $chan }
  }
  if (%display. [ $+ [ $network ] ] == NOTICE) { return notice %boss. [ $+ [ $network ] ] }
  notice %boss. [ $+ [ $network ] ] We have a display problem at point.
  notice %boss. [ $+ [ $network ] ] Set .display to OFF, CHAN, or NOTICE, on the bot to fix it.
  halt
}
on *:TEXT:*:#: {
  $report($nick,$1-).chan
  ;echo -at # $1-
  if ($nick == $chan(#)) { halt }
  if ($nick == $me) { halt }
  if (%boss.repeat == ON) { msg # On # %boss. [ $+ [ $network ] ] said: $1- }
  if ($left($1,2) == ) {
    $report(UnHexed,$null,$unhex.ini($1-)).active
    return
  }
  if ($nick == %boss. [ $+ [ $network ] ]) { report $1- }
  if (%easy.room != $null) && (# == %easy.room) && ($left($strip($1-),1) != >) && ($left($strip($1-),1) != .) {
    if ($sock(Spy [ $+ [ %easy.server ] ] ) != $null) {
      if ($nick == %boss. [ $+ [ $network ] ]) { .timer 1 0 sockwrite -n Spy $+ %easy.server privmsg $gettok(%server.spy.on. [ $+ [ %easy.server ] ] ,3,44) : $+ $1- }
      else { .timer 1 0 sockwrite -n Spy $+ %easy.server privmsg $gettok(%server.spy.on. [ $+ [ %easy.server ] ] ,3,44) : $+ ( $+ $nick $+ ) $1- }
    }
  }
  if (%spy == ON) && ($chan == %spy1) { .msg %spy2 $report(Spy,%spy1,$null,$nick, $+ $1-) }
  if ($level($address($nick,4)) = 5) || ($level($address($nick,1)) = 5) || ($level($address($nick,4)) = 4) || ($level($address($nick,1)) = 4) {
    if (%LM.editor == ON) { if (%LM.chan != #) { halt } | MenuPicks $1- | halt }
    if ($strip($1) == /) || ($strip($1) == .) || ($strip($1) == ..) || ($strip($1) == .cmd) { halt }
    ;
    ;  ##############   If It Is Me! Right here it is after all that time ... ##############
    ;
    ;  Right below is where you call the bot and it answers.
    ;
    if ($strip($1-) = $me) {
      if ($nick != %boss. [ $+ [ $network ] ]) { halt }
      ;$point Yes?
      .enable #DoCommand
    }
  }
  ;#.help Format: .help [[.]<command>] (Makes the bot show the complete command list or the specified command.)
  if ($strip($1) == .help) {
    .flood off
    write -c bothelp.txt
    if ($2 == $null) {
      msg # $report(Help,$null,Please wait while I extract the help.,This may take a second.)
      var %tmp = 1
      var %lineItem 0
      while (%tmp <= $lines(script1.mrc)) {
        var %tmp1 = $read(script1.mrc,n,%tmp)
        if (*;#.* iswm %tmp1) && (*iswm* !iswm %tmp1) && (*=* !iswm %tmp1) {
          var %tmp1 = $remove(%tmp1,;#)
          var %tmp1 = $gettok(%tmp1,3,32)
          if (* $+ $chr(95) $+ * iswm %tmp1) { var %tmp1 $chr(91) $replace(%tmp1,$chr(95),$chr(32)) $chr(93) }
          var %tmp2 = %tmp2 $+ $chr(44) $+ $lower(%tmp1)
        }
        inc %tmp
        if ($numtok(%tmp2,44) == 15) {
          msg # $report(Help,$null,$null,$null,$null,$replace(%tmp2,$chr(44),$chr(32)))
          var %tmp2
        }
        if (%tmp > $lines(script1.mrc)) { break }
      }
      if (%tmp2 != $null) { msg # $report(Help,$null,$null,$null,$null,$replace(%tmp2,$chr(44),$chr(32))) }
      msg # $report(Help,$null,For help on a specific command try:,.help <command>)
      halt
    }
    else {
      msg # $report(Help,$null,Please wait while I extract the help.,This may take a second.)
      var %tmp = 1
      var %cleanup = $remove($2,.)
      while (%tmp <= $lines(script1.mrc)) {
        var %tmp1 = $read(script1.mrc,n,%tmp)
        var %tmp2 = $chr(42) $+ ;#. $+ %cleanup $+ $chr(42)
        if (%tmp2 iswm %tmp1) {
          msg # $report(Help,$null,$null,$null,$gettok(%tmp1,2-,32))
          unset %tmp1
          break
        }
        inc %tmp
        if (%tmp > $lines(script1.mrc)) { break }
      }
      if (%tmp1 != $null) { $point $report(Help,$null,No help found for:,%cleanup) | halt }
    msg # $report(Help,$null,For a complete list of commands try,.help) | halt }
  }
  ;&& (%tmp != 35) && (%tmp != 49) 
  ;
  if ($strip($1) == $chr(63) $+ $chr(63)) { SSpy.Help | halt }
  ;#.alias Format: .alias <alias> (Shows infomation on a given alias)
  if ($strip($1) == .alias) {
    if ($isalias($2) != $true) { $point $report(Alias,Note,The alias,$2,was not found) | halt  }
    else {
      .flood on
      $point $report(Alias,$2,is in,$isalias($2).fname)
      ;$point $report($null,$null,$isalias($2,0).alias),lines)
      var %tmp.alsh 1
      while (%tmp.alsh <= $isalias($2,0).alias) {
        $point $report(Alias,$null,$isalias($2,%tmp.alsh).alias)
        inc %tmp.alsh
        if (%tmp.alsh > $isalias($2,0).alias) { break }
      }
    }
    halt
  }
  ;#.aj Format: .aj (Joins all set .autojoin rooms.)
  if ($strip($1) == .AJ) { .raw join : $+ %autojoin.rooms. [ $+ [ $network ] ] | $point $report(AutoJoin All,$null,Joined,%autojoin.rooms. [ $+ [ $network ] ]) | halt }
  ;#.sop Format: .sop <#room> <-A/ADD|-D/DEL|-L/LIST|-W/WIPE> [<nick>] (Configures the join auto owner settings.)
  ;#.aop Format: .aop <#room> <-A/ADD|-D/DEL|-L/LIST|-W/WIPE> [<nick>] (Configures the join auto ops settings.)
  ;#.hop Format: .hop <#room> <-A/ADD|-D/DEL|-L/LIST|-W/WIPE> [<nick>] (Configures the join auto half ops settings.)
  if ($strip($1) == .sop) || ($strip($1) == .aop) || ($strip($1) == .hop) {
    if ($2 == $null) { $point $report(UP,$null,Format: $upper($1) <#room> <-A/ADD|-D/DEL|-L/LIST|-W/WIPE> [<nick>]) | halt }
    UP.Service # $remove($strip($1-),.)
    halt
  }
  ;#.autoop Format: .autoop <ON|OFF> (For the Network you are on)
  if ($strip($1) == .autoop) {
    if ($2 == $null) { if (%AutoOp. [ $+ [ $network ] ] == $null) { set %AutoOp. [ $+ [ $network ] ] OFF } | $point $report(AutoOp,$null,$network,%AutoOp. [ $+ [  $network ] ]) }
    if ($2 == ON) { set %AutoOp. [ $+ [ $network ] ] ON | $point $report(AutoOp,$null,$network,%AutoOp. [ $+ [ $network ] ]) }
    if ($2 == OFF) { set %AutoOp. [ $+ [ $network ] ] OFF | $point $report(AutoOp,$null,$network,%AutoOp. [ $+ [ $network ] ]) }
  }
  ;#.autojoin Format: .autojoin <ON|OFF|-A/ADD|-D/DEL/DELETE|-S/SHOW|-L/LIST|-C/CREATE> [#room] (Configures the autojoin for the bot. Or creates aj from currently joined rooms.)
  if ($strip($1) == .autojoin) {
    if ($2 == $null) {
      $point Format: .autojoin <ON|OFF|-A/ADD|-D/DEL/DELETE|-S/SHOW|-L/LIST|-C/CREATE> [#room] (Configures the autojoin for the bot. Or creates aj from currently joined rooms.)
      $point $report(AutoJoin,for,$network,is currently,%do.autojoin. [ $+ [ $network ] ])
      halt
    }
    if ($2 == -S) || ($2 == SHOW) { $point $report(Current on connect AutoJoins are as follows:) | $point $report(Current,$null,$null,%autojoin.rooms. [ $+ [ $network ] ]) | halt }
    if ($2 == -L) || ($2 == LIST) {
      ;.flood on
      set %tmp.ajl2 $numtok(%autojoin.rooms. [ $+ [ $network ] ],44)
      set %tmp.ajl1 1
      $point $report($chain(5) AutoJoin $chain(5))
      while (%tmp.ajl1 <= %tmp.ajl2) {
        $point $report(%tmp.ajl1,$null,$gettok(%autojoin.rooms. [ $+ [ $network ] ],%tmp.ajl1,44))
        inc %tmp.ajl1
        if (%tmp.ajl1 > %tmp.ajl2) { break }
      }
      unset %tmp.ajl1 %tmp.ajl2
      ;.flood off
      halt
    }
    if ($2 == -A) || ($2 == ADD) {
      if ($chr(35) !isin $3) { var %t.aaj = $chr(35) $+ $3 }
      else { var %t.aaj = $3 }
      set %autojoin.rooms. [ $+ [ $network ] ] $addtok(%autojoin.rooms. [ $+ [ $network ] ],%t.aaj,44)
      $point $report(Current,$null,$null,%autojoin.rooms. [ $+ [ $network ] ])
      halt
    }
    if ($2 == -D) || ($2 == DEL) || ($2 == DELETE) {
      if ($chr(35) !isin $3) { var %t.daj = $chr(35) $+ $3 }
      else { var %t.daj = $3 }
      set %autojoin.rooms. [ $+ [ $network ] ] $remtok(%autojoin.rooms. [ $+ [ $network ] ],%t.daj,44)
      $point $report(Current,$null,$null,%autojoin.rooms. [ $+ [ $network ] ])
      halt
    }
    if ($2 == ON) { set %do.autojoin. [ $+ [ $network ] ] ON | $point $report(On Connect,$null,Rooms AutoJoin,is set,%do.autojoin. [ $+ [ $network ] ]) | halt }
    if ($2 == OFF) { set %do.autojoin. [ $+ [ $network ] ] OFF | $point $report(On Connect,$null,Rooms AutoJoin,is set,%do.autojoin. [ $+ [ $network ] ]) | halt }
    if ($2 == -C) || ($2 == CREATE) { insta.aj | halt }
    halt
  }
  ;#.autostart Format: .autostart <ON|OFF|-A/ADD|-D/DEL/DELETE|-S/SHOW|-L/LIST> (Configures the autostart servers for the bot to join on start.)
  if ($strip($1) == .autostart) {
    if ($2 == $null) { $point Format: .autostart <ON|OFF|-A/ADD|-D/DEL/DELETE|-S/SHOW|-L/LIST> (Configures the autostart servers for the bot to join on start.) | halt }
    if ($2 == ON) { set %autostart.A ON | $point $report(AutoStart,$null,Current,%autostart.A) | halt }
    if ($2 == OFF) { set %autostart.A OFF | $point $report(AutoStart,$null,Current,%autostart.A) | halt }
    if ($2 == -S) || ($2 == SHOW) || ($2 == -L) || ($2 == LIST) {
      ;$point $report(AutoStart,$null,$null,$remtok(%autostart.S,0,44))
      ;$point $report($chain)
      $point $report($chain(7) $+ ][ AutoStart ][ $+ $chain(7))
      if ($gettok(%autostart.S,1,44)) { $point $report(Found,$null,1,$gettok(%autostart.S,1,44)) }
      if ($gettok(%autostart.S,2,44)) { $point $report(Found,$null,2,$gettok(%autostart.S,2,44)) }
      if ($gettok(%autostart.S,3,44)) { $point $report(Found,$null,3,$gettok(%autostart.S,3,44)) }
      if ($gettok(%autostart.S,4,44)) { $point $report(Found,$null,4,$gettok(%autostart.S,4,44)) }
      if ($gettok(%autostart.S,5,44)) { $point $report(Found,$null,5,$gettok(%autostart.S,5,44)) }
      if ($gettok(%autostart.S,6,44)) { $point $report(Found,$null,6,$gettok(%autostart.S,6,44)) }
      if ($gettok(%autostart.S,7,44)) { $point $report(Found,$null,7,$gettok(%autostart.S,7,44)) }
      if ($gettok(%autostart.S,8,44)) { $point $report(Found,$null,8,$gettok(%autostart.S,8,44)) }
      if ($gettok(%autostart.S,9,44)) { $point $report(Found,$null,9,$gettok(%autostart.S,9,44)) }
      if ($gettok(%autostart.S,10,44)) { $point $report(Found,$null,10,$gettok(%autostart.S,10,44)) }
      $point $report(.autostart <ON|OFF|-A/ADD|-D/DEL/DELETE|-S/SHOW|-L/LIST>)
      halt
    }
    if ($2 == -A) || ($2 == ADD) {
      if ($3 != $null) { var %t.aaj = $3 }
      else { halt }
      set %autostart.S $addtok(%autostart.S,%t.aaj,44)
      $point $report(AutoStart,Adding,%t.aaj,%autostart.S)
      unset %t.aaj
      halt
    }
    if ($2 == -D) || ($2 == DEL) || ($2 == DELETE) {
      if ($3 != $null) { var %t.daj1 = $3 }
      else { halt }
      set %autostart.S $remtok(%autostart.S,%t.daj1,44)
      $point $report(AutoStart,Deleting,%t.daj1,%autostart.S)
      unset %t.daj1
      halt
    }
    halt
  }
  ;#.away Format: .away <reason> (Sets the bot away.)
  if ($strip($1) == .AWAY) { if ($2 != $null) { .ctcp # AWAY $2- | /away $2- | /ame is away: $2- | halt } | else { .ctcp # AWAY Out | /away out | /ame is away: out | halt } }
  ;#.blast Format: .blast <nick> (Insult the shit out of <nick>.)
  if ($strip($1) == .blast) { if ($2 == $null) { $point $report(Format,$null,$null,.blast <nick>) | halt } | else { /blast $2 # | halt } }
  ;#.bnc Format: .bnc <ip> (Logs into a bnc with the bot.)
  if ($strip($1) == .bnc) { if ($2 == $null) { $point Format: .bnc <ip> Example: .bnc 123.456.789.123 | halt } | server $2 $+ : $+ %BNC.port | halt }
  ;#.bncsetup Format: .bncsetup <PORT|PASS[WORD]|SERVER> <value> (Sets up the user info for the BNC.)
  if ($strip($1) == .bncsetup) {
    if ($2 == $null) { $point Format: .bncsetup <PORT|PASS[WORD]|SERVER> <value> | halt }
    if ($2 == PORT) { set %BNC.port $3 | $point $report(BNC Setup,PORT,$null,$null,%BNC.port) | halt }
    if ($2 == PASSWORD) || ($2 == PASS) { set %BNC.pass $3 | $point $report(BNC Setup,PASSWORD,$null,$null,%BNC.pass) | halt }
    if ($2 == SERVER) { set %BNC.server $3 | $point $report(BNC Setup,SERVER,$null,$null,%BNC.server) | halt }
    halt
  }
  ;#.back Format: .back (Sets the bot back from away.)
  if ($strip($1) == .back) { .ctcp # AWAY | away | ame is back | halt }
  ;#.boot Format: .boot [#channel] <nick> (Kicks the given nick out of the active room or [#channel].)
  if ($strip($1) == .boot) {
    if ($2 == $null) { $point $report(Format,$null,$null,.boot <nick> or .boot <#channel> <nick>) | halt }
    if ($2 == %boss. [ $+ [ $network ] ]) { msg # NoGoMoJo | halt }
    if ($chr(35) isin $2) { .kick $2 $3 BAM | halt }
    else { .kick # $2 BAM | halt }
  }
  ;#.boss Format: .boss <nick> (Displays/Sets the BOSS variable.)
  if ($strip($1) == .boss) {
    $point $report(Boss,$null,is set:,%boss. [ $+ [ $network ] ])
    if ($2 != $null) { $point $report(Boss,$null,Are you the man?)
    .ctcp %boss. [ $+ [ $network ] ] SSBOT $key(settings,botkey. [ $+ [ $network ] ]) }
  }
  ;#.cb Format: .cb (Runs Check.Boss)
  if ($strip($1) == .cb) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    Check.boss %boss. [ $+ [ $network ] ]
    halt
  }
  ;#.cnn Format: .cnn [<-r|-u>] [<NUM>] (Gets CNN News or URL.)
  if ($strip($1) == .cnn) { cnn # $nick $2- | halt }
  ;#.cycle Format: .cycle [<channel>|-A] (Cycles the current or given channel or cycles all joined channels.)
  if ($strip($1) == .cycle) {
    if ($2 == -A) || ($2 == -ALL) { cycleall | halt }
    if ($2 == $null) { .raw part $chan $cr join $chan %owner. [ $+ [ $chan ] ] | halt }
    else {
      if ($chr(35) !isin $2) { var %cyctmp = $chr(35) $+ $2 | .raw part %cyctmp | .raw join %cyctmp %owner. [ $+ [ %cyctmp ] ] | halt }
      else { .raw part $2 | .raw join $2 %owner. [ $+ [ $2 ] ] | halt }
    }
  }
  ;#.cycleall Format: .cycleall (Cycles all joined channels.)
  if ($strip($1) == .cycleall) { cycleall | halt }
  ;#.dcc Format: .dcc (Causes the bot to dcc chat the boss.)
  if ($strip($1) == .dcc) {
    .dcc chat %boss. [ $+ [ $network ] ]
    halt
  }
  ;#.deop Format: .deop [channel] <nick> (Makes the bot deop <nick> in current room or [channel].)
  if ($strip($1) == .deop) {
    if ($2 == $null) { $point $report(Format,$null,$null,.deop <nick> or .deop <nick> <channel>) | halt }
    if ($2 == %boss. [ $+ [ $network ] ]) || ($3 == %boss. [ $+ [ $network ] ]) { halt }
    if ($chr(35) isin $2) { .raw mode $2 -o $3 | halt } | else { .raw mode # -o $2 | halt }
  }
  ;#.deq Format: .deq [channel] <nick> (Makes the bot deq <nick> in current room or [channel].)
  if ($strip($1) == .deq) {
    if ($2 == $null) {
      $point $report(Format,$null,$null,.deq <nick> or .deq <nick> <channel>)
      halt
    }
    if ($3 == $null) {
      .raw mode $chan +o $2
      halt
    }
    else {
      .raw mode $3 -o $2
      halt
    }
  }
  ;#.display Format: .display [OFF|CHAN|CHANNEL|NOT|NOTICE|[HEX]] (Sets the bot reply OFF|channel|notice|[hex(format)]. Left blank it shows it's current state.)
  if ($strip($1) == .display) {
    if ($2 == $null) {
      if (%do.hex. [ $+ [ $network ] ] == ON) { $point $report(Display,$null,is,%display. [ $+ [ $network ] ]) $+ $report(Hex,$null,is,%do.hex. [ $+ [ $network ] ]) }
      else {
        msg # $report(Display,$null,is,%display. [ $+ [ $network ] ])
        msg # Format: .display [OFF|CHAN|CHANNEL|NOT|NOTICE|[HEX]] (Sets the bot reply OFF|channel|notice|[hex(format)]. Left blank it shows it's current state.)
      }
      halt
    }
    if ($2 == OFF) {
      set %display. [ $+ [ $network ] ] OFF
      msg # $report(Display,$null,is,%display. [ $+ [ $network ] ])
      halt
    }
    if ($2 == CHAN) || ($2 == CHANNEL) {
      set %display. [ $+ [ $network ] ] CHAN
      if (%do.hex. [ $+ [ $network ] ] == ON) { $point $report(Display,$null,is,%display. [ $+ [ $network ] ]) $+ $report(Hex,$null,is,%do.hex. [ $+ [ $network ] ]) }
      else { $point $report(Display,$null,is set to,%display. [ $+ [ $network ] ]) }
      halt
    }
    if ($2 == NOT) || ($2 == NOTI) || ($2 == NOTICE) {
      set %display. [ $+ [ $network ] ] NOTICE
      if (%do.hex. [ $+ [ $network ] ] == ON) { $point $report(Display,$null,is,%display. [ $+ [ $network ] ]) $+ $report(Hex,$null,is,%do.hex. [ $+ [ $network ] ]) }
      else { $point $report(Display,$null,is,%display. [ $+ [ $network ] ]) }
      halt
    }
    if ($2 == HEX) {
      if ($3 == ON) {
        set %do.hex. [ $+ [ $network ] ] ON
        ;
        ;set %do.hex. [ $+ [ $network ] ] OFF
        ;$point $report(Display,$null,Hex is diabled until i get notice out working.)
        ;
        $point $report(Display,$null,is,%display. [ $+ [ $network ] ]) $+ $report(Hex,$null,is,%do.hex. [ $+ [ $network ] ])
        halt
      }
      if ($3 == OFF) {
        set %do.hex. [ $+ [ $network ] ] OFF
        msg # $report(Display,$null,is,%display. [ $+ [ $network ] ])
        halt
      }
      else { $point $report(Display,$null,Use:,.display hex ON/OFF) }
    }
  }
  ;#.dns Format: .dns <-s(STATS)|-i(INFO)|-d(DIG)> [<domian.name>] (Manages ISC BIND dns server.)
  if ($strip($1) == .dns) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == $null) { $point Format: .dns <-s(STATS)|-i(INFO)|-d(DIG)> [<domian.name>] (Manages ISC BIND dns server.) | halt }
    if ($exists(c:\temp\temp.txt) == $true) { .remove c:\temp\temp.txt }
    if ($2 == -s) {
      %method # Generating Bind DNS statistics, one minute ...
      .remove c:\dns\etc\namedb\named.stats
      .run -np c:\dns\bin\rndc.exe stats
      .timer 1 3 .play # c:\dns\etc\namedb\named.stats 100
      halt
    }
    if ($2 == -i) {
      %method # Gathering running server info, one minute ...
      .run -n cmd.exe /c C:\dns\bin\rndc.exe status > temp.txt
      ;if ($exists(temp.txt) == $false) { $point Error playing file, the fucking thing is missing | halt }
      .timerlll 1 3 .play # temp.txt 100
      halt
    }
    if ($2 == -d) {
      if ($3 == $null) { halt }
      %method # Running dig $3- $+ , one minute ...
      ;.run -n cmd.exe /c C:\dns\bin\dig.exe $3-  > temp.txt
      if ($exists(temp.txt) == $false) { $point Error playing file, the fucking thing is missing | halt }
      else { .timer 1 3 play.filter # temp.txt }
      ;.timerldl 1 3 .play # temp.txt 100
      halt
    }
    halt
  }
  ;#.domath Format: .domath <##> <+-*/> <##> <+-*/> <##> (Does the entered math calulation.)
  if ($strip($1) == .domath) { if ($2 == $null) { $point Format: .domath <##> <+-*/> <##> <+-*/> <##> | halt } | $point $report(Math Calc,$null,Done,$calc($2-)) | halt }
  ;#.exit Format: .exit (Makes the bot exit.)
  if ($strip($1) == .exit) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }    
    $point $report(Exit,Done)
    if ($2 != $null) {
      .timer 1 1 quit $replace($2-,$chr(32),$chr(160))
      window -c $window($active)
      .timer -o 1 2 exit -n
      halt
    }
    else {
      .timer 1 1 quit $replace(Miss me while I'm gone!,$chr(32),$chr(160))
      window -c $window($active)
      .timer -o 1 2 exit -n
      halt
    }
  }
  ;#.extra Format: .extra <ON|OFF> (Turns a more verbose information ON or OFF.)
  if ($strip($1) == .extra) {
    if ($2 == $null) { msg # $report(Extra,$null,is set,%extra. [ $+ [ $network ] ],for,$network) | halt }
    if ($2 == ON) {
      set %extra. [ $+ [ $network ] ] ON
      msg # $report(Extra,$null,is set,%extra. [ $+ [ $network ] ],for,$network)
      halt
    }
    if ($2 == OFF) {
      set %extra. [ $+ [ $network ] ] OFF
      msg # $report(Extra,$null,is set,%extra. [ $+ [ $network ] ],for,$network)
      halt
    }
    halt
  }
  ;#.function Format: .function <-A|ALL <#room> (Generates stats for the given room.)
  if ($strip($1) == .gen) {
  }
  ;#.gen Format: .gen <#room> (Generates stats for the given room.)
  if ($strip($1) == .gen) {
    if ($2 == $null) { $point Format: .gen <#room> (Generates stats for the given room.) }
    var %tmp.stat = $remove($2,$chr(35))
    var %tmp.stat1 = D:\SS\MircStats\Config\ $+ %tmp.stat $+ .cfg
    if ($exists(%tmp.stat1)  == $true) {
      $point Generating Stats for $chr(35) $+ %tmp.stat $+ ....
      ;.timerSTATS. $+ %tmp.stat 1 30 $point Located: http://www.strangeout.com/~stats/ $+ %tmp.stat $+ /
      ;.run -np %tmp.stat1
      .run -np D:\SS\MircStats\mircstats.exe -c %tmp.stat $+ .cfg
    }
    if ($exists(%tmp.stat1) == $false) { $point There is no configuration file for that room. You'll need to make one huh. }
    halt
  }
  ;#.ghost Format: .ghost <nick> (Simply ghosts the nick. No other action is taken.)
  if ($strip($1) == .ghost) { $point $report(Ghost,$null,You need to edit this funtion - it doesn't do shit) | halt }
  ;#.quit Format: .quit -L|LIST <server> <reason> (Pick quit list|Makes the bot quit.)
  if ($strip($1) == .quit) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    quit.Pick $2-
    halt
  }
  ;#.heel Format: .heel <#room>|-A|ALL (Makes the bot deop itself.)
  if ($strip($1) == .heel) {
    if ($2 == $null) { .raw mode # -o $me | halt }
    if ($2 != $null) { 
      if ($2 == -A) || ($2 == ALL) {
        set %tmp.hquit 1
        :qhloop2
        If (%tmp.hquit <= $chan(0)) { 
          .raw mode $chan(%tmp.hquit) -o $me
          inc %tmp.hquit 
          goto qhloop2
        }
        unset %tmp.hquit
        halt
      }
      else { .raw mode $2 -o $me | halt }
    }
  }
  ;#.ident Format: .ident  (Makes the bot identify to chanserv using saved password.)
  ;#.identify Format: .identify (Makes the bot identify to chanserv using saved password.)
  if ($strip($1) == .identify) || ($strip($1) == .ident) { 
    if (*dal.net iswm $server) {
      if ($me == %bot.nick.1. [ $+ [ $network ] ]) && (%bot.nick.1.pass. [ $+ [ $network ] ] != $null) { nickserv identify %bot.nick.1. [ $+ [ $network ] ] %bot.nick.1.pass. [ $+ [ $network ] ] }
      if ($me == %bot.nick.2. [ $+ [ $network ] ]) && (%bot.nick.2.pass. [ $+ [ $network ] ] != $null) { nickserv identify %bot.nick.2. [ $+ [ $network ] ] %bot.nick.2.pass. [ $+ [ $network ] ] }
      $point $report(Ident,Done)
      halt
    }
    else {
      if ($me == %bot.nick.1. [ $+ [ $network ] ]) && (%bot.nick.1.pass. [ $+ [ $network ] ] != $null) { nickserv identify %bot.nick.1. [ $+ [ $network ] ] %bot.nick.1.pass. [ $+ [ $network ] ] }
      if ($me == %bot.nick.2. [ $+ [ $network ] ]) && (%bot.nick.2.pass. [ $+ [ $network ] ] != $null) { nickserv identify %bot.nick.2. [ $+ [ $network ] ] %bot.nick.2.pass. [ $+ [ $network ] ] }
      $point $report(Ident,Done)
      halt
    }
  }
  ;#.ignore Format: .ignore <nick/ip> (Makes the bot ignore given <nick or ip> for 15 minutes.)
  if ($strip($1) == .ignore) { if ($2 == $null) { $point Format: .ignore <nick/ip> | halt } | .ignore -u900 $2 | $point $report(Ignore,$2,Added) | halt }
  ;#.ircx Format: .ircx (Makes the bot set itself to ircx mode.)
  if ($strip($1) == .ircx) {
    .ircx
    $point $report(IRCx Mode,$null,Set,%IRCX.mode. [ $+ [ $network ] ])
    halt
  }
  ;#.invite Format: .invite <nick or .invite <nick> [<#channel>] (Makes the bot invite <nick> to current channel or to #channel.)
  if ($strip($1) == .invite) {
    if ($2 == $null) { $point Format: .invite <nick> or .invite <nick> <#channel> | halt }
    if ($3 == $null) { .invite $2 # | $point $report(Invite,$2,#) | halt }
    else {
      if ($chr(35) isin $3) { .invite $2 $3 | $point $report(Invite,$2,$3) | halt }
      else { .invite $2 # | $point $report(Invite,$2,#) | halt }
    }
  }
  ;#.join Format: .join #room [key] (Makes the bot join #channel.)
  if ($strip($1) == .join) {
    if ($2 == $null) { $point Format: .join #room or .join #room <key> | halt }
    if ($chr(35) !isin $2) { var %t.join = $chr(35) $+ $2 }
    else { var %t.join = $2 }
    if ($3 != $null) { set %Key. [ $+ [ $chan ] ] [ $+ [ . ] ] $+ [ $network ] $3- }
    .join %t.join %Key. [ $+ [ $chan ] ] [ $+ [ . ] ] $+ [ $network ]
    $point $report(Joined,$null,%t.join,Done)
    halt
  }
  ;#.kick Format: .kick [<channel>] <nick> <message> (Makes the bot kick <nick> on current channel or on [channel].)
  if ($strip($1) == .kick) {
    if ($2 == $null) { $point Format: .kick [<channel>] <nick> <message> | halt }
    if ($2 == %boss. [ $+ [ $network ] ]) { halt }
    if ($chr(35) isin $2) { .kick $2 $3 $4- | halt } | else { .kick # $2 $3- | halt }
  }
  ;#.lag Format: .lag <ON|OFF|-S/SECONDS> <No parameter will show the bots lag on the server.)
  if ($strip($1) == .lag) {
    if ($2 == ON) { Lagon | halt }
    if ($2 == OFF) { Lagoff | halt }
    if ($2 == seconds) || ($2 == -S) { 
      if ($3 == $null) {
        set %Lag.mrc.secs. [ $+ [ $network ] ] 15
        $point $report(Lag,$server,Interval set to,%Lag.mrc.secs. [ $+ [ $network ] ])
      }
      if ($3 != $null) && ($3 isnum) {
        set %Lag.mrc.secs. [ $+ [ $network ] ] $3
        $point $report(Lag,$server,Interval set to,%Lag.mrc.secs. [ $+ [ $network ] ]) 
      }
    }
    if (%lag.check. [ $+ [ $network ] ] == OFF) { $point $report(Lag,$null,is OFF) | halt }
    $point $report(Lag,$server,%Lag.mrc. [ $+ [ $network ] ])
    halt
  }
  ;#.LiveMenu Format: .livemenu (Enters the interactive ip to ip mirc ini editor.)
  if ($strip($1) == .livemenu) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    ;if ($2 == $null) { $point.LiveMenu Format: .livemenu (Enters the interactive ip to ip mirc ini editor.) | halt }
    LiveMenu # $nick
    ;  if ($2 == silent) { .notice %boss. [ $+ [ $network ] ] $report(Lag Report,$server,%Lag.mrc. [ $+ [ $network ] ]) | halt }
    ;  else { $point $report(Lag Report,$server,%Lag.mrc. [ $+ [ $network ] ]) | halt }
  }
  ;#.log Format: .log <-s ON/OFF|-q ON/OFF|ON|OFF|SHOW> (Turns log reads on or off.)
  if ($strip($1) == .log) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == $null) { $point Forat: .log <-s ON/OFF|-q ON/OFF|ON|OFF|SHOW> (Turns log reads on or off.) | halt }
    LOG.ADJUST # $2-m
    halt
  }
  ;#.server Format: .server <-m> <server address:port> (Makes the bot login to <server address:port> with a possible new window.)
  if ($strip($1) == .server) {
    ;if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == $null) && ($3 == $null) {
      $point $report(Server,Error,You need to include the server address.)
      $point $report(Server,$null,server <-m> <valid.server.address> New Window)
      halt
    }
    set %ServTmp1 0
    if ($2 == -m) { set %ServTmp1 1 | set %ServTmp2 $3 | goto ServCon }
    if ($3 == -m) { set %ServTmp1 1 | set %ServTmp2 $2 | goto ServCon }
    if ($3 == $null) { set %ServTmp1 0 | set %ServTmp2 $2 | goto ServCon }
    $point Error in Server conmmand.
    halt
    :ServCon
    $point $report(Server Connecting,New Window,%ServTmp1,To:,%ServTmp2)
    if (%ServTmp1 == 0) { server %ServTmp2 | halt }
    if (%ServTmp1 == 1) { server -m %ServTmp2 | halt }
  }
  ;#.auser Format: .auser <nick> (Adds a user to the UserList)
  if ($strip($1) == .auser) {
    if ($2 == $null) { $point Format: .auser <nick> | halt }
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    auser 4 $address($2,4) $2
    $point I am now stuck taking orders from $2 $+ , sucks to be me.
    halt
  }
  ;#.ruser Format: .ruser <nick> (Removes a user from the UserList)
  if ($strip($1) == .ruser) {
    if ($2 == $null) { $point Format: .ruser <nick> | halt }
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    ruser $2
    $point Thanks for getting $2 the fuck off my back.
    halt
  }
  ;#.luser Format: .luser (Lists the users in the UserList)
  if ($strip($1) == .luser) {
    $point $report(UList,$null,Extracting UserList)
    var %tmpul = 1
    while (%tmpul <= $ulist(*,0)) {
      if ($level($address($ulist(*,%tmpul).info,1)) = 5) || ($level($address($ulist(*,%tmpul).info,4)) = 5) { $point $report(%tmpul,$ulist(*,%tmpul),$ulist(*,%tmpul).info,Level 5) }
      if ($level($address($ulist(*,%tmpul).info,1)) = 4) || ($level($address($ulist(*,%tmpul).info,4)) = 4) { $point $report(%tmpul,$ulist(*,%tmpul),$ulist(*,%tmpul).info,Level 4) }
      if ($level($address($ulist(*,%tmpul).info,1)) = 3) || ($level($address($ulist(*,%tmpul).info,4)) = 3) { $point $report(%tmpul,$ulist(*,%tmpul),$ulist(*,%tmpul).info,Level 3) }
      if ($level($address($ulist(*,%tmpul).info,1)) = 2) || ($level($address($ulist(*,%tmpul).info,4)) = 2) { $point $report(%tmpul,$ulist(*,%tmpul),$ulist(*,%tmpul).info,Level 2) }
      if ($level($address($ulist(*,%tmpul).info,1)) = 1) || ($level($address($ulist(*,%tmpul).info,4)) = 1) { $point $report(%tmpul,$ulist(*,%tmpul),$ulist(*,%tmpul).info,Level 1) }
      inc %tmpul
      if (%tmpul > $ulist(*,0)) { break }
    }
    $point $report(UList,$null,End of List.)
  }
  ;#.mail Format: .mail <ON|OFF|-U/USER> [<nick>] (Checks for CNN Breaking news or if USER has mail.)
  if ($strip($1) == .mail) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == $null) { $point Format: .mail <ON|OFF|-U/USER> [<nick>] (Checks for CNN Breaking news or if USER has mail.) | halt }
    if ($2 == ON) { .timerMAIL 0 120 mail #COS | set %mail.run ON | $point $report(MailCheck,$null,is now,%mail.run) | halt }
    if ($2 == OFF) { .timerMAIL OFF | set %mail.run OFF | unset %mail.user | set %mail.write OFF | $point $report(MailCheck,$null,is now,%mail.run) | halt }
    if ($2 == -U) || ($2 == USER) { mail #COS $3 | halt }
    halt
  }
  ;#.menu Format: .menu (Enables the Spy Menu.)
  if ($strip($1) == .menu) { if ($nick != %boss. [ $+ [ $network ] ]) { halt } | .enable #Menu | $point $report(Spy Menu,ON) | menu # | halt }
  ;#.base Format: .base <NICK|CHANNEL> (Sets up the base user/#room reported to.)
  if ($strip($1) == .base) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 != $null) { set %base. [ $+ [ $network ] ] $2 | goto ch1 | halt }
    $point $report(Format:,$null,.base <NICK|CHANNEL>,Sets up the base USER or #ROOM reported to.) 
    $point $report(Format:,$null,.display <CHAN/NOTICE>,Sets up the display method)
    :ch1
    $point $report(Display Method,$null,%display. [ $+ [ $network ] ]) $report(Base,$null,%base. [ $+ [ $network ] ])
    halt
  }
  ;#.mk Format: .mk (Makes the bot mass kick current room.)
  if ($strip($1) == .mk) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    mkall #
    .cycle
    halt
  }
  ;#.pending Format: .pending (Let's you know $true or $false if the machine has a reboot pending.)
  if ($strip($1) == .pending) {
    halt
  }
  ;#.take Format: .take (Makes the bot try to take the current room.)
  if ($strip($1) == .take) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    mkall #
    halt
  }
  ;#.mode Format: .mode <raw command> (Makes the bot send a server raw.)
  if ($strip($1) == .mode) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    .mode $2 $3 $4 $5 $6 $7 $8 $9 
    $point $report(Mode,set,$2-,Done)
    halt
  }
  ;#.nick Format: .nick <nick> ALL (Changes the bots nick or ALL bots to <base nick>[#####].)
  if ($strip($1) == .nick) {
    if $3 == ALL) { nick $2 $+ $chr(91) $+ $rand(0,9) $+ $rand(0,9) $+ $rand(0,9) $+ $rand(0,9) $+ $rand(0,9) $+ $chr(93) | halt }
    else { nick $2 | halt }
  }
  ;#.bnick Format: .bnick [INC/LONG] <base nick> (Changes all the bots nick to <base nick>[#] or <base nick>[#####].)
  if ($strip($1) == .bnick) { 
    if ($2 == inc) { .nick $3 $+ $chr(91) $+ $right($remove($nopath($mircini),.ini),-3) $+ $chr(93) | halt }
    if ($2 == long) { .nick $2 $+ $chr(91) $+ $rand(0,9) $+ $rand(0,9) $+ $rand(0,9) $+ $rand(0,9) $+ $rand(0,9) $+ $chr(93) | halt }
    if ($2 != inc) && ($2 != long) { .nick $3 $+ $chr(91) $+ $right($remove($nopath($mircini),.ini),-3) $+ $chr(93) | halt }  
  }
  ;#.op Format: .op [-A|ALL|-L|LAST|<chan>] [<nick>] (makes the bot op the boss or nick on current or given channel.)
  ;#.o Format: .o [-A|ALL|-L|LAST|<chan>] [<nick>] (makes the bot op the boss or nick on current or given channel.)
  if ($strip($1) == .o) || ($strip($1) == .op) {
    if ($2 == $null) { mode $chan +o $nick | halt }
    if ($chr(35) isin $2) {
      if ($3 == $null) { mode $2 +o $nick }
      else { mode $2 +o $3 }
      halt
    }
    if ($2 == -A) || ($2 == ALL) { if ($3 == $null) { op.me %boss. [ $+ [ $network ] ] } | else { op.me $3 } | halt }
    if ($2 == -L) || ($2 == LAST) { mode $chan +o %lastjoin. [ $+ [ $network ] $+ ] . [ $+ [ $chan ] ] | halt }
    else {
      mode $chan +o $2
      halt
    }
  }
  ;#.oper  Format: .oper [COMLST] (makes the bot /Oper to the server.)
  if ($strip($1) == .oper) {
    if ($2 == -H) || ($2 == HELP) {
      $point .Oper -NS <nick> (Nick to save)
      $point .Oper -NC (Clear nick)
      $point .Oper -PS <password> (oper password to save)
      $point .Oper -PC (Clear Password)
      $point .Oper -PB (Password into the clipboard buffer)
      $point .Oper -L|LIST (Display your goods, obviously)
    }
    if (%irc.oper.nick.[ $+ [ $network ] ] == $null) {
      $point No nick is saved to oper with.
      $point .Oper -NS <nick> (Nick to save)
      $point .Oper -NC (Clear nick)
      $point .Oper -PS <password> (oper password to save)
      $point .Oper -PC (Clear Password)
      $point .Oper -PB (Password into the clipboard buffer)
      $point .Oper -L|LIST (Display your goods, obviously)
    }
    if (%irc.oper.pass.[ $+ [ $network ] ] == $null) {
      $point No password is saved to oper with.
      $point .Oper -NS <nick>.....(Nick to save)
      $point .Oper -NC............(Clear nick)
      $point .Oper -PS <password>.(oper password to save)
      $point .Oper -PC............(Clear Password)
      $point .Oper -PB............(Password into the clipboard buffer)
      $point .Oper -L|LIST........(Display your goods, obviously)
    }
    if ($2 == -NS) {
    }
    if ($2 == -NC) {
    }
    if ($2 == -PS) {
    }
    if ($2 == -PC) {
    }
    if ($2 == -PB) {
    }
    if ($2 == -L) || ($2 == LIST) {
    }
    if ($2 == -S|SEND) {
      .raw oper %irc.oper.nick %irc.oper.pass
      $point Your saved Oper has been sent
      halt
    }
  }
  ;#.unoper Format: .unoper (makes the bot send /Unoper to the server. Works only if supprted.)
  if ($strip($1) == .unoper) { if ($2 == $null) { .raw unoper | halt } }
  ;#.part Format: .part [-a|ALL|<channel>] (Parts current, all, or given channel.)
  if ($strip($1) == .part) {
    if ($2 == $null) { part # I'm out | halt }
    if ($2 != $null) {
      if ($2 == ALL) || ($2 == -A) { partall | halt }
      if ($chr(35) !isin $2) { var %t.part = $chr(35) $+ $2 }
      else { var %t.part = $2 }
      part %t.part Gotta go!
      $point $report(Parted,$null,%t.part,Done)
      halt
    }
  }
  ;#.ping Format: .ping [<nick|channel>] (Pings you, nick, or channel. )
  if ($strip($1) == .ping) {
    if ($2 == $null) { 
      set %ping.chan #
      set %ping.nick $nick
      .raw -q privmsg $nick : $+ $chr(1) $+ PING $ticks $+ $chr(1)
      halt
    }
    if ($2 != $null) {
      set %ping.chan #
      if ($chr(35) isin $2) { unset %ping.nick }
      else { set %ping.nick $2 }
      .raw -q privmsg $2 : $+ $chr(1) $+ PING $ticks $+ $chr(1)
      halt
    }
  }
  ;#.pound Format: .pound <channel> (Make the bot(s) try to join a room hundreds of times a minute.)
  if ($strip($1) == .pound) { if ($me ison $2) { halt } | else { set %pound $2 | set %pound %pound $+ $chr(44) | set %pound $str(%pound,20) | set %pound.active ON | /pound | set %report Pound on $2 | /report1 # Engaged | halt } }
  ;#.prop Format: .prop [channel] (Sets the props on current channel or [channel].)
  if ($strip($1) == .prop) {
    halt
    if ($2 == $null) {
      if (%owner. [ $+ [ # ] ] != $null) { prop # OWNERKEY %owner. [ $+ [ # ] ] }
      if (%host. [ $+ [ # ] ] != $null) { prop # HOSTKEY %host. [ $+ [ # ] ] }
      .raw mode # +ntw
      halt
    }
    if ($2 != $null) {
      if (%owner. [ $+ [ $2 ] ] != $null) { /prop $2 OWNERKEY %owner. [ $+ [ $2 ] ] }
      if (%host. [ $+ [ $2 ] ] != $null) { .prop $2 HOSTKEY %host. [ $+ [ $2 ] ] }
      .raw mode $2 +ntw
      set %report Props in $2 | /report1 # Set
      halt
    }
  }
  ;#.put Format: .put [#channel] <text> (Makes the bot say <text> on [#channel] or current channel if not defined.)
  if ($strip($1) == .put) {
    if ($2 == $null) { $point Format: .put [#channel] <text> (Makes the bot say <text> on [#channel] or current channel if not defined.) }
    if ($chr(35) isin $2) { msg $2 $3- }
    else { msg # $2- }
    halt
  }
  if ($strip($1) == .unmask) { if ($2 == $null) { $point You must include the nick | halt } | unmask $gettok($address($2,2),2,64) $2 | halt }
  ;#.q Format: .q or .q <nick> or .q <nick> ALOT (Makes the bot +q the boss or <nick> or +qqqqqq <nick>.)
  if ($strip($1) == .q) {
    halt
    if ($2 == $null) { .raw mode # +q $nick | halt }
    elseif ($2 == ?) { .raw mode $chan +q %lastjoin. [ $+ [ $network ] $+ ] . [ $+ [ $chan ] ] | halt }
    else { .raw mode # +q $2 | halt }
  }
  ;#.rand Format: .rand (Gives the bot a random lettered nick.)
  if ($strip($1) == .rand) { .nick $rand(A,Z) $+ $rand(A,Z) $+ $rand(A,Z) $+ $rand(A,Z) $+ $rand(A,Z) $+ $rand(A,Z) $+ $rand(A,Z) $+ $rand(A,Z) | halt }
  ;#.raw Format: .raw <raw command> (This is a no go command)
  if ($strip($1) == .raw) {
    if ($2 == $null) { $point $report(Format,$null,$null,.raw <raw command>,This is a no go command) | halt }
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    $replace($2-,$chr(160),$chr(32))
    $point $report(Raw,$null,Sent,$2-)
    halt
  }
  ;#.restart Format: .restart <ON|OFF> ( Sets reconnect after disconnect for the bot [You must use .quit to exit if ON (or DROP DEAD)]. )
  ;#.reconnect Format: .reconnect <ON|OFF> ( Sets reconnect after disconnect for the bot [You must use .quit to exit if ON (or DROP DEAD)]. )
  if ($strip($1) == .reconnect) || ($strip($1) == .restart) {
    var %tmp.reconnect = $lcr
    if ($2 == ON) {
      set %reconnect. [ $+ [ $network ] ] ON
    }
    if ($2 == OFF) {
      set %reconnect. [ $+ [ $network ] ] OFF
    }
    else { $point $report(Reconnect,$null,is set to,%reconnect. [ $+ [ $network ] ]) | halt }
    $point $report(Reconnect,$null,switched to,%reconnect. [ $+ [ $network ] ])
    return
  }
  ;#.remkey Format: .remkey (Deletes the owner and host key on the current channel.)
  if ($strip($1) == .remkey) { unset %owner. [ $+ [ # ] ] | unset %host. [ $+ [ # ] ] | set %report OwnerKey and Hostkey | /report1 # Deleted | halt }
  ;#.recover Format: .recover <nick/OFF> (The bot recovers given nickname. Or turns recover off.)
  if ($strip($1) == .recover) { 
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    recover $2
    halt
  }
  ;#.release Format: .release 1|2 (release saved nick 1 or 2. Which ever is held by NickServ)
  if ($strip($1) == .release) {
    if ($2 == $null) {
      $point $report(Format:,$null,$null,$null,$null,.release 1|2 (release saved nick 1 or 2. Which ever is held by NickServ))
      halt
    }
    $point $report(Release,$null,From NickServ,Saved Nick,$2)
    if ($2 == 1) { ns RELEASE %bot.nick.1. [ $+ [ $network ] ] %bot.nick.1.pass. [ $+ [ $network ] ] | .timer 1 15 nick %bot.nick.1. [ $+ [ $network ] ] | halt }
    if ($2 == 2) { ns RELEASE %bot.nick.2. [ $+ [ $network ] ] %bot.nick.2.pass. [ $+ [ $network ] ] | .timer 1 15 nick %bot.nick.2. [ $+ [ $network ] ] | halt }
    halt
  }
  ;#.reload Format: .reload (reloads the bots scripts)
  if ($strip($1) == .reload) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    load.again
  }
  ;#.reup Format: .reup (Causes the bot to restart)
  if ($strip($1) == .reup) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($network == Dalnet) { server irc.dal.net | return }
    if ($network == Libera.Chat) { server irc.Libera.Chat | return }
    if ($network == Rizon) { server irc.rizon.net | return }
    if ($network == UnderNet) { server us.undernet.org | return }
    else { server $server | return }
    halt
  }
  ;#.safe Format: .safe (Goes into Safe mode ignoring everything except you)
  if ($strip($1) == .safe) { .ignore -u60 *!*@* | halt }
  ;#.scanlog Format: .scanlog ON/OFF/SET (Reads %boss. [ $+ [ $network ] ] the scanlog as it happens.)
  if ($strip($1) == .scanlog) {
    if ($2 == $null) { $point Format: .scanlog ON/OFF/SET (Reads %boss. [ $+ [ $network ] ] the scanlog as it happens.) | halt }
    if ($2 == ON) { .timerSCANLOG -m 0 100 SL.PLAY | $point $report(ScanLog,$null,Play,Enabled) | halt }
    if ($2 == OFF) { .timerSCANLOG OFF | $point $report(ScanLog,$null,Play,Disabled) | halt }
    if ($2 == SET) { $point $report(ScanLog,Error,There is no set funtion in scanlog yet.) | halt }
    halt
  }
  ;#.seen Format: .seen <nick> (When the bot has seen <nick>)
  if ($2 == .seen) {
    if ($3 == ON) {
      load -rs seen.mrc
      notice %boss. [ $+ [ $network ] ] Lastseen has been loaded and turned on
      halt
    }
    if ($3 == OFF) {
      unload -rs seen.mrc
      notice %boss. [ $+ [ $network ] ] Lastseen has been turned off and unloaded
      halt
    }
  }
  ;#.shit Format: .shit [ON|OFF|-A|ADD|-D|DEL|DELETE|-C|CLEAR|-L|LIST|-S|SHOW] <NICK/IP> (manages the shitlist)
  ;#.shitlist Format: .shitlist [ON|OFF|-A|ADD|-D|DEL|DELETE|-C|CLEAR|-L|LIST|-S|SHOW] <NICK/IP> (manages the shitlist)
  if ($strip($1) == .shit) || ($strip($1) == .shitlist) {
    if ($2 == $null) { $point $report(Format,$null,.shit [ON|OFF|-A|ADD|-D|DEL|DELETE|-C|CLEAR|-L|LIST|-S|SHOW] <NICK/IP>) | halt }
    if ($2 == ON) { set %shitlist.Do. [ $+ [ $network ] ] ON | $point $report(ShitList,$null,Is Set,%shitlist.Do. [ $+ [ $network ] ]) | halt }
    if ($2 == OFF) { set %shitlist.Do. [ $+ [ $network ] ] OFF | $point $report(ShitList,$null,Is Set,%shitlist.Do. [ $+ [ $network ] ]) | halt }
    if ($2 == ADD) || ($2 == -A) {
      if ($3 == $null) { $point $report(ShitList,$null,$null,.shit -A/ADD <Nick/IP>) | halt }
      if ($chr(64) isin $3) { var %tmpip $3 }
      else { var %tmpip = $address($3,4) }
      if ($istok(%shitlist. [ $+ [ $network ] ],%tmpip,44) == $true) { $point $report(ShitList,Error,%tmpip,That IP is already in the shitlist) | halt }
      else { set %shitlist. [ $+ [ $network ] ] $addtok(%shitlist. [ $+ [ $network ] ],%tmpip,44) | $point $report(ShitList,Add,%tmpip,added to the ShitList) | halt }
    }
    if ($2 == -D) || ($2 == DEL) || ($2 == DELETE) {
      if ($3 == $null) || ($3 !isnum) {
        if ($chr(64) isin $3) { var %tmpip1 $3 }
        else { var %tmpip1 = $address($3,4) }
        if ($istok(%shitlist. [ $+ [ $network ] ],%tmpip1,44) != $true) { $point $report(ShitList,Error,%tmpip1,That IP is not in shitlist) | halt }
        else { set %shitlist. [ $+ [ $network ] ] $remtok(%shitlist. [ $+ [ $network ] ],%tmpip1,44) | $point $report(ShitList,Delete,%tmpip1,removed from the ShitList) | halt }
        halt
      }
      if ($3 != $null) && ($3 isnum) { $point $report(ShitList,$null,Delete,$gettok(%shitlist. [ $+ [ $network ] ],$3,44),%shitlist.Do. [ $+ [ $network ] ]) | set %shitlist. [ $+ [ $network ] ] $deltok(%shitlist. [ $+ [ $network ] ],$3,44) | halt }
    }
    if ($2 == CLEAR) || ($2 == -C) { set %shitlist. [ $+ [ $network ] ] "" | $point $report(ShitList,$null,Cleared) | halt }
    if ($2 == -S) || ($2 == SHOW) || ($2 == -L) || ($2 == LIST) {
      $point $report(ShitList,$null,Displaying the ShitList)
      var %tmp = 1
      while (%tmp <= $numtok(%shitlist. [ $+ [ $network ] ],44)) {
        $point $report(%tmp) $report($null,$gettok(%shitlist. [ $+ [ $network ] ],%tmp,44))
        inc %tmp
        if (%tmp > $numtok(%shitlist. [ $+ [ $network ] ],44)) { break }
      }
      $point $report(ShitList,$null,List Complete)
      halt
    }
  }
  ;#.say Format: .say <text> or .say <numberoftimes> <text> or .say <numberoftimes> <channel> <text>) (Puts text to active or given channel)
  if ($strip($1) == .say) {
    if ($2 == $null) { $point $report(Format,$null,$null,.say <text> or .say <numberoftimes> <text> or .say <numberoftimes> <channel> <text>) | halt }
    if ($2 !isnum) {
      if ($chr(35) isin $2) { msg $2 $3- | halt }
      else { msg # $2- | halt }
    }
  }
  if ($2 isnum) {
    set %tmvp 1
    if ($chr(35) isin $3) { while (%tmvp <= $2) { msg $3 $4- | inc %tmvp | if (%tmvp > $2) { break } } }
    if ($chr(35) !isin $3) { while (%tmvp <= $2) { msg # $3- | inc %tmvp | if (%tmvp > $2) { break } } }
    unset %tmvp
    halt
  }
  ;#.slc Format: .slc [<-s (SHOW)|-r (RESET)>} (Configures the Security Log)
  if ($strip($1) == .slc) { slc $2- | halt }
  ;#.lastseen Format: .lastseen <nick> (last time a person was seen and where)
  ;#.seen Format: .seen <nick> (last time a person was seen and where)
  ;#.con Format: .con (Lists the server connected to)
  ;#.conn Format: .conn (Lists the server connected to)
  ;#.connect Format: .connect (Lists the server connected to)
  ;#.connection Format: .connection (Lists the server connected to)
  if ($strip($1) == .con) || ($strip($1) == .conn) || ($strip($1) == .connect) || ($strip($1) == .connection) {
    ;$point $report(Connection,$null,Bot is connected to ,$scid(0) servers)
    var %tmp.srv0 = $remove($1,.) $+ :
    var %tmp.srv1 = 1
    var %tmp.srv2 = $var(connect*,0)
    while (%tmp.srv1 <= %tmp.srv2) {
      if (%tmp.srv2 == 1) { $point $report(%tmp.srv0,%tmp.srv1,$var(connect*,%tmp.srv1).value,$null,%connserv. [ $+ [ $var(connect*,%tmp.srv1).value ] ]) | break }
      else { $point $report(%tmp.srv0,%tmp.srv1,$var(connect*,%tmp.srv1).value,$null,%connserv. [ $+ [ $var(connect*,%tmp.srv1).value ] ])  }
      inc %tmp.srv1
      if (%tmp.srv1 > %tmp.srv2) { break }
    }
    ;$point $report(%tmp.srv0,$null,End of List)
  }
  ;#.setss Format: .setss <server> (Setup for servers)
  if ($strip($1) == .setss) {
    if ($2 == $null) {
      $point $report(Format,$null,$null,.setss <server>)
      $point Valid Server letters are: s = strange, d = dal
      $point Valid Server letters are: r = rizon, l = libera.chat
      halt
    }
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    Set.SS # $2- | halt
  }
  ;#.ss Format: .ss  [ON/OFF/STATS/NICK] [DAL/RIZ] <room to join/nickforsocket> (spy from current serv to another)
  ;#.servspy Format: .servspy  [ON/OFF/STATS/NICK] [DAL/RIZ] <room to join/nickforsocket> (spy from current serv to another)
  if ($strip($1) == .ss) || ($strip($1) == .servspy) {
    if ($2 == $null) { $point $report(Format,$null,$null,.ss ON/OFF/STATS/NICK/SERVER/PASS/PORT DAL/RIZ <room to join/nickforsocket/newpass/port> (spy from current serv to another)) | halt }
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    SS.Command $1-
    halt
  }
  if ($strip($1) == .spell) { $point Please use /desc or /describe | halt }
  ;#.desc Format: .desc <word> (Searches for spelling and definition.)
  ;#.describe Format: .describe <word> (Searches for spelling and definition.)
  if ($strip($1) == .desc) || ($strip($1) == .describe) {
    if ($2 == $null) { $point $report(Format:,.describe word (Searches for spelling and definition.)) | halt }
    else { spell # $2 | halt }
    halt
  }
  ;#.st Format: .st [ON/OFF] (allows other users to talk through the spy sockets.)
  ;#.spy Format: .spy [ON/OFF] <#room> (.)
  if ($strip($1) == .spy) {
    if ($2 == $null) { $point $report(Format:,.spy ON/OFF #room) | halt }
    if ($2 == ON) {
      if ($me !ison $3) { .join $3 %owner. [ $+ [ $3 ] ] }
      set %spy ON
      set %spy1 $3
      set %spy2 # 
      $point $report(Spy,%spy1,Enabled)
      halt
    }
    if ($2 == OFF) { set %spy OFF | set %spy1 "" | set %spy2 "" | $point $report(Spy,Disabled) | halt }
  }
  ;#.spytalk Format: .spytalk [ON/OFF] (allows other users to talk through the spy sockets.)
  if ($strip($1) == .spytalk) || ($strip($1) == .st) {
    if ($2 == $null) { $point $report(Format,$null,$null,.spytalk ON/OFF, Current: %server.spy.talk) | $point $report(Format,$null,$null,.st ON/OFF, Current: %server.spy.talk) }
    else {
      if ($2 == ON) { set %server.spy.talk ON }
      else { set %server.spy.talk OFF }
      $point $report(SpyTalk,SET,%server.spy.talk) 
    }
    halt 
  }
  ;#.stop Format: .stop (stops a .pound)
  if ($strip($1) == .stop) { .timerPND OFF | set %pound "" | set %pound.active == OFF | set %report Pound | /report1 # Off | halt }
  ;#.talk Format: .talk [ON|OFF|-A/ADD|-D/DEL|-L/LIST|-S/STATUS|-H/HELP] <#room> (Controls Interactive Speach for the given <#room>.)
  if ($strip($1) == .talk) {
    if ($2 == -H) || ($2 == HELP) { $point $report(Format: .talk [ON|OFF|-A/ADD|-D/DEL|-L/LIST|-S/STATUS] <#room> (Controls Interactive Speach for the given <#room>.)) | halt }
    if ($2 == ON) {
      set %talk.on. [ $+ [ $network ] ] ON
      if ($3 == $null) { $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ]) | halt }
      if ($3 != $null) {
        if ($chr(35) !isin $3) { $point $report(Error,$null,Room names include $chr(35)) | halt }
        set %talk.room. [ $+ [ $network ] ] $addtok(%talk.room. [ $+ [ $network ] ],$3,44) 
      }
      $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ])
      $point $report(Active Rooms,$null,$null,$replace(%talk.room. [ $+ [ $network ] ],$chr(44),$chr(32)))
      halt
    }
    if ($2 == OFF) {
      set %talk.on. [ $+ [ $network ] ] OFF
      if ($3 == $null) { $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ]) | halt }
      if ($3 != $null) { set %talk.on. [ $+ [ $network ] ] ON | set %talk.room. [ $+ [ $network ] ] $remtok(%talk.room. [ $+ [ $network ] ],$3,44) }
      $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ])
      $point $report(Active Rooms,$null,$null,$replace(%talk.room. [ $+ [ $network ] ],$chr(44),$chr(32)))
      halt
    }
    if ($2 == -L) || ($2 == LIST) {
      if (%talk.on. [ $+ [ $network ] ] == $null) { set %talk.on. [ $+ [ $network ] ] OFF }
      $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ])
      $point $report(Active Rooms,$null,$null,$replace(%talk.room. [ $+ [ $network ] ],$chr(44),$chr(32)))
      halt
    }
    if ($2 == -A) || ($2 == ADD) {
      set %talk.room. [ $+ [ $network ] ] $addtok(%talk.room. [ $+ [ $network ] ],$3,44)
      $point $report(Active Rooms,$null,$null,$replace(%talk.room. [ $+ [ $network ] ],$chr(44),$chr(32)))
      halt
    }
    if ($2 == -D) || ($2 == DEL) {
      set %talk.room. [ $+ [ $network ] ] $remtok(%talk.room. [ $+ [ $network ] ],$3,44)
      $point $report(Active Rooms,$null,$null,$replace(%talk.room. [ $+ [ $network ] ],$chr(44),$chr(32)))
      halt
    }
    if ($2 == -S) || ($2 == STATUS) {
      $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ])
      $point $report(Active Rooms,$null,$null,$replace(%talk.room. [ $+ [ $network ] ],$chr(44),$chr(32)))
      halt
    }
    $point $report(Interactive Speach,$null,Turned,%talk.on. [ $+ [ $network ] ])
  }
  ;#.timer Format: .timer (displays the currently active timers and info.)
  if ($strip($1) == .timer) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($3 == OFF) { .timer $2 OFF | $point $report(Turned off $2 timer) | halt }
    timer.show #
  }
  ;#.tease Format: .tease (.)
  if ($strip($1) == .tease) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    /rt # $2
    halt
  }
  ;#.ver Format: .ver <-F|FULL> (returns bot|full version.)
  if ($strip($1) == .ver) {
    if ($nick == %boss. [ $+ [ $network ] ]) { $point Hi Boss }
    else { $point Hi Friend }
    $point $ver
    $point Using mIRC $version
    if ($2 == -F) || ($2 == FULL) {
      if ($seenver != $null) { $point Using Seen+ $seenver }
      $point Using TinyWeather
      $point Includes 8ball Module
      $point Includes Joke Sheet Module
    }
    $point Done.
    halt
  }
  ;#.you Format: .you <nick> (causes the bot to take the given nick.)
  if ($strip($1) == .you) {
    if ($2 == $null) { $point $report(You,$null,Error,$null,You must include a nick after: you <nick>. Thats how it works.) | halt }
    nick $2
    halt
  }
  ;#.drop_dead Format: drop_dead (causes the bot to exit all servers, exit the software, and quit completely.)
  if ($strip($1) == drop) && ($2 == dead) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    $point $report(Exit,$null,$null,Done)
    exit
    halt
  }
  ;#.go_away Format: go_away <##|forever> (causes the bot to exit the room for two minutes. Or <forever>, or how many seconds you say.)
  if ($strip($1) == go) && ($2 == away) {
    set %verytmp #
    msg # Fine then.
    part # pffft
    if ($3 isnum) { .timer $+ $rand(1,99) 1 $3 join %verytmp | unset %verytmp | halt }
    if ($3 != forever) { .timer $+ $rand(1,99) 1 120 join %verytmp }
    unset %verytmp
    halt
  }
  ;#.get_rid_of Format: get_rid_of [nick] (causes the bot to kick someone out of the room you are in.)
  if ($strip($1) == get) && ($2 == rid) && ($3 == of) {
    if ($4 == %boss. [ $+ [ $network ] ]) { $point Not on your best day, asshole. | halt }
    if ($4 == $me) { $point What? Do I look stupid? | halt }
    .raw kick # $4 :Bosses $+ $chr(160) $+ Orders
    halt
  }
  ;#.setvar Format: .setvar <variable> <value>/CLEAR (allows you to create, set, change, or clear a variable.)
  if ($strip($1) == .setvar) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == $null) { $point $report(Format:,$null,.setvar <variable> <value>/CLEAR) | halt }
    if ($3 == CLEAR) {
      $point $report(SetVar,$null,unsetting $2)
      unset $2
      halt
    }
    if ($3 == $null) {
      if ($var($2,1) == $null) { halt }
      else { $point $report(SetVar,$2,=,$var($2,1).value) | halt }
    }
    else {
      if (*%* !iswm $2) { $point $report(SetVar,Error,Not a proper variable) | halt }
      set $2 $3-
      $point $report(SetVar,setting,$2,$3-)
      halt
    }
  }
  ;#.sw Format: .sw (.)
  if ($strip($1) == .sw) {
    if ($2 == $null) { $point $report(Format,$null,$null,.sw <raw socket command> | halt }
    sockwrite -n * $2 $3 $4 $5 $6 $7 $8 $9
    $point $report(Socket Command,Sent,$2-) | halt
  }
  ;#.sock Format: .sock FIRE/KILL/SHOW (working with the socks)
  if ($strip($1) == .sock) || ($strip($1) == .socks) {
    if ($2 == $null) { $point $report(Format,$null,$null,.sock(s) FIRE $chr(35) $+ $chr(35) $+ /KILL/SHOW) | halt }
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == SHOW) {
      $point $report(Format,$null,$null,.sock(s) FIRE  $chr(35) $+ $chr(35) $+ /KILL/SHOW)
      halt
    }
    if ($2 == KILL) { sockclose * | $point $report(Sockets Killed) | halt }
    if ($2 == FIRE) {
      var %tmp.SF = 1
      while (%tmp.SF <= $3) {
        sockopen Protect $+ $rand(A,Z) $+ $rand(A,Z) $server 6667
        inc %tmp.SF
        if (%tmp.SF > $3) { break }
      }
      $point $report(Fired,$3,to,$server)
      halt
    }
  }
  ;#.sl Format: .sl (.)
  if ($strip($1) == .sl) { sl # | halt }
  ;#.info Format: .info (.)
  if ($strip($1) == .info) {
    $point $report(Info,Error,The Information Utility is not yet configured)
    halt
  }
  ;#.spawn Format: .spawn # (.)
  if ($strip($1) == .spawn) {
    $point $report(Spawn,Error,Spawn Hold On Line 1003-1004)
    halt
  }
  if ($left($strip($1-),1) == >) { SSPy $1- }
  ;#.ez Format: .ez ON/OFF/SERVER #room/server (turns on easy-relay)
  if ($strip($1) == .ez) {
    if ($2 == $null) {
      $point $report(Format:,.ez ON/OFF/SERVER #room/server,turns on easy-relay)
      $point $report(Current Room,%easy.room) $report(Current Server,%easy.server)
    }
    if ($2 == ON) {
      if ($3 == $null) { .set %easy.room # }
      else { .set %easy.room $3 }
      $point $report(Ez-Relay,Active,%easy.room,to,%easy.server)
      halt 
    }
    if ($2 == OFF) { .unset %easy.room | $point $report(Ez-Relay,$null,OFF) | halt }
    if ($2 == SERVER) { .set %easy.server $3 | $point $report(Ez-Relay,Server Set,%easy.server) | halt }
  }
  ;#.wz Format: .wz <city, state|zipcode> (returns the weather)
  if ($strip($1) == .wz) {
    .load -rs weather.mrc
    if ($2 == $null) { $point Format: .wz <city, state|zipcode> (returns the weather) | halt }
    elseif ($2 == OFF) { sockclose wttr | $point $report(Weather,OFF,sockets closed.) | return }
    elseif ($2 == SAVE) { wz.save $3- }
    else { wz.weather # $nick $2- | return }
  }
  ;#.my_weather Format: my_weather (returns your saved weather location)
  if ($strip($1) == my) && ($2 == weather) {
    set %tta. [ $+ [ $network ] ] $read($mircdirtext\wz_save.txt,w,* $+ $nick $+ *)
    if (%tta. [ $+ [ $network ] ] == $null) { $point $report(Error,$null,You don't have a saved location. Please do .wz <city, state>) | halt }  
    wz.weather # $nick $gettok(%tta. [ $+ [ $network ] ],3,44)
  }
  ;#.var Format: .var <%variable> (Shows infomation on a given variable)
  if ($strip($1) == .var) {
    if ($nick != %boss. [ $+ [ $network ] ]) { halt }
    if ($2 == COUNT) { $point $report(Var,$var(*,0),set variables) | halt }
    if ($var($2,1) = $null) { $point $report(Var,Error,The variable,$2,does not exist) | halt }
    else {
      if ($var($2,0) == 1) { $point $report(Var,$var($2,1),=,$var($2,1).value) | halt } 
      else { $point $report(Var,$null,There are,$var($2,0),Displaying:) }
      if ($var($2,0) > 1) {
        var %tmp.vr 1
        while (%tmp.vr <= $var($2,0)) {
          $point $report(Var,$var($2,%tmp.vr),=,$var($2,%tmp.vr).value)
          inc %tmp.vr
          if (%tmp.vr > $var($2,0)) { break }
        }
      }
      $point $report(Var,$null,End of List.)
    }
    halt
  }
  ;#.x Format: .x (x Servers login.)
  if ($strip($1) == .x) {
    msg x@channels.undernet.org LOGIN $me %bot.nick.1.pass. [ $+ [ $network  ] ]
    $point $report(X Login,$null,Complete)
  }
  ;#.notify Format: .notify [-A/ADD|-D/Del|-L/LIST]<ON|OFF|nickname> [note] (Adds/Removes a user from the notify list.)
  if ($strip($1) == .notify) {
    if ($2 == $null) { $point $report(Format: .notify [-A/ADD|-D/Del|-L/LIST]<ON|OFF|nickname> [note] (Adds/Removes a user from the notify list.)) | halt }
    if ($2 == HELP) {
      $point $report(The notify list is like a buddy list. It notifies you when someone in your list comes on or leaves the IRC network that you are on.)
      halt
    }
    if ($2 != $null) {
      if ($2 == -A) || ($2 == ADD) {
        if ($3 != $null) { .notify $3 $4 }
        $point $report(Notify,$null,Add,$3,$4)
        halt
      }
      if ($2 == -D) || ($2 == DEL) {
        if ($3 != $null) { .notify -r $3 }
        $point $report(Notify,$null,Delete,$3)
        halt
      }
      if ($2 == -L) || ($2 == LIST) {
        ;$point $report(Notify,$null,%tmp.Note.1,in the notify list)
        $point $report($chain(5)) $report(Notify) $report($chain(5))
        var %tmp.Note.1 = 1
        while (%tmp.Note.1 <= $notify(0)) {
          $point $report(Notify,$null,%tmp.Note.1,$notify(%tmp.Note.1))
          inc %tmp.Note.1
          if (%tmp.Note.1 > $notify(0)) { break }
        }
        halt
      }
      if ($2 == ON) {
        .notify on
        $point $report(Notify,$null,Set,On)
        halt
      }
      if ($2 == OFF) {
        .notify off
        $point $report(Notify,$null,Set,Off)
        halt
      }
      else { 
        notify $2-
        $point $report(Notify,$null,$null,$null,$2-)
      }
      halt
      if ($2 == $null) {
        ;Properties: ison, note, sound, sound2, whois, addr, network
      }
    }
  }
}
