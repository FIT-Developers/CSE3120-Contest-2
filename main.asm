; Super Pixel Run - 2D Console Platformer
; Authors: Michael Woodyard & Kelsey Hahn
; CSE3120 Contest 2


; main.asm
; handles the main game loop and state management

INCLUDE Irvine32.inc
INCLUDE game.inc

.data
	gameState     DWORD STATE_TITLE
	currentLevel  DWORD 1
	score         DWORD 0
    highScore     DWORD 0
	lives         DWORD 3

	playerRow     SDWORD FLOOR_ROW
	jumpVelocity  SDWORD 0

	isJumping     BYTE 0
    isCrouching   BYTE 0

	obstacleCol   SDWORD SCREEN_WIDTH
	coinCol       SDWORD SCREEN_WIDTH - 15
    coinRow       SDWORD FLOOR_ROW - 5
    flyingCol     SDWORD FLY_START
    walkerCol     SDWORD WALKER_START
	levelProgress DWORD 0
    retryMsg      BYTE "[R] Play Again    [ESC] Exit Game", 0


.code

main PROC
	call Clrscr

    call ShowTitleMenu
    cmp gameState, STATE_EXIT
    je QuitGame
    call Clrscr

    call ResetGame

; loop to handle game states
GameLoop:
    ; hold to crouch using key state
	mov isCrouching, 0
	cmp isJumping, 1
	je CheckKeys
	INVOKE GetAsyncKeyState, 28h
	test ax, 8000h
	jz CheckKeys
	mov isCrouching, 1

; emtpies the buffered keys so jump/exit doesnt lag
CheckKeys:
    call ReadKey
	jz NoKey

	cmp al, 27
	je QuitGame
	cmp al, ' '
	je TryJump
	cmp ah, 48h
	jne CheckKeys

TryJump:
	cmp isJumping, 0
	jne CheckKeys
	mov isJumping, 1
	mov jumpVelocity, JUMP_FORCE
	mov isCrouching, 0
	INVOKE Beep, 520, 15
	jmp CheckKeys

; when no key is pressed, continue the game
NoKey:
	; update the heros position with velocity and gravity
	call UpdatePlayer

	; update the world state
	call UpdateWorld

    ; Show the game-over screen when lives run out
    cmp lives, 0
    je GameOver

    ; check level completion and ask whether to continue or cash out
    call CheckLevelComplete
    cmp gameState, STATE_WIN
    je StageCleared

DrawFrame:
    ; render the current frame
    call RenderFrame
	
	; keep a steady, playable frame rate across all stages
    mov eax, 45
    call Delay

	; loop back to the game loop
	jmp GameLoop

StageCleared:
    INVOKE Beep, 523, 80
    INVOKE Beep, 659, 80
    INVOKE Beep, 784, 150
    call ShowVictory

ReadStageChoice:
    call ReadChar
    cmp al, 27
    je QuitGame
    or al, 20h
    cmp al, 's'
    je EndPrompt
    cmp al, 'c'
    jne ReadStageChoice
    call AdvanceLevel
    jmp GameLoop

GameOver:
    mov gameState, STATE_OVER
    INVOKE Beep, 330, 100
    INVOKE Beep, 262, 100
    INVOKE Beep, 196, 180
    call ShowGameOver
    jmp EndPrompt

EndPrompt:
    call Crlf
    call Crlf
    mov eax, lightGreen + (black * 16)
    call SetTextColor
    mov edx, OFFSET retryMsg
    call WriteString
    mov eax, lightGray + (black * 16)
    call SetTextColor

ReadChoice:
    call ReadChar
    cmp al, 27
    je QuitGame
    or al, 20h
    cmp al, 'r'
    jne ReadChoice
    call ResetGame
    call Clrscr
    jmp GameLoop
    
; quit the game if the escape key is pressed
QuitGame:

	exit
main ENDP
END main