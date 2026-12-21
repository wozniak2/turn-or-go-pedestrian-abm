;JEZELI MAGNIT JEST WIEKSZY NIZ SCENT TO NIE CZUJA NESTA
;DODANY ARROW
;CNT ZMNIEJSZONY DO 3
; ZMIENIONE WARTOSCI SCENT DLA YELLOW AND RED PATCHES

extensions [gis]
breed [targets target ]
breed [crowds crowd]
breed [walkers walker]
globals [
         build            ;; GIS dataset
         foot
         inter
         patch_size
         ]

patches-own
[
  turtles-num   ;; number of turtles on the patch
  counter
  visited?
]

turtles-own
[
  destination?                ;; true on destination patches, false elsewhere UWAGA TUTAJ ZMIENIAM
  destination-scent           ;; number that is higher closer to the destination
  future-destination-scent
  stop?
  old-px
  old-py
  px
  py
  cnt
  dpahead
  speed
  speed-limit
  memoryxy
  memoryx
  memoryy
  head.mem
  satisfaction
]


to setup

  __clear-all-and-reset-ticks
  ask patches [set pcolor yellow]
  set patch_size 6
  set-patch-size patch_size


  set build gis:load-dataset "dane/bui.shp"
  set inter gis:load-dataset "dane/int.shp"
  set foot gis:load-dataset "dane/foot.shp"

  draw
  display-streets-in-patches
  setup-agents

end

to draw
  clear-drawing


  gis:set-drawing-color black  gis:draw inter 5 ;;
  gis:set-drawing-color gray  gis:draw build 1 ;;  MALUJE NA SZARO SHAPEFILE 1 to szerokość
  gis:set-drawing-color black  gis:draw foot 5 ;;

    gis:set-world-envelope (gis:envelope-union-of (gis:envelope-of build)
                                                (gis:envelope-of foot)
                                                (gis:envelope-of inter))
end



to display-streets-in-patches

  ask patches gis:intersecting inter
  [ set pcolor black  ]
    ask patches gis:intersecting build
  [ set pcolor red]
   ask patches gis:intersecting foot
  [set pcolor black]

end

to setup-patches-destination
  ask turtles  [setup-destination] ;; TUTAJ TEZ ZMIENIAM

end

to setup-destination  ;; patch procedure

  set stop? false
;  set destination? patch -6 -31 ; ; !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    set destination? patch 83 42 ; ; !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

  ask (patch-set destination?) [set pcolor green]
end

to setup-agents
  set-default-shape turtles "arrow"
  create-walkers num-agen
  create-crowds 105
  put-on-street
  ask turtles [set speed 1 set memoryxy [] set memoryx [] set memoryy [] set head.mem []]
  ask turtles [set cnt 0]
  ask patches with [ pcolor = black ] [set counter 0 set visited? FALSE]
  setup-patches-destination
end

to put-on-street

    ;ask turtles [setxy -33 -33 ]  ; UWAGAAAAAAA!!!!!!!!!!!!!!!!!!!!    !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
   ;ask turtles [setxy -77 88 ]  ; UWAGAAAAAAA!!!!!!!!!!!!!!!!!!!!    !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
   ask walkers [setxy -71 -36 ]  ; UWAGAAAAAAA!!!!!!!!!!!!!!!!!!!!    !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
   ask crowds [setxy 14 -17 ]  ; UWAGAAAAAAA!!!!!!!!!!!!!!!!!!!!    !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    ask turtles [set heading random 360 set speed-limit 1.5]                ; UWAGA USTAWIONY HEADING !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
end


to go

   ask walkers [ set memoryx lput item 1 gis:envelope-of self memoryx
                 set memoryy lput item 2 gis:envelope-of self memoryy
                 set memoryxy lput gis:envelope-of self memoryxy
                 set head.mem lput heading head.mem ]

    ask walkers with [ stop? = false ]

  [
    set old-px pxcor
    set old-py pycor
    if (any? patches in-radius 2 with [ pcolor = green ]) [ set stop? true stop ]



    if (([pcolor] of patch-ahead 1 = black)  or ([pcolor] of patch-ahead 2 = black))
    [control-speed fd speed]



    if ([pcolor] of patch-ahead 1 != black) and ([pcolor] of patch-ahead 2 != black)
       [rt random 15  set speed 0.4 ]

    set px pxcor
    set py pycor


    if (old-px = px) and (old-py = py)
    [set cnt cnt + 1]
    if cnt > 2
    [rt 180
    set cnt 0]


    control-speed
    go-to-destination

 ]

  ask crowds  [ if ticks >= 75 [
    set old-px pxcor
    set old-py pycor

    if (([pcolor] of patch-ahead 1 = black)  or ([pcolor] of patch-ahead 2 = black))
    [ fd 1]



    if ([pcolor] of patch-ahead 1 != black) and ([pcolor] of patch-ahead 2 != black)
       [rt random 15  set speed 0.4 ]

    set px pxcor
    set py pycor


    if (old-px = px) and (old-py = py)
    [set cnt cnt + 1]
    if cnt > 2
    [rt 180
    set cnt 0]
  ] ]



ask patches [count-visits]
tick
end

to count-visits  ;; patch proc
  if (pcolor = black) [
    if count walkers-here > 0 [
      set counter (counter + 1) set visited? TRUE
    ]
  set plabel counter
  ]
end

to control-speed
   let people-per-patch count turtles-here
   if people-per-patch = 1 [speed-up-people]
   if people-per-patch > 1 [
   let people-ahead-x other turtles in-cone (1 + speed) 180
   let person-ahead-x min-one-of people-ahead-x [distance myself]
   if person-ahead-x != nobody [
      set speed [speed] of person-ahead-x
      slow-down-people
     ]
   ]

  if speed < 0 [set speed 0.4]
  if speed > speed-limit [set speed speed-limit ]
end

to speed-up-people
  set speed (speed + abs(random-normal 0.5 0.1))
end

to slow-down-people
  set speed abs(speed - abs(random-normal 0.5 0.1))
end

to go-to-destination  ;; turtle procedure
  if patch-here != destination? [check_correct_direction]
end

to check_correct_direction  ;; turtle procedure                        TUTAJ ODBIERAM WARTOŚĆ SCENT JEŻELI JEST ŻÓŁTY

  let scent scent-val
  let scent2-yellow discount * scent
  let scent2-red discount2 * scent

  let magnit magnit-val

  ;;;;;;;; GO AHEAD
  let pahead patch-ahead 1
  let pahead2 patch-ahead 2

  let scent-ahead  scent - [ distance pahead ] of destination? * magnit
  ifelse ([pcolor] of pahead = black)
  [

   if ([pcolor] of pahead2 = yellow)
     [set scent-ahead scent-ahead - scent2-yellow ]
     if ([pcolor] of pahead2 = red)
     [set scent-ahead scent-ahead - scent2-red ]
    ]
  [set scent-ahead scent-ahead - aversion ]

  ;;;;;;;;;;; GO RIGHT
  let prahead patch-right-and-ahead 30 1
  let prahead2 patch-right-and-ahead 30 2


  let scent-right-ahead  scent - [ distance prahead ] of destination? * magnit
   ifelse ([pcolor] of prahead = black)
  [
  if ([pcolor] of prahead2 = yellow)
     [set scent-right-ahead scent-right-ahead - scent2-yellow ]
  if ([pcolor] of prahead2 = red)
     [set scent-right-ahead scent-right-ahead - scent2-red ]
  ]
  [set scent-right-ahead scent-right-ahead - aversion ]

  ;;;;;;;;;;; GO LEFT
  let plahead patch-left-and-ahead 30 1
  let plahead2 patch-left-and-ahead 30 2


  let scent-left-ahead   scent - [ distance plahead ] of destination? * magnit
  ifelse ([pcolor] of plahead = black)
  [
      if ([pcolor] of plahead2 = yellow)
     [set scent-left-ahead scent-left-ahead - scent2-yellow ]
   if ([pcolor] of plahead2 = red)
     [set scent-left-ahead scent-left-ahead - scent2-red ]
  ]
  [set scent-left-ahead scent-left-ahead  - aversion
   set speed speed - abs(random-normal 0.5 0.1)]


  ;;;;; GO LEFT 90
  let pl patch-left-and-ahead 90 1
  let pl2 patch-left-and-ahead 90 2
  let scent-left   scent - [ distance pl ] of destination? * magnit
   ifelse ([pcolor] of pl = black)
   [
      if ([pcolor] of pl2 = yellow)
     [set scent-left scent-left - scent2-yellow ]
  if ([pcolor] of pl2 = red)
     [set scent-left scent-left - scent2-red ]
  ]
   [set scent-left scent-left - aversion]

;;;;;; GO RIGHT 90
  let pr patch-right-and-ahead 90 1
  let pr2 patch-right-and-ahead 90 2

  let scent-right  scent - [ distance pr ] of destination? * magnit
   ifelse ([pcolor] of pr = black)
   [
     if ([pcolor] of pr2 = yellow)
     [set scent-right scent-right - scent2-yellow ]
   if ([pcolor] of pr2 = red)
     [set scent-right scent-right - scent2-red ]

  ]
   [set scent-right scent-right - aversion]

;;;;;;;;;;; FINAL CALCULATION
  if (scent-right-ahead > scent-ahead) and (scent-right-ahead > scent-left-ahead) and (scent-right-ahead > scent-left) and (scent-right-ahead > scent-right)
  [rt 30]
   if (scent-left-ahead > scent-ahead) and (scent-left-ahead > scent-right-ahead) and (scent-left-ahead > scent-left) and (scent-left-ahead > scent-right)
  [lt 30]
   if (scent-left > scent-ahead) and (scent-left > scent-left-ahead) and (scent-left > scent-right-ahead)  and (scent-left > scent-right)
  [lt 90 ]
   if (scent-right > scent-ahead) and (scent-right > scent-left-ahead) and (scent-right > scent-left) and (scent-right > scent-right-ahead)
  [rt 90 ]

end
to-report coordx

  report [memoryx] of walkers

end

to-report coordy

  report [memoryy] of walkers

end

to-report coordxy

  report [memoryxy] of walkers

end

to-report mean-speed

  report mean [speed] of walkers with [ stop? = FALSE ]
end

to-report head

  report mean [heading] of walkers

end


to-report visited-patches
  report count patches with [counter > 0]
end


to-report reached-destination
  report count walkers with [stop? = TRUE] / num-agen
end
to-report destx
  report item 1 gis:envelope-of patch 83 42
end

to-report desty
  report item 2 gis:envelope-of patch 83 42
end
@#$#@#$#@
GRAPHICS-WINDOW
400
10
1614
1225
-1
-1
6.0
1
10
1
1
1
0
0
0
1
-100
100
-100
100
1
1
1
ticks
30.0

BUTTON
41
319
153
352
NIL
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
176
290
348
323
num-agen
num-agen
0
200
25.0
1
1
NIL
HORIZONTAL

BUTTON
52
386
142
421
NIL
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
175
338
370
371
magnit-val
magnit-val
0
50
1.0
1
1
NIL
HORIZONTAL

SLIDER
175
391
347
424
scent-val
scent-val
0
100
50.0
1
1
NIL
HORIZONTAL

SLIDER
189
523
361
556
discount
discount
0
1
0.27
0.01
1
NIL
HORIZONTAL

SLIDER
184
563
356
596
discount2
discount2
0
1
0.31
0.01
1
NIL
HORIZONTAL

SLIDER
213
453
385
486
aversion
aversion
0
100
50.0
1
1
NIL
HORIZONTAL

PLOT
145
664
345
814
speed
NIL
NIL
0.0
10.0
0.0
2.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot mean-speed"

PLOT
171
914
371
1064
sd of heading
NIL
NIL
0.0
10.0
0.0
10.0
true
false
"" ""
PENS
"default" 1.0 0 -16777216 true "" "plot mean [ heading ] of turtles"

MONITOR
199
111
323
156
NIL
reached-destination
17
1
11

MONITOR
146
209
349
254
NIL
count patches with [ counter = 0 ]
17
1
11

MONITOR
60
602
118
647
NIL
coordxy
17
1
11

@#$#@#$#@
## WHAT IS IT?

This model uses GIS extension in order to simulate traffic in the city of Torino (Italy) and it shows how traffic conditions influence pollution in the city; in addition it is possible to approximate the amount of money lost due to traffic delays.

## HOW IT WORKS

Patches not intersecting the GIS represent streets and, of course, turtles (cars) can only move on these patches. Turtles are expected to "drive" on the right, speed is represented by the number of patches they go forward and it decreases if there are any other turtles ahead.
Each patch has an indicator of its pollution levels depending on the number of cars on it and pollution diffuses to other patches as time passes.
Each turtle shows speed, waiting time and motion time.

## HOW TO USE IT

First of all setup allows to import the GIS, then it is possible to move on the map and choose different areas of the city of Torino; there is a zoom utility but it is recommended to set zoom between 0.05 and 0.08 before going on.
Display-streets-in-patches (a bit slow) makes the distinction between streets and buildings, while draw-streets draws roadways. Notice that it is possible to open or close parts of a street using close-street-here and open-street-here.
Setup-cars creates the selected number of turtles and Go makes them move.
Two buttons allow to follow one of the turtles and to change color to its path.
Two switches allow to consider pollution and to show its concentration on the map; notice that original colors can be brought back using cancel-colors.
Change-street-color makes streets fade at car passage.

## THINGS TO NOTICE

It is advisable to follow this order in pressing buttons:
setup / display-streets-in-patches / draw-streets / setup-cars / go.

## THINGS TO TRY

Sliders:

cost-of-working represents the average cost of an hour of work (in euros or dollars)

poll-dispersion, if positioned at 1.00 no pollution is dissipated, if positioned at 2.00 50% of pollution disappears

The pollution growth caused by cars is represented by a normal probability distribution with parameters pollution-mean and deviation-mean

## CREDITS AND REFERENCES

SantaFeStreets model -- http://backspaces.net/wiki/NetLogo_Bag_of_Tricks#NetLogo_GIS
Traffic Grid model -- Netlogo Library
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
0
Rectangle -7500403 true true 151 225 180 285
Rectangle -7500403 true true 47 225 75 285
Rectangle -7500403 true true 15 75 210 225
Circle -7500403 true true 135 75 150
Circle -16777216 true false 165 76 116

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.0.4
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
1.0
-0.2 1 1.0 0.0
0.0 1 1.0 0.0
0.2 1 1.0 0.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
