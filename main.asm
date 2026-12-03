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
    flyingCol SDWORD FLY_START
	levelProgress DWORD 0
    retryMsg BYTE "[R] Play Again    [ESC] Exit Game", 0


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
	; ReadKey and Delay is from the book
	; check the current game state and call the correct procedure
	call ReadKey

	; check for the escape key to exit the game
	jz NoKey

	; check for the spacebar to jump
	cmp al, 27
	je QuitGame

    ; Check for crouching or jumping
    cmp ah, 50h
    je ToggleCrouch
    cmp al, ' '
    je TryJump
    cmp ah, 48h
    jne NoKey

    TryJump:
    cmp isJumping, 0

	; dont allow another jump
	jne NoKey

	; set the jump state and velocity
	mov isJumping, 1
	mov jumpVelocity, JUMP_FORCE
    mov isCrouching, 0
    INVOKE Beep, 440, 40
    jmp NoKey

ToggleCrouch:
    cmp isJumping, 1
    je NoKey
    xor isCrouching, 1

; when no key is pressed, continue the game
NoKey:
	; update the heros position with velocity and gravity
	call UpdatePlayer

	; update the world state
	call UpdateWorld

    ; Show the game-over screen when lives run out
    cmp lives, 0
    je GameOver

    ; Check level completion and advance if necessary
    call CheckLevelComplete
    cmp gameState, STATE_WIN
    jne DrawFrame
    call AdvanceLevel
    cmp gameState, STATE_WIN
    je GameVictory

DrawFrame:
    ; render the current frame
    call RenderFrame
	
	; Increase game speed as the level increases
    mov eax, currentLevel
    dec eax
    imul eax, 10
    mov ebx, 50
    sub ebx, eax
    mov eax, ebx
    call Delay

	; loop back to the game loop
	jmp GameLoop

GameVictory:
    INVOKE Beep, 523, 80
    INVOKE Beep, 659, 80
    INVOKE Beep, 784, 150
    call ShowVictory
    jmp EndPrompt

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