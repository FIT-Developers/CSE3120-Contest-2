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
END