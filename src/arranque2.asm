; ==========================================================================
; Rune Master III - arranque del disco 2 (disco 2, sector 000, se ejecuta en C000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c000


; ----------------------------------------------------------------------
; DATOS el_nombre_del_disco_r32_y_lo: El nombre del disco, «r32», y lo que el
;   DOS espera en el primer sector: 720 KB, 9 sectores por pista, dos caras
;   0xc000..0xc01e  (30 bytes)
DATA_el_nombre_del_disco_r32_y_lo:
	defb 0ebh,0feh,090h,072h,033h,032h,020h,020h,020h,020h,020h,000h,002h,002h,001h,000h	; c000  ...r32     .....
	defb 002h,070h,000h,0a0h,005h,0f9h,003h,000h,009h,000h,002h,000h,000h,000h	; c010  .p............

; ======================================================================
; CODIGO 0xc01e..0xc099  (123 bytes)
; ======================================================================


arranca:		; El DOS lo carga en C000 y entra aqui dos veces: la primera, sin acarreo, se va
	ret nc			;c01e
	ld (0c0deh),hl		;c01f
	ld (0c0e7h),de		;c022   ; donde guarda el DOS la direccion de los errores de disco
	ld (0c09ch),de		;c026
	ld (hl),099h		;c02a   ; los errores, a C09B
	inc hl			;c02c
	ld (hl),0c0h		;c02d
L_C02F:
	ld sp,(0f674h)		;c02f   ; la pila que deja el DOS
	ld c,00dh		;c033   ; funcion 0D: olvida lo leido
	call 0f37dh		;c035   ; el DOS: funcion C
	ld e,000h		;c038
	ld c,01bh		;c03a   ; funcion 1B: como es el disco
	call 0f37dh		;c03c   ; el DOS: funcion C
	ld de,0c100h		;c03f
	ld c,01ah		;c042   ; funcion 1A: donde se lee
	call 0f37dh		;c044   ; el DOS: funcion C
	ld c,019h		;c047   ; funcion 19: que unidad es
	call 0f37dh		;c049   ; el DOS: funcion C
	ld l,a			;c04c
	ld h,003h		;c04d
	ld de,00003h		;c04f
	ld c,02fh		;c052   ; funcion 2F: lee sectores
	call 0f37dh		;c054   ; el DOS: funcion C
	ld a,0ffh		;c057   ; que busque la RAM
	ld (0c0d0h),a		;c059
	scf			;c05c
	ld hl,0c09bh		;c05d   ; a donde ir si falla la lectura
	call 0c100h		;c060   ; pone el aviso de errores
	call apaga_el_barrido		;c063   ; sin interrupcion de cuadro
	ld hl,00008h		;c066   ; sector 8
	ld de,0c800h		;c069   ; la biblioteca, a C800
	ld b,005h		;c06c   ; cinco sectores
	xor a			;c06e
	call 0c103h		;c06f   ; la unidad de ahora
	ld hl,00320h		;c072   ; sector 320
	ld de,04000h		;c075
	ld bc,004ffh		;c078
	xor a			;c07b
	call 0c109h		;c07c   ; lee sectores en la ranura que diga C
	xor a			;c07f
	call 0c100h		;c080   ; pone o quita el aviso de errores del disco
	jp 04000h		;c083
apaga_el_barrido:
	ld a,(0f3e0h)		;c086   ; copia del registro 1 del VDP
	and 0dfh		;c089   ; bit 5: la interrupcion de cuadro
	di			;c08b
	ld bc,(00007h)		;c08c   ; puerto de escritura del VDP
	inc c			;c090
	out (c),a		;c091
	ld a,081h		;c093   ; registro 1
	out (c),a		;c095
	ei			;c097
	ret			;c098

; ----------------------------------------------------------------------
; DATOS la_direccion_que_se_le_da_al: La direccion que se le da al DOS para
;   los errores: C09B
;   0xc099..0xc09b  (2 bytes)
DATA_la_direccion_que_se_le_da_al:
	defb 09bh,0c0h	; c099

; ======================================================================
; CODIGO 0xc09b..0xc0cb  (48 bytes)
; ======================================================================


error_de_disco:		; Escribe el numero del error, espera una tecla y vuelve a empezar
	call 00000h		;c09b   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | aqui el DOS pone la direccion de su rutina de errores
	ld a,c			;c09e
	ld hl,0c0d6h		;c09f   ; el numero, dentro del texto
	call numero_en_hexadecimal		;c0a2
	ld de,0c0cbh		;c0a5   ; «boot error», y que se meta el disco y se apriete una tecla
	ld c,009h		;c0a8   ; funcion 09: escribe un texto
	call 0f37dh		;c0aa   ; el DOS: funcion C
	ld c,007h		;c0ad   ; funcion 07: espera una tecla
	call 0f37dh		;c0af   ; el DOS: funcion C
	jp L_C02F		;c0b2
numero_en_hexadecimal:
	push af			;c0b5
	rrca			;c0b6   ; los cuatro bits de arriba
	rrca			;c0b7
	rrca			;c0b8
	rrca			;c0b9
	call una_cifra		;c0ba
	pop af			;c0bd   ; y los de abajo
una_cifra:
	and 00fh		;c0be
	cp 00ah		;c0c0
	jr c,L_C0C6		;c0c2
	add a,007h		;c0c4   ; de la A a la F
L_C0C6:
	add a,030h		;c0c6   ; la letra
	ld (hl),a			;c0c8
	inc hl			;c0c9
	ret			;c0ca

; ----------------------------------------------------------------------
; DATOS boot_error_y_que_se_meta_el: «boot error», y que se meta el disco y se
;   apriete una tecla
;   0xc0cb..0xc0f5  (42 bytes)
DATA_boot_error_y_que_se_meta_el:
	defb 062h,06fh,06fh,074h,020h,065h,072h,072h,06fh,072h,020h,020h,020h,00dh,00ah,073h	; c0cb  boot error   ..s
	defb 065h,074h,020h,064h,069h,073h,06bh,020h,026h,020h,068h,069h,074h,020h,061h,06eh	; c0db  et disk & hit an
	defb 079h,020h,06bh,065h,079h,00dh,00ah,024h,024h,079h	; c0eb  y key..$$y

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_el: Lo que habia en la memoria: el resto de
;   un sector de arranque para un 8086. Nadie lo lee
;   0xc0f5..0xc200  (267 bytes)
DATA_lo_que_habia_en_la_memoria_el:
	defb 00dh,00ah,024h,00bh,0d2h,074h,001h,040h,08bh,0c8h,0b8h,020h,000h,0f7h,026h,011h	; c0f5  ..$..t.@... ..&.
	defb 000h,0f7h,036h,00bh,000h,05ah,003h,0d0h,02bh,0edh,0e8h,005h,000h,0eah,000h,000h	; c105  ..6..Z..+.......
	defb 060h,000h,08bh,0f9h,08bh,0f2h,00bh,0ffh,075h,001h,0c3h,0a1h,01ah,000h,0f7h,026h	; c115  `.......u......&
	defb 018h,000h,08bh,0c8h,08bh,0c6h,02bh,0d2h,0f7h,0f1h,08ah,0c8h,08bh,0c2h,02bh,0d2h	; c125  ......+.......+.
	defb 0f7h,036h,018h,000h,08bh,0dah,003h,0dfh,03bh,01eh,018h,000h,08bh,0dfh,076h,006h	; c135  .6......;.....v.
	defb 08bh,01eh,018h,000h,02bh,0dah,042h,08ah,0f0h,02bh,0fbh,003h,0f3h,0a1h,00bh,000h	; c145  ....+.B..+......
	defb 052h,0f7h,0e3h,05ah,08bh,0d8h,0a1h,00bh,000h,0b5h,000h,03dh,080h,000h,074h,006h	; c155  R..Z.......=..t.
	defb 0d1h,0e8h,0feh,0c5h,0ebh,0f5h,006h,0b8h,000h,000h,08eh,0c0h,026h,0a0h,084h,005h	; c165  ............&...
	defb 007h,056h,0beh,008h,000h,0b4h,056h,0cdh,01bh,073h,04bh,080h,0fch,020h,075h,039h	; c175  .V....V..sK.. u9
	defb 006h,055h,0bdh,000h,01dh,08eh,0c5h,02bh,0edh,0b4h,056h,0cdh,01bh,05dh,007h,072h	; c185  .U.....+..V..].r
	defb 028h,006h,01eh,056h,057h,0beh,000h,01dh,08eh,0deh,02bh,0f6h,08ch,0c0h,08bh,0fdh	; c195  (..VW.....+.....
	defb 0b1h,004h,0d3h,0efh,003h,0c7h,08eh,0c0h,08bh,0fdh,083h,0e7h,00fh,08bh,0cbh,0d1h	; c1a5  ................
	defb 0e9h,0f3h,0a5h,05fh,05eh,01fh,007h,0ebh,00dh,0b4h,007h,0cdh,01bh,04eh,075h,0b5h	; c1b5  ..._^........Nu.
	defb 0beh,076h,000h,0e9h,079h,0feh,05eh,003h,0ebh,077h,007h,08ch,0c0h,005h,000h,010h	; c1c5  .v..y.^..w......
	defb 08eh,0c0h,0e9h,041h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1d5  ...A............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1e5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; c1f5  ...........
