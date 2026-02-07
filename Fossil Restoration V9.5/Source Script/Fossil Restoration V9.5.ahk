;    
; Fossil Restoration Version 9.5
; Language:       English    
; Platform:       Windows XP 32/64 bits, Vista 32/64 bits
; Author:         Dark_Force9999   
;    
; Script Function:    
; This script automatically restore fossils for the user for the game Mabinogi.
;    
    
#NoEnv  ; Recommended for performance and compatibility with future AutoHotkey releases.    
SendMode Input  ; Recommended for new scripts due to its superior speed and reliability.    
SetWorkingDir %A_ScriptDir%  ; Ensures a consistent starting directory.  

#MaxThreadsPerHotkey 2

#IfWinActive Mabinogi

TurnOn = 0

^Esc::
ExitApp  
Return
    
End::  
Pause
Return
    
Insert::
Suspend
Return
    
$^r::
Reload  
Return

NumpadEnter::
$x::
   MouseMove, 600, 600
   Sleep, 100
   GoTo, Scan1
   Return

$z::
Suspend
if TurnOn = 0
{
TurnOn++
MsgBox Auto detect has been turned On.
GoTo, ScanLoop
}
else
{
Reload
Return
}
Return


ScanLoop:
while TurnOn = 1 {
   Sleep, 1000
   GoTo, Scan1
}

Scan1:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 beak.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file beak.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      GoTo, Scan2
   else
      SoundPlay found.wav
      GoTo, beak

Scan2:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 pelvis.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file pelvis.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      GoTo, Scan3
   else
      SoundPlay found.wav
      GoTo, pelvis

Scan3:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 scapula.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file scapula.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      GoTo, Scan4
   else
      SoundPlay found.wav
      GoTo, scapula

Scan4:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 skull.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file skull.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      GoTo, Scan5
   else
      SoundPlay found.wav
      GoTo, skull

Scan5:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 star.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file star.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      GoTo, Scan6
   else
      SoundPlay found.wav
      GoTo, star

Scan6:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 tibia.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file tibia.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      GoTo, Scan7
   else
      SoundPlay found.wav
      GoTo, tibia

Scan7:
   ImageSearch, FoundX, FoundY, 1,1,600, 600, *50 tooth.bmp
   if ErrorLevel = 2
      {
      MsgBox Image file tooth.bmp is missing from directory.
      Return
      }
   else if ErrorLevel = 1
      if TurnOn = 1
      GoTo, ScanLoop
      else 
      GoTo, Error
   else
      SoundPlay found.wav
      GoTo, tooth

Error:
   SoundPlay error.wav
   MsgBox Fossil window cannot be detected.
   Return
    
beak:  
 MouseMove,FoundX-44+ 198,FoundY-272+ 250
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 195,FoundY-272+ 252
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 306
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 161,FoundY-272+ 310
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 154,FoundY-272+ 312
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 146,FoundY-272+ 314
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 141,FoundY-272+ 316
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 136,FoundY-272+ 318
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 321
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 123,FoundY-272+ 323
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 115,FoundY-272+ 327
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 109,FoundY-272+ 331
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 101,FoundY-272+ 336
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 93,FoundY-272+ 342
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 85,FoundY-272+ 349
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 153,FoundY-272+ 313
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 80,FoundY-272+ 354
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 72,FoundY-272+ 364
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 68,FoundY-272+ 371
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 64,FoundY-272+ 378
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 61,FoundY-272+ 384
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 59,FoundY-272+ 395
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 77,FoundY-272+ 414
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 85,FoundY-272+ 412
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 92,FoundY-272+ 410
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 99,FoundY-272+ 408
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 102,FoundY-272+ 407
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 109,FoundY-272+ 405
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 118,FoundY-272+ 403
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 126,FoundY-272+ 402
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 135,FoundY-272+ 401
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 145,FoundY-272+ 401
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 154,FoundY-272+ 400
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 165,FoundY-272+ 400
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 178,FoundY-272+ 400
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 187,FoundY-272+ 399
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 197,FoundY-272+ 399
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 205,FoundY-272+ 397
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 213,FoundY-272+ 393
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 221,FoundY-272+ 382
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 226,FoundY-272+ 375
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 362
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 352
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 230,FoundY-272+ 346
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 227,FoundY-272+ 340
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 224,FoundY-272+ 335
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 219,FoundY-272+ 329
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 326
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 212,FoundY-272+ 323
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 207,FoundY-272+ 320
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 203,FoundY-272+ 317
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 200,FoundY-272+ 313
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 194,FoundY-272+ 307
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 192,FoundY-272+ 307
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 189,FoundY-272+ 306
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 465
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 236,FoundY-272+ 283
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 286
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 49,FoundY-272+ 281
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 51,FoundY-272+ 283
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 49,FoundY-272+ 470
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 48,FoundY-272+ 450
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 441
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 419
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 51,FoundY-272+ 423
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 303
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 237,FoundY-272+ 300
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 95,FoundY-272+ 300
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 93,FoundY-272+ 300
 Sleep, 117
 MouseMove,FoundX-44+ 88,FoundY-272+ 302
 Sleep, 117
 MouseMove,FoundX-44+ 82,FoundY-272+ 309
 Sleep, 117
 MouseMove,FoundX-44+ 79,FoundY-272+ 317
 Sleep, 117
 MouseMove,FoundX-44+ 76,FoundY-272+ 320
 Sleep, 117
 MouseMove,FoundX-44+ 74,FoundY-272+ 322
 Sleep, 117
 MouseMove,FoundX-44+ 70,FoundY-272+ 325
 Sleep, 117
 MouseMove,FoundX-44+ 67,FoundY-272+ 328
 Sleep, 117
 MouseMove,FoundX-44+ 62,FoundY-272+ 332
 Sleep, 117
 MouseMove,FoundX-44+ 59,FoundY-272+ 334
 Sleep, 117
 MouseMove,FoundX-44+ 56,FoundY-272+ 337
 Sleep, 117
 MouseMove,FoundX-44+ 55,FoundY-272+ 337
 Sleep, 117
 MouseMove,FoundX-44+ 57,FoundY-272+ 338
 Sleep, 117
 MouseMove,FoundX-44+ 64,FoundY-272+ 336
 Sleep, 117
 MouseMove,FoundX-44+ 72,FoundY-272+ 331
 Sleep, 117
 MouseMove,FoundX-44+ 79,FoundY-272+ 325
 Sleep, 117
 MouseMove,FoundX-44+ 88,FoundY-272+ 319
 Sleep, 117
 MouseMove,FoundX-44+ 94,FoundY-272+ 317
 Sleep, 117
 MouseMove,FoundX-44+ 100,FoundY-272+ 313
 Sleep, 117
 MouseMove,FoundX-44+ 103,FoundY-272+ 312
 Sleep, 117
 MouseMove,FoundX-44+ 104,FoundY-272+ 311
 Sleep, 117
 MouseMove,FoundX-44+ 105,FoundY-272+ 310
 Sleep, 117
 MouseMove,FoundX-44+ 107,FoundY-272+ 308
 Sleep, 117
 MouseMove,FoundX-44+ 108,FoundY-272+ 308
 Sleep, 117
 MouseMove,FoundX-44+ 102,FoundY-272+ 315
 Sleep, 117
 MouseMove,FoundX-44+ 98,FoundY-272+ 322
 Sleep, 117
 MouseMove,FoundX-44+ 94,FoundY-272+ 326
 Sleep, 117
 MouseMove,FoundX-44+ 92,FoundY-272+ 326
 Sleep, 117
 MouseMove,FoundX-44+ 88,FoundY-272+ 326
 Sleep, 117
 MouseMove,FoundX-44+ 84,FoundY-272+ 329
 Sleep, 117
 MouseMove,FoundX-44+ 81,FoundY-272+ 330
 Sleep, 117
 MouseMove,FoundX-44+ 80,FoundY-272+ 331
 Sleep, 117
 MouseMove,FoundX-44+ 78,FoundY-272+ 332
 Sleep, 117
 MouseMove,FoundX-44+ 78,FoundY-272+ 333
 Sleep, 117
 MouseMove,FoundX-44+ 76,FoundY-272+ 335
 Sleep, 117
 MouseMove,FoundX-44+ 72,FoundY-272+ 338
 Sleep, 117
 MouseMove,FoundX-44+ 70,FoundY-272+ 339
 Sleep, 117
 MouseMove,FoundX-44+ 70,FoundY-272+ 340
 Sleep, 117
 MouseMove,FoundX-44+ 69,FoundY-272+ 340
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 464
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 234,FoundY-272+ 462
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 257
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 211,FoundY-272+ 378
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 213,FoundY-272+ 375
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 211,FoundY-272+ 373
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 211,FoundY-272+ 371
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 196,FoundY-272+ 328
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 196,FoundY-272+ 326
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 161,FoundY-272+ 321
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 194,FoundY-272+ 323
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 200,FoundY-272+ 329
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 211,FoundY-272+ 373
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 175,FoundY-272+ 390
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 171,FoundY-272+ 390
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 111,FoundY-272+ 394
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 103,FoundY-272+ 395
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 93,FoundY-272+ 398
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 98,FoundY-272+ 396
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 87,FoundY-272+ 400
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove,FoundX+ 179,FoundY+ 133
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 151,FoundY+ 116
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 137,FoundY+ 116
 Sleep, 105
 Click Up,
 MouseMove,FoundX+ 131,FoundY+ 117
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 107,FoundY+ 117
 Sleep, 105
 Click Up,
 MouseMove,FoundX+ 35,FoundY+ 130
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 26,FoundY+ 128
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 42,FoundY+ 92
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 137,FoundY+ 144
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 151,FoundY+ 55
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 161,FoundY+ 60
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 176,FoundY+ 79
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 166,FoundY+ 99
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 167,FoundY+ 105
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 146,FoundY+ 47
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 177,FoundY+ 85
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 177,FoundY+ 90
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 171,FoundY+ 97
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 66,FoundY+ 121
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 46,FoundY+ 127
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 124,FoundY+ 27
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 33,FoundY+ 131
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 166,FoundY+ 101
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 101,FoundY+ 118
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 94,FoundY+ 118
 Sleep, 105
 Click Up,
 Sleep, 105
 MouseMove,FoundX+ 83,FoundY+ 119
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 74,FoundY+ 120
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 61,FoundY+ 122
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 81,FoundY+ 119
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 175,FoundY+ 76
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 138,FoundY+ 44
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 108,FoundY+ 52
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 93,FoundY+ 57
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 77,FoundY+ 64
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 46,FoundY+ 87
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 38,FoundY+ 97
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 29,FoundY+ 112
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 57,FoundY+ 123
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 129,FoundY+ 45
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 176,FoundY+ 92
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 168,FoundY+ 98
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 135,FoundY+ 116
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 51,FoundY+ 125
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 40,FoundY+ 129
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 51,FoundY+ 82
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 81,FoundY+ 62
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 105,FoundY+ 53
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 117,FoundY+ 50
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 120,FoundY+ 49
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 123,FoundY+ 47
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 125,FoundY+ 46
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 143,FoundY+ 45
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 147,FoundY+ 48
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 155,FoundY+ 57
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 164,FoundY+ 62
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 170,FoundY+ 67
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 176,FoundY+ 80
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 173,FoundY+ 96
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 166,FoundY+ 109
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 80,FoundY+ 119
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 73,FoundY+ 120
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 48,FoundY+ 126
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 45,FoundY+ 127
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 42,FoundY+ 128
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 74,FoundY+ 66
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 150,FoundY+ 52
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 113,FoundY+ 51
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 101,FoundY+ 54
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 98,FoundY+ 55
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 91,FoundY+ 58
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 85,FoundY+ 60
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 83,FoundY+ 61
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 79,FoundY+ 63
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 72,FoundY+ 67
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 67,FoundY+ 70
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 64,FoundY+ 72
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 61,FoundY+ 74
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 59,FoundY+ 75
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 41,FoundY+ 93
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 35,FoundY+ 101
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 32,FoundY+ 106
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 30,FoundY+ 110
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 28,FoundY+ 114
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 27,FoundY+ 116
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 26,FoundY+ 118
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 31,FoundY+ 108
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
  
pelvis:                             
 MouseMove,FoundX-44+ 195,FoundY-272+ 251
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 192,FoundY-272+ 259
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 154,FoundY-272+ 319
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 162,FoundY-272+ 315
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 171,FoundY-272+ 310
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 181,FoundY-272+ 305
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 189,FoundY-272+ 301
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 196,FoundY-272+ 300
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 204,FoundY-272+ 298
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 212,FoundY-272+ 298
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 223,FoundY-272+ 299
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 233,FoundY-272+ 301
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 304
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 142,FoundY-272+ 320
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 133,FoundY-272+ 320
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 317
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 124,FoundY-272+ 314
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 114,FoundY-272+ 309
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 106,FoundY-272+ 305
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 96,FoundY-272+ 301
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 87,FoundY-272+ 298
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 74,FoundY-272+ 297
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 66,FoundY-272+ 298
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 54,FoundY-272+ 301
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 45,FoundY-272+ 305
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 237,FoundY-272+ 463
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 49,FoundY-272+ 465
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 48,FoundY-272+ 454
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 239,FoundY-272+ 453
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 280
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 278
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 107,FoundY-272+ 293
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 167,FoundY-272+ 299
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 439
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 233,FoundY-272+ 361
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 52,FoundY-272+ 439
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 48,FoundY-272+ 361
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 183,FoundY-272+ 451
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 191,FoundY-272+ 447
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 204,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 206,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 210,FoundY-272+ 420
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 213,FoundY-272+ 412
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 405
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 400
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 224,FoundY-272+ 393
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 228,FoundY-272+ 386
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 228,FoundY-272+ 382
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 232,FoundY-272+ 367
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 362
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 104,FoundY-272+ 451
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 95,FoundY-272+ 446
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 87,FoundY-272+ 440
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 82,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 78,FoundY-272+ 430
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 77,FoundY-272+ 422
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 76,FoundY-272+ 415
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 73,FoundY-272+ 409
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 70,FoundY-272+ 403
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 64,FoundY-272+ 396
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 61,FoundY-272+ 389
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 58,FoundY-272+ 382
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 54,FoundY-272+ 368
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 55,FoundY-272+ 362
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 355
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 130,FoundY-272+ 450
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 160,FoundY-272+ 449
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 149,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 141,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 140,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 239,FoundY-272+ 357
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 239,FoundY-272+ 357
 Sleep, 45
 MouseMove,FoundX-44+ 240,FoundY-272+ 357
 Sleep, 45
 MouseMove,FoundX-44+ 241,FoundY-272+ 357
 Sleep, 45
 MouseMove,FoundX-44+ 241,FoundY-272+ 356
 Sleep, 45
 MouseMove,FoundX-44+ 242,FoundY-272+ 356
 Sleep, 45
 MouseMove,FoundX-44+ 241,FoundY-272+ 356
 Sleep, 45
 MouseMove,FoundX-44+ 241,FoundY-272+ 354
 Sleep, 45
 MouseMove,FoundX-44+ 241,FoundY-272+ 353
 Sleep, 45
 MouseMove,FoundX-44+ 241,FoundY-272+ 352
 Sleep, 45
 MouseMove,FoundX-44+ 242,FoundY-272+ 352
 Sleep, 45
 MouseMove,FoundX-44+ 242,FoundY-272+ 351
 Sleep, 45
 MouseMove,FoundX-44+ 243,FoundY-272+ 351
 Sleep, 45
 MouseMove,FoundX-44+ 244,FoundY-272+ 351
 Sleep, 45
 MouseMove,FoundX-44+ 244,FoundY-272+ 350
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 349
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 348
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 347
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 346
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 345
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 344
 Sleep, 45
 MouseMove,FoundX-44+ 244,FoundY-272+ 344
 Sleep, 45
 MouseMove,FoundX-44+ 243,FoundY-272+ 344
 Sleep, 45
 MouseMove,FoundX-44+ 243,FoundY-272+ 343
 Sleep, 45
 MouseMove,FoundX-44+ 243,FoundY-272+ 342
 Sleep, 45
 MouseMove,FoundX-44+ 244,FoundY-272+ 342
 Sleep, 45
 MouseMove,FoundX-44+ 244,FoundY-272+ 341
 Sleep, 45
 MouseMove,FoundX-44+ 244,FoundY-272+ 339
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 338
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 337
 Sleep, 45
 MouseMove,FoundX-44+ 245,FoundY-272+ 336
 Sleep, 45
 MouseMove,FoundX-44+ 246,FoundY-272+ 336
 Sleep, 45
 MouseMove,FoundX-44+ 247,FoundY-272+ 336
 Sleep, 45
 MouseMove,FoundX-44+ 247,FoundY-272+ 335
 Sleep, 45
 MouseMove,FoundX-44+ 247,FoundY-272+ 334
 Sleep, 45
 MouseMove,FoundX-44+ 248,FoundY-272+ 333
 Sleep, 45
 MouseMove,FoundX-44+ 248,FoundY-272+ 332
 Sleep, 45
 MouseMove,FoundX-44+ 248,FoundY-272+ 331
 Sleep, 45
 MouseMove,FoundX-44+ 248,FoundY-272+ 330
 Sleep, 45
 MouseMove,FoundX-44+ 249,FoundY-272+ 330
 Sleep, 45
 MouseMove,FoundX-44+ 249,FoundY-272+ 329
 Sleep, 45
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 360
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 46,FoundY-272+ 360
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 360
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 359
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 358
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 357
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 356
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 355
 Sleep, 45
 MouseMove,FoundX-44+ 44,FoundY-272+ 355
 Sleep, 45
 MouseMove,FoundX-44+ 43,FoundY-272+ 354
 Sleep, 45
 MouseMove,FoundX-44+ 43,FoundY-272+ 353
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 352
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 351
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 348
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 347
 Sleep, 45
 MouseMove,FoundX-44+ 40,FoundY-272+ 346
 Sleep, 45
 MouseMove,FoundX-44+ 40,FoundY-272+ 345
 Sleep, 45
 MouseMove,FoundX-44+ 40,FoundY-272+ 344
 Sleep, 45
 MouseMove,FoundX-44+ 40,FoundY-272+ 343
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 343
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 343
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 343
 Sleep, 45
 MouseMove,FoundX-44+ 43,FoundY-272+ 343
 Sleep, 45
 MouseMove,FoundX-44+ 43,FoundY-272+ 342
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 341
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 340
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 339
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 339
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 338
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 337
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 336
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 335
 Sleep, 45
 MouseMove,FoundX-44+ 40,FoundY-272+ 335
 Sleep, 45
 MouseMove,FoundX-44+ 39,FoundY-272+ 335
 Sleep, 45
 MouseMove,FoundX-44+ 39,FoundY-272+ 334
 Sleep, 45
 MouseMove,FoundX-44+ 38,FoundY-272+ 334
 Sleep, 45
 MouseMove,FoundX-44+ 38,FoundY-272+ 333
 Sleep, 45
 MouseMove,FoundX-44+ 38,FoundY-272+ 332
 Sleep, 45
 MouseMove,FoundX-44+ 37,FoundY-272+ 332
 Sleep, 45
 MouseMove,FoundX-44+ 37,FoundY-272+ 331
 Sleep, 45
 MouseMove,FoundX-44+ 37,FoundY-272+ 330
 Sleep, 45
 MouseMove,FoundX-44+ 37,FoundY-272+ 329
 Sleep, 45
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 257
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 221,FoundY-272+ 356
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 359
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 361
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 199,FoundY-272+ 412
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 197,FoundY-272+ 412
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 200,FoundY-272+ 410
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 193,FoundY-272+ 434
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 88,FoundY-272+ 413
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 88,FoundY-272+ 412
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 66,FoundY-272+ 360
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 66,FoundY-272+ 356
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 62,FoundY-272+ 353
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 143,FoundY-272+ 331
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 158,FoundY-272+ 330
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 185,FoundY-272+ 438
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 188,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 155,FoundY-272+ 424
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 153,FoundY-272+ 421
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 149,FoundY-272+ 423
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 141,FoundY-272+ 425
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 135,FoundY-272+ 422
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 133,FoundY-272+ 424
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 132,FoundY-272+ 424
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 131,FoundY-272+ 427
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 167,FoundY-272+ 399
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 168,FoundY-272+ 394
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 169,FoundY-272+ 390
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 168,FoundY-272+ 387
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 166,FoundY-272+ 386
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 163,FoundY-272+ 386
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 164,FoundY-272+ 388
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 164,FoundY-272+ 390
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 166,FoundY-272+ 394
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 119,FoundY-272+ 399
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 120,FoundY-272+ 394
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 122,FoundY-272+ 390
 Sleep, 105
 Click
 Sleep, 105
 MouseMove,FoundX-44+ 123,FoundY-272+ 386
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 122,FoundY-272+ 385
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 118,FoundY-272+ 386
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 118,FoundY-272+ 388
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 117,FoundY-272+ 389
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 117,FoundY-272+ 391
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 118,FoundY-272+ 393
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 192,FoundY-272+ 433
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 189,FoundY-272+ 435
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 130,FoundY-272+ 427
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 157,FoundY-272+ 428
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 173,FoundY-272+ 442
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 319
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 322
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 330
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 234,FoundY-272+ 331
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 74,FoundY-272+ 391
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove,FoundX+ 104,FoundY+ 59
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 112,FoundY+ 58
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 117,FoundY+ 56
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 134,FoundY+ 46
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 146,FoundY+ 41
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 195,FoundY+ 48
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 179,FoundY+ 81
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 177,FoundY+ 96
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 171,FoundY+ 114
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 160,FoundY+ 130
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 155,FoundY+ 147
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 114,FoundY+ 159
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 99,FoundY+ 153
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 98,FoundY+ 153
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 85,FoundY+ 160
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 72,FoundY+ 171
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 42,FoundY+ 137
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 21,FoundY+ 97
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 14,FoundY+ 79
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 8,FoundY+ 59
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 6,FoundY+ 43
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 30,FoundY+ 36
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 35,FoundY+ 36
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 71,FoundY+ 50
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 80,FoundY+ 56
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 93,FoundY+ 59
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
  
scapula:   
 MouseMove,FoundX-44+ 191,FoundY-272+ 253
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 192,FoundY-272+ 255
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 211,FoundY-272+ 308
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 210,FoundY-272+ 317
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 209,FoundY-272+ 324
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 207,FoundY-272+ 331
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 207,FoundY-272+ 338
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 206,FoundY-272+ 356
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 208,FoundY-272+ 350
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 198,FoundY-272+ 364
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 191,FoundY-272+ 378
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 187,FoundY-272+ 387
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 184,FoundY-272+ 395
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 183,FoundY-272+ 400
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 182,FoundY-272+ 411
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 182,FoundY-272+ 421
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 182,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 173,FoundY-272+ 445
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 167,FoundY-272+ 450
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 161,FoundY-272+ 458
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 148,FoundY-272+ 467
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 133,FoundY-272+ 466
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 126,FoundY-272+ 463
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 119,FoundY-272+ 457
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 111,FoundY-272+ 447
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 106,FoundY-272+ 438
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 101,FoundY-272+ 424
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 95,FoundY-272+ 416
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 91,FoundY-272+ 406
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 88,FoundY-272+ 397
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 391
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 82,FoundY-272+ 387
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 79,FoundY-272+ 379
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 75,FoundY-272+ 372
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 71,FoundY-272+ 354
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 72,FoundY-272+ 341
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 76,FoundY-272+ 329
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 80,FoundY-272+ 323
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 314
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 87,FoundY-272+ 307
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 97,FoundY-272+ 300
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 107,FoundY-272+ 296
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 117,FoundY-272+ 295
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 126,FoundY-272+ 297
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 130,FoundY-272+ 300
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 132,FoundY-272+ 302
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 144,FoundY-272+ 291
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 152,FoundY-272+ 288
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 157,FoundY-272+ 285
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 172,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 191,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 201,FoundY-272+ 279
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 209,FoundY-272+ 287
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 232,FoundY-272+ 280
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 239,FoundY-272+ 464
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 462
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 280
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 468
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 48,FoundY-272+ 471
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 468
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 275
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 68,FoundY-272+ 275
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 66,FoundY-272+ 464
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 46,FoundY-272+ 274
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 273
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 199,FoundY-272+ 391
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 193,FoundY-272+ 451
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 92,FoundY-272+ 457
 Sleep, 105
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 73,FoundY-272+ 420
 Sleep, 105
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 291
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 258
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 202,FoundY-272+ 298
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 196,FoundY-272+ 336
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 193,FoundY-272+ 332
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 189,FoundY-272+ 358
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 142,FoundY-272+ 311
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 155,FoundY-272+ 297
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 132,FoundY-272+ 314
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 136,FoundY-272+ 315
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 137,FoundY-272+ 315
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 141,FoundY-272+ 315
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 142,FoundY-272+ 316
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 202,FoundY-272+ 304
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 202,FoundY-272+ 310
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 100,FoundY-272+ 419
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 106,FoundY-272+ 415
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 81,FoundY-272+ 361
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 232,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 227,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 223,FoundY-272+ 275
 Sleep, 105
 Click
 Sleep, 135
 // Working
 MouseMove,FoundX+ 101,FoundY+ 32
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 104,FoundY+ 29
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 115,FoundY+ 24
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 118,FoundY+ 23
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 125,FoundY+ 15
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 142,FoundY+ 13
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 146,FoundY+ 14
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 148,FoundY+ 15
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 153,FoundY+ 18
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 156,FoundY+ 22
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 157,FoundY+ 28
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 156,FoundY+ 40
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 155,FoundY+ 45
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 154,FoundY+ 48
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 153,FoundY+ 53
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 152,FoundY+ 67
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 153,FoundY+ 74
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 146,FoundY+ 84
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 150,FoundY+ 81
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 140,FoundY+ 97
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 135,FoundY+ 106
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 128,FoundY+ 125
 Sleep, 105
 Click Up,
 Sleep, 135
 MouseMove,FoundX+ 128,FoundY+ 131
 Sleep, 105
 Click Down,
 Sleep, 105
 MouseMove,FoundX+ 127,FoundY+ 139
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 127,FoundY+ 157
 Sleep, 105
 Click Up,
 Sleep, 105
 MouseMove,FoundX+ 119,FoundY+ 167
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 101,FoundY+ 184
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 94,FoundY+ 184
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 73,FoundY+ 163
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 68,FoundY+ 152
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 62,FoundY+ 140
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 59,FoundY+ 134
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 56,FoundY+ 126
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 51,FoundY+ 115
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 48,FoundY+ 109
 Sleep, 105
 Click
 Sleep, 135
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 39,FoundY+ 91
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 37,FoundY+ 85
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 37,FoundY+ 77
 Sleep, 105
 Click Up,
 Sleep, 135
 MouseMove,FoundX+ 39,FoundY+ 68
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 48,FoundY+ 49
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 53,FoundY+ 41
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 60,FoundY+ 37
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 71,FoundY+ 34
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 72,FoundY+ 34
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 85,FoundY+ 41
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 88,FoundY+ 43
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 91,FoundY+ 44
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 96,FoundY+ 44
 Sleep, 105
 Click
 Sleep, 135
 // Working
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
  
skull:  
 MouseMove,FoundX-44+ 194,FoundY-272+ 253
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 193,FoundY-272+ 253
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 198,FoundY-272+ 316
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 202,FoundY-272+ 321
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 208,FoundY-272+ 328
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 211,FoundY-272+ 333
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 342
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 218,FoundY-272+ 349
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 219,FoundY-272+ 355
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 363
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 373
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 217,FoundY-272+ 383
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 213,FoundY-272+ 390
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 208,FoundY-272+ 399
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 203,FoundY-272+ 407
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 199,FoundY-272+ 413
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 194,FoundY-272+ 421
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 177,FoundY-272+ 431
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 168,FoundY-272+ 431
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 159,FoundY-272+ 438
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 144,FoundY-272+ 443
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 133,FoundY-272+ 444
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 115,FoundY-272+ 455
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 110,FoundY-272+ 453
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 101,FoundY-272+ 451
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 94,FoundY-272+ 447
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 88,FoundY-272+ 443
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 78,FoundY-272+ 438
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 72,FoundY-272+ 427
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 74,FoundY-272+ 414
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 75,FoundY-272+ 410
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 73,FoundY-272+ 402
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 69,FoundY-272+ 392
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 68,FoundY-272+ 379
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 70,FoundY-272+ 370
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 71,FoundY-272+ 363
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 78,FoundY-272+ 345
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 341
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 87,FoundY-272+ 337
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 94,FoundY-272+ 328
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 99,FoundY-272+ 323
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 106,FoundY-272+ 317
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 115,FoundY-272+ 309
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 121,FoundY-272+ 307
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 130,FoundY-272+ 304
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 141,FoundY-272+ 302
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 149,FoundY-272+ 300
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 157,FoundY-272+ 299
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 165,FoundY-272+ 300
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 173,FoundY-272+ 301
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 184,FoundY-272+ 304
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 187,FoundY-272+ 305
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 184,FoundY-272+ 305
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 191,FoundY-272+ 309
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 280
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 236,FoundY-272+ 464
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 219,FoundY-272+ 463
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 219,FoundY-272+ 282
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 282
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 53,FoundY-272+ 284
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 57,FoundY-272+ 285
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 467
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 462
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 229,FoundY-272+ 461
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 204,FoundY-272+ 440
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 171,FoundY-272+ 448
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 223,FoundY-272+ 309
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 198,FoundY-272+ 294
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 103,FoundY-272+ 302
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 62,FoundY-272+ 369
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 86,FoundY-272+ 296
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 63,FoundY-272+ 323
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 255
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 128,FoundY-272+ 434
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 135,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 125,FoundY-272+ 436
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 82,FoundY-272+ 372
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 370
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 84,FoundY-272+ 369
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 82,FoundY-272+ 366
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 82,FoundY-272+ 363
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 91,FoundY-272+ 350
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 92,FoundY-272+ 348
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 88,FoundY-272+ 352
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 98,FoundY-272+ 435
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 98,FoundY-272+ 434
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 433
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 129,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 80,FoundY-272+ 394
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 67,FoundY-272+ 446
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 128,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 186,FoundY-272+ 319
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 157,FoundY-272+ 310
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 366
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 429
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 83,FoundY-272+ 428
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 138,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 140,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 143,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 146,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 131,FoundY-272+ 432
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 273
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 120,FoundY-272+ 443
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 254,FoundY-272+ 427
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 84,FoundY-272+ 403
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 197,FoundY-272+ 331
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 189,FoundY-272+ 322
 Sleep, 105
 Click
 Sleep, 135
 // Working
 MouseMove,FoundX+ 42,FoundY+ 158
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 41,FoundY+ 157
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 40,FoundY+ 147
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 41,FoundY+ 144
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 42,FoundY+ 140
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 42,FoundY+ 135
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 41,FoundY+ 132
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 38,FoundY+ 124
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 36,FoundY+ 118
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 35,FoundY+ 112
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 35,FoundY+ 107
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 37,FoundY+ 102
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 40,FoundY+ 95
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 38,FoundY+ 88
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 49,FoundY+ 76
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 74,FoundY+ 49
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 79,FoundY+ 46
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 87,FoundY+ 43
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 94,FoundY+ 41
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 107,FoundY+ 39
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 109,FoundY+ 39
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 133,FoundY+ 42
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 142,FoundY+ 48
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 156,FoundY+ 64
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 161,FoundY+ 73
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 158,FoundY+ 115
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 154,FoundY+ 122
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 133,FoundY+ 148
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 122,FoundY+ 148
 Sleep, 105
 Click Up,
 Sleep, 105
 MouseMove,FoundX+ 115,FoundY+ 152
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 104,FoundY+ 159
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 83,FoundY+ 160
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 80,FoundY+ 164
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 71,FoundY+ 171
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 55,FoundY+ 162
 Sleep, 105
 Click
 Sleep, 135
 // Working
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
  
star:  
 MouseMove,FoundX-44+ 193,FoundY-272+ 257
 Sleep, 60
 Click
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 188,FoundY-272+ 319
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 189,FoundY-272+ 327
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 190,FoundY-272+ 331
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 199,FoundY-272+ 337
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 205,FoundY-272+ 340
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 211,FoundY-272+ 343
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 219,FoundY-272+ 349
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 223,FoundY-272+ 357
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 226,FoundY-272+ 365
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 222,FoundY-272+ 382
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 213,FoundY-272+ 391
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 202,FoundY-272+ 395
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 189,FoundY-272+ 400
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 182,FoundY-272+ 403
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 180,FoundY-272+ 414
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 178,FoundY-272+ 422
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 184,FoundY-272+ 295
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 177,FoundY-272+ 286
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 166,FoundY-272+ 282
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 152,FoundY-272+ 284
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 145,FoundY-272+ 288
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 137,FoundY-272+ 295
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 125,FoundY-272+ 305
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 115,FoundY-272+ 302
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 107,FoundY-272+ 299
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 95,FoundY-272+ 297
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 82,FoundY-272+ 298
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 74,FoundY-272+ 305
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 70,FoundY-272+ 312
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 70,FoundY-272+ 320
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 72,FoundY-272+ 332
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 77,FoundY-272+ 343
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 80,FoundY-272+ 352
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 80,FoundY-272+ 354
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 72,FoundY-272+ 362
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 66,FoundY-272+ 372
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 61,FoundY-272+ 378
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 58,FoundY-272+ 394
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 62,FoundY-272+ 407
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 71,FoundY-272+ 413
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 81,FoundY-272+ 417
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 86,FoundY-272+ 417
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 96,FoundY-272+ 417
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 107,FoundY-272+ 417
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 115,FoundY-272+ 417
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 121,FoundY-272+ 426
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 129,FoundY-272+ 438
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 131,FoundY-272+ 441
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 141,FoundY-272+ 451
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 158,FoundY-272+ 453
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 170,FoundY-272+ 446
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 173,FoundY-272+ 437
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 187,FoundY-272+ 307
 Sleep, 60
 Click
 Sleep, 60
 MouseMove,FoundX-44+ 232,FoundY-272+ 281
 Sleep, 70
 Click Down
 Sleep, 90
 MouseMove,FoundX-44+ 232,FoundY-272+ 463
 Sleep, 70
 MouseMove,FoundX-44+ 52,FoundY-272+ 465
 Sleep, 70
 MouseMove,FoundX-44+ 54,FoundY-272+ 282
 Sleep, 70
 MouseMove,FoundX-44+ 230,FoundY-272+ 282
 Sleep, 70
 Click Up
 Sleep, 90
 MouseMove,FoundX-44+ 212,FoundY-272+ 396
 Sleep, 70
 Click Down
 Sleep, 70
 MouseMove,FoundX-44+ 212,FoundY-272+ 450
 Sleep, 70
 Click Up
 Sleep, 70
 MouseMove,FoundX-44+ 190,FoundY-272+ 403
 Sleep, 70
 Click Down
 Sleep, 70
 MouseMove,FoundX-44+ 189,FoundY-272+ 453
 Sleep, 70
 Click Up
 Sleep, 70
 MouseMove,FoundX-44+ 110,FoundY-272+ 419
 Sleep, 70
 Click Down
 Sleep, 70
 MouseMove,FoundX-44+ 111,FoundY-272+ 450
 Sleep, 70
 Click Up
 Sleep, 70
 MouseMove,FoundX-44+ 83,FoundY-272+ 417
 Sleep, 70
 Click Down
 Sleep, 70
 MouseMove,FoundX-44+ 81,FoundY-272+ 450
 Sleep, 70
 Click Up
 Sleep, 70
 MouseMove,FoundX-44+ 193,FoundY-272+ 298
 Sleep, 70
 Click Down
 Sleep, 70
 MouseMove,FoundX-44+ 192,FoundY-272+ 329
 Sleep, 70
 Click Up
 Sleep, 70
 MouseMove,FoundX-44+ 217,FoundY-272+ 290
 Sleep, 70
 Click Down
 Sleep, 70
 MouseMove,FoundX-44+ 219,FoundY-272+ 339
 Sleep, 70
 Click Up
 Sleep, 70
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
  
tibia:  
 MouseMove,FoundX-44+ 190,FoundY-272+ 248
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 190,FoundY-272+ 256
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 45,FoundY-272+ 428
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 52,FoundY-272+ 440
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 63,FoundY-272+ 450
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 78,FoundY-272+ 450
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 86,FoundY-272+ 446
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 117,FoundY-272+ 418
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 124,FoundY-272+ 412
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 132,FoundY-272+ 407
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 139,FoundY-272+ 404
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 145,FoundY-272+ 400
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 152,FoundY-272+ 396
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 159,FoundY-272+ 392
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 168,FoundY-272+ 389
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 164,FoundY-272+ 390
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 385
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 184,FoundY-272+ 381
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 190,FoundY-272+ 379
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 198,FoundY-272+ 375
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 203,FoundY-272+ 374
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 220,FoundY-272+ 377
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 229,FoundY-272+ 372
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 365
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 242,FoundY-272+ 356
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 244,FoundY-272+ 343
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 93,FoundY-272+ 441
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 100,FoundY-272+ 435
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 106,FoundY-272+ 429
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 108,FoundY-272+ 426
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 110,FoundY-272+ 424
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 381
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 58,FoundY-272+ 378
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 69,FoundY-272+ 378
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 76,FoundY-272+ 378
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 82,FoundY-272+ 376
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 90,FoundY-272+ 372
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 100,FoundY-272+ 366
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 98,FoundY-272+ 368
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 108,FoundY-272+ 362
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 117,FoundY-272+ 356
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 126,FoundY-272+ 351
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 134,FoundY-272+ 346
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 142,FoundY-272+ 341
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 150,FoundY-272+ 336
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 156,FoundY-272+ 331
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 164,FoundY-272+ 327
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 169,FoundY-272+ 324
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 320
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 177,FoundY-272+ 317
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 183,FoundY-272+ 309
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 187,FoundY-272+ 302
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 191,FoundY-272+ 295
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 197,FoundY-272+ 288
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 208,FoundY-272+ 280
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 221,FoundY-272+ 279
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 233,FoundY-272+ 282
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 242,FoundY-272+ 291
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 236,FoundY-272+ 465
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 468
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 49,FoundY-272+ 456
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 237,FoundY-272+ 450
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 243,FoundY-272+ 376
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 100,FoundY-272+ 445
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 114,FoundY-272+ 455
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 405
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 241,FoundY-272+ 425
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 147,FoundY-272+ 468
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 134,FoundY-272+ 462
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 227,FoundY-272+ 413
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 193,FoundY-272+ 286
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 56,FoundY-272+ 377
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 55,FoundY-272+ 357
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 173,FoundY-272+ 277
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 145,FoundY-272+ 275
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 334
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 48,FoundY-272+ 312
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 122,FoundY-272+ 275
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 93,FoundY-272+ 278
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 49,FoundY-272+ 287
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 61,FoundY-272+ 277
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 73,FoundY-272+ 281
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 213,FoundY-272+ 256
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 298
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 242,FoundY-272+ 307
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 242,FoundY-272+ 318
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 330
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 240,FoundY-272+ 338
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 239,FoundY-272+ 349
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 239,FoundY-272+ 346
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 230,FoundY-272+ 254
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 233,FoundY-272+ 327
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 233,FoundY-272+ 328
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 327
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 417
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 46,FoundY-272+ 416
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 416
 Sleep, 45
 MouseMove,FoundX-44+ 44,FoundY-272+ 416
 Sleep, 45
 MouseMove,FoundX-44+ 44,FoundY-272+ 415
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 415
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 414
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 414
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 413
 Sleep, 45
 MouseMove,FoundX-44+ 39,FoundY-272+ 412
 Sleep, 45
 MouseMove,FoundX-44+ 39,FoundY-272+ 410
 Sleep, 45
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 49,FoundY-272+ 392
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 48,FoundY-272+ 392
 Sleep, 45
 MouseMove,FoundX-44+ 47,FoundY-272+ 392
 Sleep, 45
 MouseMove,FoundX-44+ 47,FoundY-272+ 393
 Sleep, 45
 MouseMove,FoundX-44+ 45,FoundY-272+ 393
 Sleep, 45
 MouseMove,FoundX-44+ 44,FoundY-272+ 394
 Sleep, 45
 MouseMove,FoundX-44+ 44,FoundY-272+ 395
 Sleep, 45
 MouseMove,FoundX-44+ 44,FoundY-272+ 396
 Sleep, 45
 MouseMove,FoundX-44+ 43,FoundY-272+ 397
 Sleep, 45
 MouseMove,FoundX-44+ 43,FoundY-272+ 398
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 398
 Sleep, 45
 MouseMove,FoundX-44+ 42,FoundY-272+ 399
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 400
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 401
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 402
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 403
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 404
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 405
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 406
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 407
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 408
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 409
 Sleep, 45
 MouseMove,FoundX-44+ 41,FoundY-272+ 410
 Sleep, 45
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 56,FoundY-272+ 430
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 56,FoundY-272+ 429
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 235,FoundY-272+ 327
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 232,FoundY-272+ 326
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 273
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 231,FoundY-272+ 327
 Sleep, 117
 Click
 Sleep, 135
 //Working
 MouseMove,FoundX+ 28,FoundY+ 117
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 36,FoundY+ 117
 Sleep, 105
 Click Up,
 Sleep, 105
 MouseMove,FoundX+ 49,FoundY+ 111
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 53,FoundY+ 109
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 65,FoundY+ 102
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 74,FoundY+ 96
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 97,FoundY+ 83
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 118,FoundY+ 69
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 136,FoundY+ 58
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 140,FoundY+ 54
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 144,FoundY+ 48
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 192,FoundY+ 35
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 193,FoundY+ 39
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 191,FoundY+ 51
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 190,FoundY+ 62
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 192,FoundY+ 35
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 171,FoundY+ 94
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 88,FoundY+ 123
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 69,FoundY+ 135
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 62,FoundY+ 141
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 51,FoundY+ 152
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 45,FoundY+ 158
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 26,FoundY+ 168
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 14,FoundY+ 159
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 12,FoundY+ 155
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 5,FoundY+ 145
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 0,FoundY+ 142
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 2,FoundY+ 123
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 129,FoundY+ 102
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
  
tooth:  
 MouseMove,FoundX-44+ 197,FoundY-272+ 258
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 194,FoundY-272+ 255
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 446
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 437
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 215,FoundY-272+ 426
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 212,FoundY-272+ 417
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 214,FoundY-272+ 423
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 210,FoundY-272+ 408
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 207,FoundY-272+ 403
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 205,FoundY-272+ 396
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 201,FoundY-272+ 386
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 198,FoundY-272+ 379
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 194,FoundY-272+ 370
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 190,FoundY-272+ 362
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 185,FoundY-272+ 354
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 180,FoundY-272+ 345
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 338
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 179,FoundY-272+ 344
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 170,FoundY-272+ 332
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 164,FoundY-272+ 324
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 159,FoundY-272+ 315
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 147,FoundY-272+ 305
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 136,FoundY-272+ 301
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 124,FoundY-272+ 300
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 113,FoundY-272+ 301
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 101,FoundY-272+ 305
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 94,FoundY-272+ 314
 Sleep, 117
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 90,FoundY-272+ 323
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 87,FoundY-272+ 331
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 86,FoundY-272+ 343
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 85,FoundY-272+ 349
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 85,FoundY-272+ 365
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 89,FoundY-272+ 373
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 95,FoundY-272+ 380
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 101,FoundY-272+ 387
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 107,FoundY-272+ 395
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 117,FoundY-272+ 402
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 123,FoundY-272+ 407
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 128,FoundY-272+ 410
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 136,FoundY-272+ 415
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 143,FoundY-272+ 420
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 150,FoundY-272+ 425
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 153,FoundY-272+ 427
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 161,FoundY-272+ 434
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 153,FoundY-272+ 427
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 164,FoundY-272+ 438
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 172,FoundY-272+ 444
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 176,FoundY-272+ 450
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 180,FoundY-272+ 451
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 186,FoundY-272+ 460
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 204,FoundY-272+ 464
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 180,FoundY-272+ 453
 Sleep, 117
 MouseMove,FoundX-44+ 237,FoundY-272+ 469
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 47,FoundY-272+ 469
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 51,FoundY-272+ 467
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 50,FoundY-272+ 281
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 77,FoundY-272+ 281
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 75,FoundY-272+ 466
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 96,FoundY-272+ 466
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 67,FoundY-272+ 281
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 46,FoundY-272+ 289
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 237,FoundY-272+ 277
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 230,FoundY-272+ 277
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 238,FoundY-272+ 465
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 221,FoundY-272+ 465
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 218,FoundY-272+ 280
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 206,FoundY-272+ 360
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 201,FoundY-272+ 347
 Sleep, 117
 MouseMove,FoundX-44+ 200,FoundY-272+ 341
 Sleep, 117
 MouseMove,FoundX-44+ 200,FoundY-272+ 331
 Sleep, 117
 MouseMove,FoundX-44+ 200,FoundY-272+ 323
 Sleep, 117
 MouseMove,FoundX-44+ 198,FoundY-272+ 316
 Sleep, 117
 MouseMove,FoundX-44+ 198,FoundY-272+ 311
 Sleep, 117
 MouseMove,FoundX-44+ 199,FoundY-272+ 302
 Sleep, 117
 MouseMove,FoundX-44+ 199,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 197,FoundY-272+ 296
 Sleep, 117
 MouseMove,FoundX-44+ 193,FoundY-272+ 296
 Sleep, 117
 MouseMove,FoundX-44+ 189,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 188,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 184,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 179,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 175,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 174,FoundY-272+ 297
 Sleep, 117
 MouseMove,FoundX-44+ 173,FoundY-272+ 296
 Sleep, 117
 MouseMove,FoundX-44+ 182,FoundY-272+ 312
 Sleep, 117
 MouseMove,FoundX-44+ 185,FoundY-272+ 317
 Sleep, 117
 MouseMove,FoundX-44+ 188,FoundY-272+ 322
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 468
 Sleep, 117
 Click Down
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 169,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 156,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 149,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 138,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 131,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 125,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 119,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 117,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 116,FoundY-272+ 468
 Sleep, 117
 MouseMove,FoundX-44+ 113,FoundY-272+ 467
 Sleep, 117
 MouseMove,FoundX-44+ 113,FoundY-272+ 461
 Sleep, 117
 MouseMove,FoundX-44+ 113,FoundY-272+ 450
 Sleep, 117
 MouseMove,FoundX-44+ 111,FoundY-272+ 441
 Sleep, 117
 MouseMove,FoundX-44+ 110,FoundY-272+ 436
 Sleep, 117
 MouseMove,FoundX-44+ 108,FoundY-272+ 430
 Sleep, 117
 MouseMove,FoundX-44+ 107,FoundY-272+ 426
 Sleep, 117
 MouseMove,FoundX-44+ 107,FoundY-272+ 421
 Sleep, 117
 MouseMove,FoundX-44+ 106,FoundY-272+ 419
 Sleep, 117
 MouseMove,FoundX-44+ 107,FoundY-272+ 418
 Sleep, 117
 MouseMove,FoundX-44+ 110,FoundY-272+ 423
 Sleep, 117
 MouseMove,FoundX-44+ 120,FoundY-272+ 433
 Sleep, 117
 MouseMove,FoundX-44+ 121,FoundY-272+ 436
 Sleep, 117
 MouseMove,FoundX-44+ 126,FoundY-272+ 437
 Sleep, 117
 MouseMove,FoundX-44+ 128,FoundY-272+ 438
 Sleep, 117
 MouseMove,FoundX-44+ 132,FoundY-272+ 441
 Sleep, 117
 MouseMove,FoundX-44+ 133,FoundY-272+ 441
 Sleep, 117
 MouseMove,FoundX-44+ 136,FoundY-272+ 441
 Sleep, 117
 MouseMove,FoundX-44+ 141,FoundY-272+ 441
 Sleep, 117
 MouseMove,FoundX-44+ 145,FoundY-272+ 442
 Sleep, 117
 MouseMove,FoundX-44+ 151,FoundY-272+ 442
 Sleep, 117
 MouseMove,FoundX-44+ 156,FoundY-272+ 443
 Sleep, 117
 MouseMove,FoundX-44+ 159,FoundY-272+ 443
 Sleep, 117
 MouseMove,FoundX-44+ 161,FoundY-272+ 443
 Sleep, 117
 Click Up
 Sleep, 135
 MouseMove,FoundX-44+ 230,FoundY-272+ 254
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 97,FoundY-272+ 352
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 108,FoundY-272+ 381
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 108,FoundY-272+ 379
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 108,FoundY-272+ 378
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 174,FoundY-272+ 355
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 191,FoundY-272+ 450
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 147,FoundY-272+ 317
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 201,FoundY-272+ 414
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 194,FoundY-272+ 395
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 173,FoundY-272+ 433
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 172,FoundY-272+ 431
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 182,FoundY-272+ 439
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX-44+ 192,FoundY-272+ 450
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove,FoundX+ 51,FoundY+ 87
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 53,FoundY+ 75
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 53,FoundY+ 67
 Sleep, 105
 Click Up,
 Sleep, 105
 MouseMove,FoundX+ 54,FoundY+ 60
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 77,FoundY+ 39
 Sleep, 105
 Click Down,
 Sleep, 135
 MouseMove,FoundX+ 84,FoundY+ 39
 Sleep, 105
 Click Up,
 Sleep, 105
 MouseMove,FoundX+ 96,FoundY+ 42
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 115,FoundY+ 63
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 139,FoundY+ 100
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 146,FoundY+ 115
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 151,FoundY+ 130
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 157,FoundY+ 145
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 159,FoundY+ 153
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 149,FoundY+ 178
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 130,FoundY+ 160
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 120,FoundY+ 150
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 115,FoundY+ 145
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 107,FoundY+ 140
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 102,FoundY+ 136
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 85,FoundY+ 125
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 92,FoundY+ 130
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 73,FoundY+ 117
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 57,FoundY+ 98
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 159,FoundY+ 180
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 152,FoundY+ 182
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 148,FoundY+ 177
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 145,FoundY+ 173
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 141,FoundY+ 169
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 138,FoundY+ 166
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 133,FoundY+ 162
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 132,FoundY+ 161
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 127,FoundY+ 157
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 123,FoundY+ 154
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 118,FoundY+ 148
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 112,FoundY+ 143
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 108,FoundY+ 140
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 106,FoundY+ 139
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 100,FoundY+ 135
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 96,FoundY+ 132
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 93,FoundY+ 130
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 91,FoundY+ 129
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 87,FoundY+ 126
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 82,FoundY+ 123
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 78,FoundY+ 120
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 76,FoundY+ 119
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 70,FoundY+ 115
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 67,FoundY+ 111
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 66,FoundY+ 109
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 65,FoundY+ 106
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 61,FoundY+ 103
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 55,FoundY+ 96
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 52,FoundY+ 92
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 52,FoundY+ 83
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 53,FoundY+ 81
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 55,FoundY+ 57
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 57,FoundY+ 52
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 58,FoundY+ 49
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 61,FoundY+ 44
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 65,FoundY+ 41
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 68,FoundY+ 40
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 94,FoundY+ 41
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 98,FoundY+ 43
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 100,FoundY+ 44
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 104,FoundY+ 47
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 107,FoundY+ 51
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 109,FoundY+ 54
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 110,FoundY+ 56
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 112,FoundY+ 59
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 123,FoundY+ 74
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 127,FoundY+ 79
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 128,FoundY+ 81
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 129,FoundY+ 83
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 131,FoundY+ 86
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 133,FoundY+ 89
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 135,FoundY+ 92
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 136,FoundY+ 94
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 138,FoundY+ 98
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 140,FoundY+ 102
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 142,FoundY+ 105
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 143,FoundY+ 107
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 149,FoundY+ 123
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 150,FoundY+ 126
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 152,FoundY+ 132
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 153,FoundY+ 135
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 155,FoundY+ 138
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 156,FoundY+ 141
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 160,FoundY+ 156
 Sleep, 105
 Click
 Sleep, 135
 MouseMove,FoundX+ 123,FoundY+ 153
 Sleep, 105
 Click
 Sleep, 135
 //Working
 MouseMove, FoundX+ 190,FoundY+ 250
 if TurnOn = 1
 GoTo, ScanLoop
 else
 Return
