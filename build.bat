@echo off
ml /c /coff /Zi /IC:\Irvine main.asm game.asm levels.asm renderer.asm title_animation.asm player_animation.asm
if errorlevel 1 exit /b 1
link /SUBSYSTEM:CONSOLE /DEBUG /LIBPATH:C:\Irvine Irvine32.lib Kernel32.lib User32.lib main.obj game.obj levels.obj renderer.obj title_animation.obj player_animation.obj