; game inc

; this file holds the main game logic and functions for the game

; Shared constants and global state declarations for Super Pixel Run

; -- Constants
GROUND_Y EQU 20
HERO_X EQU 10
SCREEN_W EQU 70

; -- Game states
STATE_TITLE EQU 0
STATE_MAP EQU 1
STATE_PLAY EQU 2
STATE_WIN EQU 3
STATE_OVER EQU 4

; -- Global state variables
EXTERNDEF gameState:DWORD, currentLevel:DWORD, score:DWORD, lives:DWORD

; -- Hero state variables
EXTERNDEF heroY:SDWORD, heroVelY:SDWORD, isJumping:BYTE

; -- Functions
; rendering and game loop functions
RenderFrame PROTO

; update functions
UpdatePlayer PROTO