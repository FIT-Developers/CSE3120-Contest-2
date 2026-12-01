; title_animation.asm
; Handles the 3D ASCII title screen, How-To-Play screen, and main menu

INCLUDE Irvine32.inc
INCLUDE game.inc

; win32 API for console audio (same prototype i used in contest 1)
Beep PROTO dwFreq: DWORD,
     dwDuration:   DWORD

.data
	; 3D ascii banner
	titleBanner BYTE " ========================================================================================", 0Dh, 0Ah
	            BYTE "   ____  _   _ ____  _____ ____    ____ _____  _______ _       ____  _   _ _   _         ", 0Dh, 0Ah
	            BYTE "  / ___|| | | |  _ \| ____|  _ \  |  _ \_ _\ \/ / ____| |     |  _ \| | | | \ | |        ", 0Dh, 0Ah
	            BYTE "  \___ \| | | | |_) |  _| | |_) | | |_) | | \  /|  _| | |     | |_) | | | |  \| |        ", 0Dh, 0Ah
	            BYTE "   ___) | |_| |  __/| |___|  _ <  |  __/| | /  \| |___| |___  |  _ <| |_| | |\  |        ", 0Dh, 0Ah
	            BYTE "  |____/ \___/|_|   |_____|_| \_\ |_|  |___/_/\_\_____|_____| |_| \_\\___/|_| \_|        ", 0Dh, 0Ah
	            BYTE " ========================================================================================", 0Dh, 0Ah, 0

	; selectable menu options for the main title screen
	menuOptions BYTE 0Dh, 0Ah
	            BYTE "                         [ 1 ]  START GAME", 0Dh, 0Ah
	            BYTE "                         [ 2 ]  HOW TO PLAY", 0Dh, 0Ah
	            BYTE "                         [ 3 ]  EXIT", 0Dh, 0Ah, 0Dh, 0Ah
	            BYTE "                     Select an option (1-3): ", 0

	; invalid menu choice message
	invalidMenu BYTE 0Dh, 0Ah, "                     Invalid choice! Press 1, 2, or 3.", 0


END