; game inc

; this file holds the main game logic and functions for the game

; Shared constants and global state declarations for Super Pixel Run

; -- Constants
FLOOR_ROW    EQU 20
PLAYER_COL   EQU 10
SCREEN_WIDTH EQU 70
GRAVITY      EQU 1
JUMP_FORCE   EQU -4
LEVEL_GOAL   EQU 5
TOTAL_LEVELS EQU 3
FLY_ROW      EQU FLOOR_ROW - 3
FLY_START    EQU SCREEN_WIDTH - 30
WALKER_START EQU SCREEN_WIDTH - 20

; -- win32 console audio
Beep PROTO dwFreq:DWORD, dwDuration:DWORD
GetAsyncKeyState PROTO vKey:DWORD

; -- Game states
STATE_TITLE EQU 0
STATE_MAP   EQU 1
STATE_PLAY  EQU 2
STATE_WIN   EQU 3
STATE_OVER  EQU 4
STATE_EXIT  EQU 5


; -- Global state variables
EXTERNDEF gameState:    DWORD,
		  currentLevel: DWORD,
		  score:        DWORD,
		  highScore:    DWORD,
		  lives:        DWORD

; -- Hero state variables
EXTERNDEF playerRow:    SDWORD,
          jumpVelocity: SDWORD,
          isJumping:    BYTE,
          isCrouching:  BYTE

; -- Collision state variables
EXTERNDEF obstacleCol:SDWORD,
          coinCol:SDWORD,
		  levelProgress:DWORD

; -- Flying enemy state variables
EXTERNDEF flyingCol:SDWORD

; -- Varying coin heights variables
EXTERNDEF obstacleCol:SDWORD,
          coinCol:SDWORD,
          coinRow:SDWORD,
          levelProgress:DWORD


; -- Functions
; rendering and game loop functions
RenderFrame PROTO

; draw the player
DrawPlayer PROTO

; update functions
UpdatePlayer PROTO

; update the world state (obstacles/coins/level progression)
UpdateWorld PROTO

; show the main title menu
ShowTitleMenu PROTO

; Initialize the current level
InitLevel PROTO

CheckLevelComplete PROTO
AdvanceLevel PROTO

; show the stage banner
ShowStageBanner PROTO

ShowGameOver PROTO
ShowVictory PROTO
ResetGame PROTO