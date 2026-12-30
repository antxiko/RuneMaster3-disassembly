; ==========================================================================
; Rune Master III - si se arranca con el disco 3 (disco 3, sector 320, se ejecuta en 4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x4115  (277 bytes)
; ======================================================================


empieza:		; Lo carga el titulo con la partida ya puesta en D000
	ld a,0ffh		;4000   ; todavia no se puede llamar a la musica
	ld (0cf37h),a		;4002   ; la musica que suena
	call 0c800h		;4005   ; quita la interrupcion de cuadro en R#1
	ld sp,0d800h		;4008   ; la pila, en D800
	ld a,0c3h		;400b   ; un `jp`
	ld (0fd9ah),a		;400d   ; FD9A: el gancho de la interrupcion mientras esta la BIOS
	ld hl,04132h		;4010
	ld (0fd9bh),hl		;4013   ; a donde salta el gancho
	ld hl,(00006h)		;4016   ; el puerto del VDP: hay que copiarlo antes de quitar la BIOS
	ld (0cfaeh),hl		;4019   ; el sector que se lee
	call 0c85dh		;401c   ; la RAM en la pagina 0: la musica vive en 0100
	ld hl,(0cfaeh)		;401f   ; el sector que se lee
	ld (00006h),hl		;4022
	ld a,0c3h		;4025   ; y la interrupcion, en 0038, sin pasar por la BIOS
	ld (00038h),a		;4027
	ld hl,04121h		;402a   ; «Vacio»
	ld (00039h),hl		;402d
	call prepara		;4030   ; los chips que ha encontrado
	ld hl,0d000h		;4033   ; las fichas de las estrellas, a cero
	ld de,0d001h		;4036   ; la memoria de trabajo, a cero
	ld bc,000ffh		;4039
	ld (hl),000h		;403c
	ldir		;403e
	ld a,r		;4040   ; el registro del refresco, que nunca vale lo mismo
	ld b,a			;4042
baraja:		; Tantos numeros al azar como diga R
	push bc			;4043
	call 0c84eh		;4044   ; un numero al azar de 0 a 255, en A
	pop bc			;4047   ; cuanto mas alto R, mas vueltas da al azar
	djnz baraja		;4048
	call prepara_las_estrellas		;404a   ; dieciseis estrellas
	call 0c803h		;404d   ; la vuelve a poner
	call con_sprites		;4050
	ld a,002h		;4053   ; el cursor, en el primer sonido
	ld (04115h),a		;4055   ; el sonido senalado
	xor a			;4058
	ld (0cf37h),a		;4059   ; la musica que suena
	ld a,(041e0h)		;405c   ; 1: hay prueba de sonido
	or a			;405f
	jr z,bucle		;4060
	call pinta_el_cursor		;4062
	ld a,007h		;4065   ; la musica 7
	call 00fc3h		;4067   ; toca lo que diga A
bucle:
	ld hl,04294h		;406a   ; los colores suben poco a poco
	call prepara_el_fundido		;406d
cada_vuelta:
	call espera_un_cuadro		;4070   ; las estrellas
	ld a,(0cf4fh)		;4073   ; cambios que faltan del fundido
	or a			;4076   ; el fundido, si queda
	call nz,fundido_de_fondo		;4077   ; solo si queda fundido por hacer
	call mueve_las_estrellas		;407a   ; las estrellas
	ld a,(041e0h)		;407d   ; sin la prueba de sonido, solo el aviso
	or a			;4080
	jp z,cada_vuelta		;4081
	call mueve_el_cursor		;4084   ; arriba y abajo mueven el cursor
	ld a,(0cf49h)		;4087   ; la barra: toca
	bit 4,a		;408a   ; la barra
	jp nz,toca_el_elegido		;408c
	bit 5,a		;408f   ; SHIFT: calla
	jp nz,calla		;4091
	jp cada_vuelta		;4094
toca_el_elegido:
	call 00f87h		;4097   ; calla
	ld a,(04115h)		;409a   ; el del cursor: el primero es el 1
	dec a			;409d
	call 00fc3h		;409e   ; toca lo que diga A
	jp cada_vuelta		;40a1   ; y a esperar otra tecla
calla:
	call 00f87h		;40a4   ; calla
	jp cada_vuelta		;40a7
mueve_el_cursor:
	ld hl,04115h		;40aa   ; el sonido senalado
	ld a,(0cf49h)		;40ad   ; lo que se acaba de apretar
	bit 0,a		;40b0   ; arriba
	jr nz,sube		;40b2
	bit 1,a		;40b4   ; abajo
	jr nz,baja		;40b6
	ret			;40b8
sube:
	ld a,(hl)			;40b9
	cp 002h		;40ba   ; el 2 es el primero
	jr z,al_ultimo		;40bc
	dec (hl)			;40be   ; el anterior de la lista
	inc hl			;40bf
	ld (hl),a			;40c0
	jp borra_y_pinta_el_cursor		;40c1
al_ultimo:
	ld (hl),010h		;40c4   ; debajo del ultimo no hay nada: vuelve
	inc hl			;40c6
	ld (hl),a			;40c7
	jp borra_y_pinta_el_cursor		;40c8
baja:
	ld a,(hl)			;40cb
	cp 010h		;40cc   ; el 16 (dec.) es el ultimo
	jr z,al_primero		;40ce
	inc (hl)			;40d0   ; el siguiente
	inc hl			;40d1
	ld (hl),a			;40d2
	jp borra_y_pinta_el_cursor		;40d3
al_primero:
	ld (hl),002h		;40d6
	inc hl			;40d8
	ld (hl),a			;40d9
	jp borra_y_pinta_el_cursor		;40da
borra_y_pinta_el_cursor:
	ld a,(04116h)		;40dd   ; el que lo estaba
	add a,a			;40e0
	ld e,a			;40e1
	ld d,000h		;40e2
	ld hl,042b5h		;40e4   ; donde va cada rotulo
	add hl,de			;40e7
	ld a,(hl)			;40e8
	sub 00ch		;40e9   ; 12 puntos a la izquierda del rotulo
	ld (043e9h),a		;40eb   ; su columna
	inc hl			;40ee
	ld a,(hl)			;40ef
	ld (043ebh),a		;40f0   ; su linea
	ld hl,043e5h		;40f3   ; el cursor anterior, borrado
	call 0c806h		;40f6   ; da al VDP la orden de 15 bytes de HL
pinta_el_cursor:
	ld a,(04115h)		;40f9   ; el sonido senalado
	add a,a			;40fc
	ld e,a			;40fd
	ld d,000h		;40fe
	ld hl,042b5h		;4100   ; donde va cada rotulo
	add hl,de			;4103
	ld a,(hl)			;4104
	sub 00ch		;4105   ; 12 puntos a la izquierda del rotulo
	ld (043dah),a		;4107
	inc hl			;410a
	ld a,(hl)			;410b
	ld (043dch),a		;410c
	ld hl,043d6h		;410f   ; el cursor anterior, borrado
	jp 0c806h		;4112   ; el cursor, en su sitio

; ----------------------------------------------------------------------
; DATOS el_sonido_senalado: El sonido senalado
;   0x4115..0x4116  (1 bytes)
DATA_el_sonido_senalado:
	defb 000h	; 4115

; ----------------------------------------------------------------------
; DATOS el_que_lo_estaba: El que lo estaba
;   0x4116..0x4117  (1 bytes)
DATA_el_que_lo_estaba:
	defb 000h	; 4116

; ======================================================================
; CODIGO 0x4117..0x41e0  (201 bytes)
; ======================================================================


espera_un_cuadro:
	ld hl,0cf54h		;4117   ; la interrupcion la pone a 0
	ld (hl),001h		;411a
L_411C:
	ld a,(hl)			;411c   ; la interrupcion lo pone a 0
	or a			;411d
	jr nz,L_411C		;411e
	ret			;4120
interrupcion:
	di			;4121   ; guarda todos los registros
	push hl			;4122
	push de			;4123
	push bc			;4124
	push af			;4125
	exx			;4126
	ex af,af'			;4127
	push hl			;4128
	push de			;4129
	push bc			;412a   ; tambien los registros de reserva
	push af			;412b   ; los de indice tambien
	push iy		;412c
	push ix		;412e
	jr cada_cuadro		;4130
interrupcion_con_la_bios:		; La llama el gancho FD9A
	pop hl			;4132   ; la direccion de vuelta a la BIOS sobra
	di			;4133
cada_cuadro:
	ld bc,(00006h)		;4134   ; puerto de lectura del VDP
	inc c			;4138   ; el estado 0: quita el aviso
	in a,(c)		;4139
	ld hl,0cf53h		;413b   ; las cuentas de los cuadros
	inc (hl)			;413e
	ld a,(046b7h)		;413f   ; las estrellas
	or a			;4142
	call nz,pinta_las_estrellas		;4143
	ld a,(0cf4dh)		;4146   ; si hay colores nuevos
	or a			;4149   ; solo si han cambiado
	call nz,0c836h		;414a   ; pasa al VDP los colores de D670
	call 0c82ah		;414d   ; los mandos
	ld a,(00000h)		;4150   ; si en 0000 no esta la BIOS
	cp 0f3h		;4153
	jr z,fin_del_cuadro		;4155
	ld a,(0cf37h)		;4157   ; mientras el programa de sonido no este en su sitio, no
	cp 0ffh		;415a
	call nz,00100h		;415c   ; un cuadro de musica
fin_del_cuadro:
	xor a			;415f   ; ya ha pasado el cuadro
	ld (0cf54h),a		;4160   ; la interrupcion la pone a 0
	pop ix		;4163   ; los devuelve, en el orden contrario
	pop iy		;4165
	pop af			;4167   ; y los devuelve en el orden contrario
	pop bc			;4168
	pop de			;4169   ; los de reserva
	pop hl			;416a
	ex af,af'			;416b
	exx			;416c   ; los de reserva
	pop af			;416d   ; los de reserva
	pop bc			;416e
	pop de			;416f
	pop hl			;4170
	ei			;4171
	ret			;4172
prepara:
	call sin_sprites		;4173
	call prepara_el_vdp		;4176
	ld hl,043c7h		;4179   ; la orden que borra la pantalla
	call 0c806h		;417c   ; da al VDP la orden de 15 bytes de HL
	ld hl,04274h		;417f
	call 0c833h		;4182   ; pone de golpe los 32 bytes de colores de HL
	ld hl,00030h		;4185   ; las letras
	ld b,00ah		;4188   ; 10 sectores
	call 0c80ch		;418a   ; B sectores desde el HL, a 8000
	ld hl,08000h		;418d   ; las letras van a la linea 192 de la primera pagina
	ld de,06000h		;4190
	call 0c821h		;4193   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,00328h		;4196   ; el programa de sonido
	ld b,01ah		;4199   ; 26 sectores
	call 0c80ch		;419b   ; B sectores desde el HL, a 8000
	call 0c860h		;419e   ; vuelve a poner la BIOS
	call que_chips_hay		;41a1   ; que chips hay
	push af			;41a4
	call 0c85dh		;41a5   ; pone la RAM donde esta la BIOS
	ld hl,08000h		;41a8   ; encima de donde estaba la BIOS
	ld de,00100h		;41ab
	ld bc,03400h		;41ae
	ldir		;41b1   ; 13312 bytes
	pop af			;41b3
	call 00eb7h		;41b4   ; los chips que ha encontrado
	ld hl,0441ch		;41b7   ; el dibujo de las estrellas
	ld de,0f000h		;41ba
	ld bc,00040h		;41bd
	call 0c815h		;41c0   ; igual, a la segunda mitad (10000 en adelante)
	ld de,0445ch		;41c3   ; cuatro sprites con sus colores
	ld b,004h		;41c6
	call colores_de_las_estrellas		;41c8
	ld e,050h		;41cb   ; «Esto es el disco 3»
	ld d,040h		;41cd
	ld hl,043b9h		;41cf   ; «Esto es el disco 3»
	call 0c854h		;41d2   ; escribe el texto de HL en la columna E y la linea D
	ld e,028h		;41d5   ; «Mete el disco 1 y reinicia». Aqui no se mira la S: sin prueba de sonido
	ld d,050h		;41d7
	ld hl,043a1h		;41d9   ; «Mete el disco 1 y reinicia»
	call 0c854h		;41dc   ; escribe el texto de HL en la columna E y la linea D
	ret			;41df

; ----------------------------------------------------------------------
; DATOS 1_hay_prueba_de_sonido: 1: hay prueba de sonido
;   0x41e0..0x41e1  (1 bytes)
DATA_41E0:
	defb 000h	; 41e0

; ======================================================================
; CODIGO 0x41e1..0x4263  (130 bytes)
; ======================================================================


prepara_el_vdp:
	di			;41e1
	ld bc,(00007h)		;41e2   ; puerto de escritura del VDP
	inc c			;41e6
	ld a,006h		;41e7
	ld (0f3dfh),a		;41e9   ; R#0: SCREEN 5
	out (c),a		;41ec
	ld a,080h		;41ee   ; registro 0: modo de pantalla
	out (c),a		;41f0
	ld a,002h		;41f2
	ld (0f3e0h),a		;41f4   ; R#1: apagada
	out (c),a		;41f7
	ld a,081h		;41f9   ; registro 1: pantalla e interrupcion
	out (c),a		;41fb
	ld a,(0ffe7h)		;41fd   ; copia del registro 8 del VDP
	and 018h		;4200   ; R#8: sin sprites
	or 002h		;4202
	ld (0ffe7h),a		;4204   ; copia del registro 8 del VDP
	out (c),a		;4207
	ld a,088h		;4209   ; registro 8: sprites
	out (c),a		;420b
	ld a,(0ffe8h)		;420d   ; copia del registro 9 del VDP
	and 077h		;4210   ; R#9: 192 lineas, a 60 Hz
	ld (0ffe8h),a		;4212   ; copia del registro 9 del VDP
	out (c),a		;4215
	ld a,089h		;4217   ; registro 9: lineas y cuadros por segundo
	out (c),a		;4219
	ld hl,04263h		;421b   ; los registros 16 a 23 y 1 a 7
	ld b,(hl)			;421e   ; el primer byte dice por que puerto
	inc hl			;421f
	otir		;4220
	ei			;4222
	ret			;4223
enciende_la_pantalla:
	ld a,(0f3e0h)		;4224   ; copia del registro 1 del VDP
	or 040h		;4227   ; enciende
	jr escribe_r1		;4229
apaga_la_pantalla:
	ld a,(0f3e0h)		;422b   ; copia del registro 1 del VDP
	and 0bfh		;422e   ; apaga
	jr escribe_r1		;4230
con_sprites:
	call enciende_la_pantalla		;4232
	jp activa_los_sprites		;4235
sin_sprites:
	call apaga_la_pantalla		;4238
	jp quita_los_sprites		;423b
escribe_r1:
	ld e,081h		;423e   ; registro 1
	ld (0f3e0h),a		;4240   ; copia del registro 1 del VDP
escribe_el_registro:
	di			;4243
	ld bc,(00007h)		;4244   ; puerto de escritura del VDP
	inc c			;4248
	out (c),a		;4249
	out (c),e		;424b
	ei			;424d
	ret			;424e
activa_los_sprites:
	ld a,(0ffe7h)		;424f   ; copia del registro 8 del VDP
	and 0fdh		;4252
	jr escribe_r8		;4254
quita_los_sprites:
	ld a,(0ffe7h)		;4256   ; copia del registro 8 del VDP
	or 002h		;4259
escribe_r8:
	ld (0ffe7h),a		;425b   ; copia del registro 8 del VDP
	ld e,088h		;425e
	jp escribe_el_registro		;4260

; ----------------------------------------------------------------------
; DATOS los_registros_16_a_23_y_1: Los registros 16 a 23 y 1 a 7
;   0x4263..0x4294  (49 bytes)
DATA_los_registros_16_a_23_y_1:
	defb 010h,01fh,082h,0f7h,085h,003h,08bh,03eh,086h,000h,087h,000h,097h,0e5h,093h,000h	; 4263  .......>........
	defb 0aeh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4273  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4283  ................
	defb 000h	; 4293

; ----------------------------------------------------------------------
; DATOS los_colores: Los colores
;   0x4294..0x42b5  (33 bytes)
DATA_los_colores:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h,070h,005h	; 4294  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 42a4  q.p. .Q.r.3.U.w.
	defb 000h	; 42b4

; ----------------------------------------------------------------------
; DATOS donde_va_cada_rotulo: Donde va cada rotulo
;   0x42b5..0x43a1  (236 bytes)
DATA_donde_va_cada_rotulo:
	defb 04ch,000h,058h,008h,060h,018h,05ch,022h,068h,02ch,064h,036h,060h,040h,06ch,04ah	; 42b5  L.X.`.\"h,d6`@lJ
	defb 06ch,054h,070h,05eh,06ch,068h,064h,072h,068h,07ch,054h,086h,054h,090h,06ch,09ah	; 42c5  lTp^lhdrh|T.T.l.
	defb 06ch,0a4h,0f9h,042h,007h,043h,012h,043h,01bh,043h,026h,043h,02dh,043h,035h,043h	; 42d5  l..B.C.C.C&C-C5C
	defb 03fh,043h,046h,043h,04ch,043h,052h,043h,058h,043h,061h,043h,068h,043h,078h,043h	; 42e5  ?CFCLCRCXCaChCxC
	defb 086h,043h,08dh,043h,052h,055h,04eh,045h,020h,04dh,041h,053h,054h,045h,052h,020h	; 42f5  .C.CRUNE MASTER 
	defb 033h,0ffh,053h,04fh,055h,04eh,044h,020h,054h,045h,053h,054h,0ffh,0c0h,0b2h,0c4h	; 4305  3.SOUND TEST....
	defb 0d9h,0e9h,097h,08eh,098h,0ffh,0cch,0dfh,0dah,0b2h,0d4h,0b0h,09eh,0fdh,0e0h,098h	; 4315  ................
	defb 0ffh,0d2h,0b2h,0ddh,042h,047h,04dh,0ffh,09eh,0fdh,0e4h,093h,042h,047h,04dh,0ffh	; 4325  ....BGM.....BGM.
	defb 0e1h,08dh,093h,0ceh,0deh,0bdh,042h,047h,04dh,0ffh,0ceh,0deh,0bdh,042h,047h,04dh	; 4335  ......BGM....BGM
	defb 0ffh,0f4h,08fh,0e0h,087h,021h,0ffh,097h,0deh,08eh,094h,021h,0ffh,0f1h,0f7h,0e9h	; 4345  .....!.....!....
	defb 0e5h,096h,0ffh,09ch,0fdh,0e3h,0deh,09ch,0efh,08fh,0e0h,0ffh,0bbh,0d9h,0e9h,0c3h	; 4355  ................
	defb 0b0h,0cfh,0ffh,0b4h,0ddh,0c3h,0deh,0a8h,0ddh,0b8h,0deh,028h,0cah,0deh,0afh,0c4h	; 4365  ...........(....
	defb 0deh,029h,0ffh,0b4h,0ddh,0c3h,0deh,0a8h,0ddh,0b8h,0deh,028h,0b8h,0d8h,0b1h,029h	; 4375  .).........(...)
	defb 0ffh,0e0h,0e9h,0f0h,09ah,0deh,0e4h,0ffh,096h,099h,0e6h,096h,0e2h,0ffh,09ah,0fah	; 4385  ................
	defb 0eah,020h,044h,049h,053h,04bh,032h,0e3h,0deh,09dh,0a1h,0ffh	; 4395  . DISK2.....

; ----------------------------------------------------------------------
; DATOS mete_el_disco_1_y_reinicia: «Mete el disco 1 y reinicia»
;   0x43a1..0x43b9  (24 bytes)
DATA_mete_el_disco_1_y_reinicia:
	defb 044h,049h,053h,04bh,031h,086h,020h,092h,0fah,0e3h,020h,0d8h,0beh,0afh,0c4h,09ch	; 43a1  DISK1. ... .....
	defb 0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh	; 43b1  ........

; ----------------------------------------------------------------------
; DATOS esto_es_el_disco_3: «Esto es el disco 3»
;   0x43b9..0x43c7  (14 bytes)
DATA_esto_es_el_disco_3:
	defb 09ah,0fah,0eah,020h,044h,049h,053h,04bh,033h,0e3h,0deh,09dh,0a1h,0ffh	; 43b9  ... DISK3.....

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_pantalla: La orden que borra la pantalla
;   0x43c7..0x43d6  (15 bytes)
DATA_la_orden_que_borra_la_pantalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,001h,000h,000h,0c0h	; 43c7  ...............

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_cursor: La orden que pinta el cursor
;   0x43d6..0x43e5  (15 bytes)
DATA_la_orden_que_pinta_el_cursor:
	defb 020h,000h,0c0h,000h,000h,000h,000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 43d6   ..............

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_el_cursor: La orden que borra el cursor
;   0x43e5..0x43e9  (4 bytes)
DATA_la_orden_que_borra_el_cursor:
	defb 000h,000h,000h,000h	; 43e5

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x43e9..0x43eb  (2 bytes)
DATA_su_columna:
	defb 000h,000h	; 43e9

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x43eb..0x43f4  (9 bytes)
DATA_su_linea:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0c0h	; 43eb  .........

; ======================================================================
; CODIGO 0x43f4..0x4418  (36 bytes)
; ======================================================================


colores_de_las_estrellas:
	ld hl,0f800h		;43f4   ; la tabla de colores de los sprites
	ld (04418h),hl		;43f7   ; por que sprite va
	ld (0441ah),de		;43fa   ; de donde salen los colores
un_juego_de_colores:
	push bc			;43fe
	ld hl,(0441ah)		;43ff   ; de donde salen los colores
	ld de,(04418h)		;4402   ; por que sprite va
	ld bc,00040h		;4406   ; 64 bytes
	call 0c815h		;4409   ; igual, a la segunda mitad (10000 en adelante)
	ld a,(04418h)		;440c   ; por que sprite va
	add a,040h		;440f   ; los sprites siguientes
	ld (04418h),a		;4411   ; por que sprite va
	pop bc			;4414
	djnz un_juego_de_colores		;4415
	ret			;4417

; ----------------------------------------------------------------------
; DATOS por_que_sprite_va: Por que sprite va
;   0x4418..0x441a  (2 bytes)
DATA_por_que_sprite_va:
	defb 000h,000h	; 4418

; ----------------------------------------------------------------------
; DATOS de_donde_salen_los_colores: De donde salen los colores
;   0x441a..0x441c  (2 bytes)
DATA_de_donde_salen_los_colores:
	defb 000h,000h	; 441a

; ----------------------------------------------------------------------
; DATOS los_dibujos_de_las_estrellas: Los dibujos de las estrellas
;   0x441c..0x445c  (64 bytes)
DATA_los_dibujos_de_las_estrellas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 441c  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 442c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 443c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 444c  ................

; ----------------------------------------------------------------------
; DATOS los_colores_de_las_estrellas: Los colores de las estrellas
;   0x445c..0x449c  (64 bytes)
DATA_los_colores_de_las_estrellas:
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 445c  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 446c  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; 447c  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 448c  ................

; ======================================================================
; CODIGO 0x449c..0x44f1  (85 bytes)
; ======================================================================


prepara_las_estrellas:
	ld a,010h		;449c   ; dieciseis
	ld (046b5h),a		;449e   ; cuantas quedan
	ld hl,0d000h		;44a1   ; las fichas de los cuatro
	ld (044f1h),hl		;44a4   ; por que ficha va
una_estrella:
	call 0c84eh		;44a7   ; la velocidad
	and 007h		;44aa   ; lo rapida que va: ocho pasos
	inc a			;44ac
	ld b,a			;44ad   ; de 64 en adelante
	ld hl,00040h		;44ae
	ld de,00020h		;44b1
un_paso_mas:
	add hl,de			;44b4   ; mas deprisa
	djnz un_paso_mas		;44b5
	ld (044f9h),hl		;44b7   ; la misma de lado que hacia abajo
	ld (044fbh),hl		;44ba   ; su velocidad hacia abajo
	call 0c84eh		;44bd   ; columna al azar
	and 01fh		;44c0   ; la columna, de ocho en ocho
	rlca			;44c2
	rlca			;44c3
	rlca			;44c4
	ld (044f6h),a		;44c5
	call 0c84eh		;44c8   ; y velocidad al azar
	and 017h		;44cb   ; y la linea
	rlca			;44cd   ; lineas de ocho en ocho
	rlca			;44ce
	rlca			;44cf
	ld (044f8h),a		;44d0
	ld hl,044f3h		;44d3   ; la ficha de una estrella, al empezar
	ld de,(044f1h)		;44d6   ; por que ficha va
	ld bc,00010h		;44da   ; dieciseis bytes de ficha
	ldir		;44dd   ; 16 bytes
	ld hl,(044f1h)		;44df   ; por que ficha va
	ld de,00010h		;44e2   ; la ficha siguiente
	add hl,de			;44e5
	ld (044f1h),hl		;44e6   ; por que ficha va
	ld hl,046b5h		;44e9   ; la siguiente ficha
	dec (hl)			;44ec
	ret z			;44ed
	jp una_estrella		;44ee

; ----------------------------------------------------------------------
; DATOS por_que_ficha_va: Por que ficha va
;   0x44f1..0x44f3  (2 bytes)
DATA_por_que_ficha_va:
	defb 000h,000h	; 44f1

; ----------------------------------------------------------------------
; DATOS la_ficha_de_una_estrella_al_empezar: La ficha de una estrella, al
;   empezar
;   0x44f3..0x44f9  (6 bytes)
DATA_la_ficha_de_una_estrella_al_empezar:
	defb 001h,000h,000h,000h,000h,000h	; 44f3

; ----------------------------------------------------------------------
; DATOS su_velocidad_de_lado: Su velocidad de lado
;   0x44f9..0x44fb  (2 bytes)
DATA_su_velocidad_de_lado:
	defb 000h,000h	; 44f9

; ----------------------------------------------------------------------
; DATOS su_velocidad_hacia_abajo: Su velocidad hacia abajo
;   0x44fb..0x44fe  (3 bytes)
DATA_su_velocidad_hacia_abajo:
	defb 000h,000h,000h	; 44fb

; ======================================================================
; CODIGO 0x44fe..0x45c7  (201 bytes)
; ======================================================================


prepara_el_fundido:
	ld de,0d690h		;44fe   ; los colores a los que se va
	ld bc,00020h		;4501   ; 32 bytes de colores
	ldir		;4504   ; 32 bytes
	ld a,001h		;4506   ; primero, el verde
	ld (0cf4eh),a		;4508   ; primero, el verde
	ld a,015h		;450b   ; 21 cambios
	ld (0cf4fh),a		;450d   ; cambios que faltan del fundido
	ld a,004h		;4510   ; cada cuatro cuadros
	ld (0cf50h),a		;4512   ; cuadros hasta el cambio siguiente
	ret			;4515
fundido_de_fondo:		; Un paso del fundido, sin parar lo demas. Aqui no la llama nadie
	ld hl,0cf4dh		;4516   ; 1: hay colores que pasar al VDP
espera_al_vdp:
	ld a,(hl)			;4519
	or a			;451a   ; los colores anteriores aun no estan puestos
	jr nz,espera_al_vdp		;451b
	ld hl,0cf50h		;451d   ; aun no toca
	dec (hl)			;4520   ; aun no toca
	ret nz			;4521
	ld a,(045c7h)		;4522   ; cada cuantos cuadros cambia
	ld (hl),a			;4525
	ld hl,0cf4fh		;4526   ; cambios que faltan del fundido
	dec (hl)			;4529
	ld hl,0d670h		;452a   ; los colores que se estan viendo
	ld de,0d690h		;452d   ; los colores a los que se va
	ld a,(0cf4eh)		;4530   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	bit 0,a		;4533   ; bit 0: el verde
	jp nz,el_verde		;4535
	bit 1,a		;4538   ; bit 1: el rojo
	jp nz,el_rojo		;453a
	bit 2,a		;453d   ; bit 2: el azul
	jp nz,el_azul		;453f
	ret			;4542
el_verde:
	inc hl			;4543
	inc de			;4544
	exx			;4545
	ld b,010h		;4546
un_verde:
	exx			;4548
	ld a,(de)			;4549   ; el que tiene que haber
	and 00fh		;454a
	ld c,a			;454c
	ld a,(hl)			;454d   ; y el que hay
	and 00fh		;454e
	cp c			;4550
	jr z,L_455A		;4551
	jr c,L_4558		;4553
	dec a			;4555
	jr guarda_el_verde		;4556
L_4558:
	inc a			;4558
guarda_el_verde:
	ld (hl),a			;4559
L_455A:
	inc hl			;455a
	inc hl			;455b
	inc de			;455c
	inc de			;455d
	exx			;455e
	djnz un_verde		;455f
	exx			;4561
	ld a,002h		;4562
	ld (0cf4eh),a		;4564   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;4567
	ld (0cf4dh),a		;4569   ; 1: hay colores que pasar al VDP
	ret			;456c
el_rojo:
	exx			;456d
	ld b,010h		;456e
un_rojo:
	exx			;4570
	ld a,(de)			;4571   ; el que tiene que haber
	and 0f0h		;4572
	ld c,a			;4574
	ld a,(hl)			;4575   ; y el que hay
	and 0f0h		;4576
	cp c			;4578
	jr z,L_4589		;4579
	jr c,L_4581		;457b
	sub 010h		;457d
	jr guarda_el_rojo		;457f
L_4581:
	add a,010h		;4581
guarda_el_rojo:
	ld c,a			;4583
	ld a,(hl)			;4584
	and 00fh		;4585
	or c			;4587
	ld (hl),a			;4588
L_4589:
	inc hl			;4589
	inc hl			;458a
	inc de			;458b
	inc de			;458c
	exx			;458d
	djnz un_rojo		;458e
	exx			;4590
	ld a,004h		;4591
	ld (0cf4eh),a		;4593   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;4596
	ld (0cf4dh),a		;4598   ; 1: hay colores que pasar al VDP
	ret			;459b
el_azul:
	exx			;459c
	ld b,010h		;459d
un_azul:
	exx			;459f
	ld a,(de)			;45a0   ; el que tiene que haber
	and 00fh		;45a1
	ld c,a			;45a3
	ld a,(hl)			;45a4   ; y el que hay
	and 00fh		;45a5
	cp c			;45a7
	jr z,L_45B6		;45a8
	jr c,L_45AF		;45aa
	dec a			;45ac
	jr guarda_el_azul		;45ad
L_45AF:
	inc a			;45af
guarda_el_azul:
	ld c,a			;45b0
	ld a,(hl)			;45b1
	and 0f0h		;45b2
	or c			;45b4
	ld (hl),a			;45b5
L_45B6:
	inc hl			;45b6
	inc hl			;45b7
	inc de			;45b8
	inc de			;45b9
	exx			;45ba
	djnz un_azul		;45bb
	exx			;45bd
	ld a,001h		;45be
	ld (0cf4eh),a		;45c0   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld (0cf4dh),a		;45c3   ; 1: hay colores que pasar al VDP
	ret			;45c6

; ----------------------------------------------------------------------
; DATOS cada_cuantos_cuadros_cambia: Cada cuantos cuadros cambia
;   0x45c7..0x45c8  (1 bytes)
DATA_cada_cuantos_cuadros_cambia:
	defb 004h	; 45c7

; ======================================================================
; CODIGO 0x45c8..0x46b5  (237 bytes)
; ======================================================================


lee_una_fila:		; Nadie la llama: es de la prueba de sonido del disco 2
	ld c,a			;45c8
	di			;45c9   ; A = que fila
	in a,(0aah)		;45ca   ; el puerto del 8255
	and 0f0h		;45cc
	add a,c			;45ce
	out (0aah),a		;45cf
	in a,(0a9h)		;45d1   ; lo que hay apretado
	ei			;45d3
	ret			;45d4
mueve_las_estrellas:
	ld ix,0d000h		;45d5   ; las fichas de los cuatro
	ld a,010h		;45d9
	ld (046b5h),a		;45db   ; cuantas quedan
mira_una_estrella:
	ld a,(ix+000h)		;45de   ; 0 no hay, 1 en marcha, 2 parado
	or a			;45e1
	jp nz,anda_en_diagonal		;45e2   ; hay estrella
la_siguiente:
	ld de,00010h		;45e5   ; 16 bytes cada una
	add ix,de		;45e8
	ld hl,046b5h		;45ea   ; cuantas quedan
	dec (hl)			;45ed
	jp nz,mira_una_estrella		;45ee   ; las dieciseis
	ld a,001h		;45f1   ; que la interrupcion las pinte
	ld (046b7h),a		;45f3   ; 1: hay estrellas que pintar
	ret			;45f6
anda_en_diagonal:
	ld l,(ix+002h)		;45f7   ; la columna, con su fraccion
	ld h,(ix+003h)		;45fa   ; la columna
	ld e,(ix+006h)		;45fd   ; la velocidad de lado
	ld d,(ix+007h)		;4600   ; la velocidad de lado, el byte alto
	add hl,de			;4603
	ld (ix+002h),l		;4604   ; se ha movido
	ld (ix+003h),h		;4607   ; la columna
	ld a,h			;460a
	cp 0f8h		;460b   ; el borde de la derecha
	jr nc,vuelve_a_entrar		;460d   ; se ha salido
	ld l,(ix+004h)		;460f   ; la linea, con su fraccion
	ld h,(ix+005h)		;4612   ; la linea
	ld e,(ix+008h)		;4615   ; la velocidad hacia abajo
	ld d,(ix+009h)		;4618   ; la velocidad hacia abajo, el byte alto
	add hl,de			;461b
	ld (ix+004h),l		;461c   ; se ha movido
	ld (ix+005h),h		;461f   ; la linea
	ld a,h			;4622   ; al llegar abajo
	cp 0c0h		;4623   ; el borde de abajo
	jp c,la_siguiente		;4625   ; sigue dentro
vuelve_a_entrar:
	call 0c84eh		;4628   ; un numero al azar de 0 a 255, en A
	cp 080h		;462b   ; la mitad entran por arriba y la mitad por la izquierda
	jr c,por_la_izquierda		;462d
	ld (ix+005h),002h		;462f   ; por arriba
	and 01fh		;4633
	rlca			;4635
	rlca			;4636
	rlca			;4637
	ld (ix+003h),a		;4638   ; la columna
	jr otra_velocidad		;463b
por_la_izquierda:
	ld (ix+003h),002h		;463d   ; por la izquierda
	and 017h		;4641
	rlca			;4643
	rlca			;4644
	rlca			;4645
	ld (ix+005h),a		;4646   ; la linea
otra_velocidad:
	call 0c84eh		;4649   ; la velocidad
	and 007h		;464c   ; lo rapida que va: ocho pasos
	inc a			;464e
	ld b,a			;464f   ; de 64 en adelante
	ld hl,00040h		;4650
	ld de,00020h		;4653
un_paso_mas_2:
	add hl,de			;4656   ; mas deprisa
	djnz un_paso_mas_2		;4657
	ld (ix+006h),l		;4659   ; de lado y hacia abajo, lo mismo
	ld (ix+007h),h		;465c   ; la velocidad de lado, el byte alto
	ld (ix+008h),l		;465f   ; la velocidad hacia abajo
	ld (ix+009h),h		;4662   ; la velocidad hacia abajo, el byte alto
	jp la_siguiente		;4665
pinta_las_estrellas:		; La llama la interrupcion
	xor a			;4668
	ld (046b7h),a		;4669   ; 1: hay estrellas que pintar
	ld ix,0d000h		;466c   ; las fichas de los cuatro
	ld a,010h		;4670
	ld (046b5h),a		;4672   ; cuantas quedan
	ld a,004h		;4675
	ld (0cf38h),a		;4677   ; que mitad de la VRAM
	ld hl,0fa00h		;467a   ; la tabla de sprites
	call 0c827h		;467d   ; la tabla de sprites
mira_si_se_ve:
	ld a,(ix+000h)		;4680   ; 0 no hay, 1 en marcha, 2 parado
	or a			;4683
	jr nz,pinta_una_estrella		;4684   ; hay algo que pintar
L_4686:
	ld de,00010h		;4686   ; la ficha siguiente
	add ix,de		;4689
	ld hl,046b5h		;468b   ; cuantas quedan
	dec (hl)			;468e
	jr nz,mira_si_se_ve		;468f
	ld a,0d8h		;4691   ; D8: de aqui en adelante, nada
	di			;4693
	out (c),a		;4694
	ei			;4696
	ret			;4697
pinta_una_estrella:
	ld a,(ix+005h)		;4698   ; la linea
	sub 008h		;469b   ; la linea
	di			;469d
	out (c),a		;469e
	ld a,(ix+003h)		;46a0   ; la columna
	sub 008h		;46a3
	out (c),a		;46a5
	ld a,(ix+001h)		;46a7   ; que dibujo ensena
	add a,a			;46aa   ; cuatro dibujos por sprite
	add a,a			;46ab
	out (c),a		;46ac
	xor a			;46ae
	out (c),a		;46af   ; y el color, aparte
	ei			;46b1
	jp L_4686		;46b2

; ----------------------------------------------------------------------
; DATOS cuantas_quedan: Cuantas quedan
;   0x46b5..0x46b7  (2 bytes)
DATA_cuantas_quedan:
	defb 000h,000h	; 46b5

; ----------------------------------------------------------------------
; DATOS 1_hay_estrellas_que_pintar: 1: hay estrellas que pintar
;   0x46b7..0x46b8  (1 bytes)
DATA_46B7:
	defb 000h	; 46b7

; ======================================================================
; CODIGO 0x46b8..0x474b  (147 bytes)
; ======================================================================


que_chips_hay:		; Deja en A que chips tiene: bit 7 MSX-MUSIC, bit 5 MSX-AUDIO
	push af			;46b8
	call busca_el_msx_audio		;46b9
	jr c,sin_audio		;46bc
	pop af			;46be   ; bits 7 y 5
	or 0a0h		;46bf
	ret			;46c1
sin_audio:
	call busca_el_fm		;46c2   ; con acarreo si no hay
	jr c,sin_nada		;46c5
	pop af			;46c7
	or 080h		;46c8   ; bit 7
	ret			;46ca
sin_nada:
	pop af			;46cb
	sub a			;46cc
	ret			;46cd
busca_el_fm:		; Con acarreo si no hay
	ld ix,0474bh		;46ce   ; el letrero que hay que buscar
	ld hl,04018h		;46d2
	ld b,008h		;46d5
	call recorre_las_ranuras		;46d7
	scf			;46da
	ccf			;46db
	ei			;46dc
	ret z			;46dd
	ld ix,0474fh		;46de   ; el letrero que hay que buscar: «OPLL»
	ld hl,0401ch		;46e2
	ld b,004h		;46e5
	call recorre_las_ranuras		;46e7
	scf			;46ea
	ei			;46eb
	ret nz			;46ec
	ld hl,07ff6h		;46ed   ; el cartucho hay que encenderlo
	ld e,001h		;46f0
	call 00014h		;46f2   ; BIOS WRSLT - Writes a value to an address in another slot
	or 0ffh		;46f5
	ei			;46f7
	ret			;46f8
recorre_las_ranuras:
	ld de,0fcc1h		;46f9   ; que ranuras estan partidas
	ld c,000h		;46fc
mira_una_ranura:
	ld a,(de)			;46fe
	and a			;46ff   ; bit 7: tiene subranuras
	jp m,con_subranuras		;4700
	ld a,c			;4703
	call compara_el_letrero		;4704
	ret z			;4707
	jr siguiente_ranura		;4708
con_subranuras:
	ld a,c			;470a   ; la primera subranura
	or 080h		;470b
	call compara_el_letrero		;470d   ; bit 7: es una ranura partida
	ret z			;4710   ; ahi estaba
	ld a,c			;4711   ; la segunda
	or 084h		;4712
	call compara_el_letrero		;4714
	ret z			;4717
	ld a,c			;4718   ; la tercera
	or 088h		;4719
	call compara_el_letrero		;471b
	ret z			;471e
	ld a,c			;471f   ; la cuarta
	or 08ch		;4720
	call compara_el_letrero		;4722
	ret z			;4725
siguiente_ranura:
	inc de			;4726   ; la ranura siguiente
	inc c			;4727
	ld a,c			;4728
	cp 004h		;4729   ; solo hay cuatro
	jr nz,mira_una_ranura		;472b
	and a			;472d   ; sin acarreo: no esta
	ret			;472e
compara_el_letrero:
	push bc			;472f
	push de			;4730
	push hl			;4731
	push ix		;4732
compara_un_byte:
	ld c,a			;4734
	push bc			;4735
	call 0000ch		;4736   ; BIOS RDSLT - Reads the value of an address in another slot | lee un byte de otra ranura
	pop bc			;4739
	cp (ix+000h)		;473a   ; 0 no hay, 1 en marcha, 2 parado
	jr nz,L_4745		;473d
	inc hl			;473f
	inc ix		;4740
	ld a,c			;4742
	djnz compara_un_byte		;4743
L_4745:
	pop ix		;4745
	pop hl			;4747
	pop de			;4748
	pop bc			;4749
	ret			;474a

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar: El letrero que hay que buscar
;   0x474b..0x474f  (4 bytes)
DATA_el_letrero_que_hay_que_buscar:
	defb 041h,050h,052h,04ch	; 474b

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar_opll: El letrero que hay que buscar:
;   «OPLL»
;   0x474f..0x4753  (4 bytes)
DATA_el_letrero_que_hay_que_buscar_opll:
	defb 04fh,050h,04ch,04ch	; 474f

; ======================================================================
; CODIGO 0x4753..0x47bf  (108 bytes)
; ======================================================================


busca_el_msx_audio:		; Por la BIOS ampliada. Con acarreo si no hay
	ld a,(0fb20h)		;4753   ; bit 0: hay BIOS ampliada
	and 001h		;4756
	scf			;4758
	ret z			;4759
	ld hl,(0fd9ah)		;475a   ; los dos ganchos, guardados
	ld a,(0fd9fh)		;475d   ; gancho del cuadro
	ld h,a			;4760
	ld a,0c9h		;4761
	ld (0fd9ah),a		;4763   ; un `ret` en cada uno mientras pregunta
	ld (0fd9fh),a		;4766   ; gancho del cuadro
	push hl			;4769
	push hl			;476a
	push hl			;476b
	ld hl,00000h		;476c
	add hl,sp			;476f
	push hl			;4770
	ld a,h			;4771
	rlca			;4772
	rlca			;4773   ; en que pagina esta la pila
	and 003h		;4774
	ld d,a			;4776
	ld e,a			;4777
	call 00138h		;4778   ; BIOS RSLREG - Reads the primary slot register
L_477B:
	dec d			;477b
	jp m,L_4783		;477c
	rrca			;477f
	rrca			;4780
	jr L_477B		;4781
L_4783:
	and 003h		;4783
	ld c,a			;4785
	ld b,000h		;4786   ; y en que ranura
	ld hl,0fcc1h		;4788   ; que ranuras estan partidas
	add hl,bc			;478b
	ld a,(hl)			;478c
	and 080h		;478d
	or c			;478f
	ld c,a			;4790
	inc hl			;4791
	inc hl			;4792
	inc hl			;4793
	inc hl			;4794
	ld a,(hl)			;4795
L_4796:
	dec e			;4796
	jp m,L_479E		;4797
	rrca			;479a
	rrca			;479b
	jr L_4796		;479c
L_479E:
	rlca			;479e
	rlca			;479f
	and 00ch		;47a0
	or c			;47a2
	ld b,a			;47a3
	pop hl			;47a4   ; aparato 0A: el MSX-AUDIO
	push hl			;47a5
	ld d,00ah		;47a6
	ld e,000h		;47a8
	call 0ffcah		;47aa   ; BIOS ampliada
	pop de			;47ad
	ex de,hl			;47ae
	and a			;47af   ; si ha escrito algo, es que esta
	sbc hl,de		;47b0
	pop hl			;47b2
	pop hl			;47b3
	pop hl			;47b4
	ld a,l			;47b5
	ld (0fd9ah),a		;47b6   ; gancho de la interrupcion
	ld a,h			;47b9
	ld (0fd9fh),a		;47ba   ; gancho del cuadro
	ccf			;47bd
	ret			;47be

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   trozos de este mismo programa
;   0x47bf..0x4800  (65 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 001h,032h,04eh,0cfh,032h,04dh,0cfh,0c9h,004h,04fh,0f3h,0dbh,0aah,0e6h,0f0h,081h	; 47bf  .2N.2M...O......
	defb 0d3h,0aah,0dbh,0a9h,0fbh,0c9h,0ddh,021h,000h,0d0h,03eh,010h,032h,0b5h,046h,0ddh	; 47cf  .......!..>.2.F.
	defb 07eh,000h,0b7h,0c2h,0f7h,045h,011h,010h,000h,0ddh,019h,021h,0b5h,046h,035h,0c2h	; 47df  ~....E.....!.F5.
	defb 0deh,045h,03eh,001h,032h,0b7h,046h,0c9h,0ddh,06eh,002h,0ddh,066h,003h,0ddh,05eh	; 47ef  .E>.2.F..n..f..^
	defb 006h	; 47ff
