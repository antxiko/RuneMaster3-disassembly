; ==========================================================================
; Rune Master III - si se arranca con el disco 2 (disco 2, sector 320, se ejecuta en 4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x4115  (277 bytes)
; ======================================================================


empieza:		; Lo carga el arranque del disco 2: si se enciende con el, no hay partida
	ld a,0ffh		;4000   ; todavia no se puede llamar a la musica
	ld (0cf37h),a		;4002   ; la musica que suena
	call 0c800h		;4005   ; quita la interrupcion de cuadro en R#1
	ld sp,0d800h		;4008   ; la pila, en D800
	ld a,0c3h		;400b   ; un `jp`
	ld (0fd9ah),a		;400d   ; el gancho de la interrupcion
	ld hl,04132h		;4010
	ld (0fd9bh),hl		;4013   ; a donde salta el gancho
	ld hl,(00006h)		;4016   ; el puerto del VDP: hay que copiarlo antes de quitar la BIOS
	ld (0cfaeh),hl		;4019   ; el sector que se lee
	call 0c85dh		;401c   ; la RAM en la pagina 0
	ld hl,(0cfaeh)		;401f   ; el sector que se lee
	ld (00006h),hl		;4022
	ld a,0c3h		;4025   ; la interrupcion, en 0038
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
	call pantalla_y_sprites		;4050
	ld a,002h		;4053   ; el cursor, en el primer sonido
	ld (04115h),a		;4055   ; el sonido senalado
	xor a			;4058
	ld (0cf37h),a		;4059   ; la musica que suena
	ld a,(04217h)		;405c   ; 0: no se apreto la S
	or a			;405f
	jr z,bucle		;4060
	call pinta_el_cursor		;4062
	ld a,007h		;4065   ; la musica 7
	call 00fc3h		;4067   ; toca lo que diga A
bucle:
	ld hl,042cbh		;406a   ; los colores suben poco a poco
	call prepara_el_fundido		;406d
cada_vuelta:
	call espera_un_cuadro		;4070
	ld a,(0cf4fh)		;4073   ; cambios que faltan del fundido
	or a			;4076
	call nz,un_paso_del_fundido		;4077   ; solo si queda fundido por hacer
	call mueve_las_estrellas		;407a   ; las estrellas
	ld a,(04217h)		;407d   ; sin la prueba de sonido, solo el aviso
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
	ld hl,042ech		;40e4   ; donde va cada rotulo
	add hl,de			;40e7
	ld a,(hl)			;40e8
	sub 00ch		;40e9   ; 12 puntos a la izquierda del rotulo
	ld (04412h),a		;40eb   ; su columna
	inc hl			;40ee
	ld a,(hl)			;40ef
	ld (04414h),a		;40f0   ; su linea
	ld hl,0440eh		;40f3   ; el cursor anterior, borrado
	call 0c806h		;40f6   ; da al VDP la orden de 15 bytes de HL
pinta_el_cursor:
	ld a,(04115h)		;40f9   ; el sonido senalado
	add a,a			;40fc
	ld e,a			;40fd
	ld d,000h		;40fe
	ld hl,042ech		;4100   ; donde va cada rotulo
	add hl,de			;4103
	ld a,(hl)			;4104
	sub 00ch		;4105   ; 12 puntos a la izquierda del rotulo
	ld (04403h),a		;4107   ; su columna
	inc hl			;410a
	ld a,(hl)			;410b
	ld (04405h),a		;410c   ; su linea
	ld hl,043ffh		;410f   ; la orden que pinta el cursor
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
; CODIGO 0x4117..0x4217  (256 bytes)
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
	push bc			;412a   ; los de reserva
	push af			;412b   ; los de indice tambien
	push iy		;412c
	push ix		;412e
	jr cada_cuadro		;4130
interrupcion_con_la_bios:
	pop hl			;4132   ; la direccion de vuelta a la BIOS sobra
	di			;4133
cada_cuadro:
	ld bc,(00006h)		;4134   ; puerto de lectura del VDP
	inc c			;4138   ; el estado 0: quita el aviso
	in a,(c)		;4139
	ld hl,0cf53h		;413b   ; las cuentas de los cuadros
	inc (hl)			;413e
	ld a,(046e0h)		;413f   ; las estrellas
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
	call ni_pantalla_ni_sprites		;4173
	call prepara_el_vdp		;4176
	ld hl,043f0h		;4179   ; la orden que borra la pantalla
	call 0c806h		;417c   ; da al VDP la orden de 15 bytes de HL
	ld hl,042abh		;417f   ; todo en negro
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
	ld hl,04445h		;41b7   ; el dibujo de las estrellas
	ld de,0f000h		;41ba
	ld bc,00040h		;41bd
	call 0c815h		;41c0   ; igual, a la segunda mitad (10000 en adelante)
	ld de,04485h		;41c3   ; cuatro sprites con sus colores
	ld b,004h		;41c6
	call colores_de_las_estrellas		;41c8
	ld a,005h		;41cb   ; fila 5 del teclado
	call lee_una_fila		;41cd   ; quita lo que no hace falta: solo esa tecla
	bit 0,a		;41d0   ; su bit 0: la S. Si esta apretada al encender, sale la prueba de sonido
	jr z,prueba_de_sonido		;41d2   ; sin la S, solo el aviso
	ld e,050h		;41d4   ; «Esto es el disco 2»
	ld d,040h		;41d6
	ld hl,043cah		;41d8   ; «Esto es el disco 2»
	call 0c854h		;41db   ; escribe el texto de HL en la columna E y la linea D
	ld e,028h		;41de   ; «Mete el disco 1 y reinicia»
	ld d,050h		;41e0
	ld hl,043d8h		;41e2   ; «Mete el disco 1 y reinicia»
	call 0c854h		;41e5   ; escribe el texto de HL en la columna E y la linea D
	ret			;41e8
prueba_de_sonido:
	ld a,001h		;41e9   ; y se apunta
	ld (04217h),a		;41eb   ; 1: hay prueba de sonido
	xor a			;41ee   ; el primer rotulo
	ld (042ebh),a		;41ef   ; por que rotulo va
un_rotulo:
	ld hl,(042ebh)		;41f2   ; por que rotulo va
	ld h,000h		;41f5
	add hl,hl			;41f7
	ld c,l			;41f8
	ld b,h			;41f9   ; donde va
	ld de,042ech		;41fa   ; donde va cada rotulo
	add hl,de			;41fd
	ld e,(hl)			;41fe
	inc hl			;41ff
	ld d,(hl)			;4200
	ld hl,0430eh		;4201   ; y que dice
	add hl,bc			;4204
	ld c,(hl)			;4205
	inc hl			;4206
	ld h,(hl)			;4207
	ld l,c			;4208
	call 0c854h		;4209   ; escribe el texto de HL en la columna E y la linea D
	ld hl,042ebh		;420c   ; el rotulo, en su columna y su linea
	inc (hl)			;420f
	ld a,(hl)			;4210
	cp 011h		;4211   ; diecisiete: el titulo, el subtitulo y quince sonidos
	ret z			;4213   ; el ultimo ya esta
	jp un_rotulo		;4214

; ----------------------------------------------------------------------
; DATOS 1_hay_prueba_de_sonido: 1: hay prueba de sonido
;   0x4217..0x4218  (1 bytes)
DATA_4217:
	defb 000h	; 4217

; ======================================================================
; CODIGO 0x4218..0x429a  (130 bytes)
; ======================================================================


prepara_el_vdp:
	di			;4218
	ld bc,(00007h)		;4219   ; puerto de escritura del VDP
	inc c			;421d
	ld a,006h		;421e
	ld (0f3dfh),a		;4220   ; R#0: SCREEN 5
	out (c),a		;4223
	ld a,080h		;4225   ; registro 0: modo de pantalla
	out (c),a		;4227
	ld a,002h		;4229
	ld (0f3e0h),a		;422b   ; R#1: apagada
	out (c),a		;422e
	ld a,081h		;4230   ; registro 1: pantalla e interrupcion
	out (c),a		;4232
	ld a,(0ffe7h)		;4234   ; copia del registro 8 del VDP
	and 018h		;4237   ; R#8: sin sprites
	or 002h		;4239
	ld (0ffe7h),a		;423b   ; copia del registro 8 del VDP
	out (c),a		;423e
	ld a,088h		;4240   ; registro 8: sprites
	out (c),a		;4242
	ld a,(0ffe8h)		;4244   ; copia del registro 9 del VDP
	and 077h		;4247   ; R#9: 192 lineas, a 60 Hz
	ld (0ffe8h),a		;4249   ; copia del registro 9 del VDP
	out (c),a		;424c
	ld a,089h		;424e   ; registro 9: lineas y cuadros por segundo
	out (c),a		;4250
	ld hl,0429ah		;4252   ; los registros 16 a 23 y 1 a 7
	ld b,(hl)			;4255   ; el primer byte dice por que puerto
	inc hl			;4256
	otir		;4257
	ei			;4259
	ret			;425a
enciende_la_pantalla:
	ld a,(0f3e0h)		;425b   ; copia del registro 1 del VDP
	or 040h		;425e   ; enciende
	jr escribe_r1		;4260
apaga_la_pantalla:
	ld a,(0f3e0h)		;4262   ; copia del registro 1 del VDP
	and 0bfh		;4265   ; apaga
	jr escribe_r1		;4267
pantalla_y_sprites:
	call enciende_la_pantalla		;4269
	jp con_sprites		;426c
ni_pantalla_ni_sprites:
	call apaga_la_pantalla		;426f
	jp sin_sprites		;4272
escribe_r1:
	ld e,081h		;4275   ; registro 1
	ld (0f3e0h),a		;4277   ; copia del registro 1 del VDP
escribe_el_registro:
	di			;427a
	ld bc,(00007h)		;427b   ; puerto de escritura del VDP
	inc c			;427f
	out (c),a		;4280
	out (c),e		;4282
	ei			;4284
	ret			;4285
con_sprites:
	ld a,(0ffe7h)		;4286   ; copia del registro 8 del VDP
	and 0fdh		;4289
	jr escribe_r8		;428b
sin_sprites:
	ld a,(0ffe7h)		;428d   ; copia del registro 8 del VDP
	or 002h		;4290
escribe_r8:
	ld (0ffe7h),a		;4292   ; copia del registro 8 del VDP
	ld e,088h		;4295
	jp escribe_el_registro		;4297

; ----------------------------------------------------------------------
; DATOS los_registros_16_a_23_y_1: Los registros 16 a 23 y 1 a 7
;   0x429a..0x42ab  (17 bytes)
DATA_los_registros_16_a_23_y_1:
	defb 010h,01fh,082h,0f7h,085h,003h,08bh,03eh,086h,000h,087h,000h,097h,0e5h,093h,000h	; 429a  .......>........
	defb 0aeh	; 42aa

; ----------------------------------------------------------------------
; DATOS todo_negro: Todo negro
;   0x42ab..0x42cb  (32 bytes)
DATA_todo_negro:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42ab  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 42bb  ................

; ----------------------------------------------------------------------
; DATOS los_colores: Los colores
;   0x42cb..0x42eb  (32 bytes)
DATA_los_colores:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h,070h,005h	; 42cb  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 42db  q.p. .Q.r.3.U.w.

; ----------------------------------------------------------------------
; DATOS por_que_rotulo_va: Por que rotulo va
;   0x42eb..0x42ec  (1 bytes)
DATA_por_que_rotulo_va:
	defb 000h	; 42eb

; ----------------------------------------------------------------------
; DATOS donde_va_cada_rotulo: Donde va cada rotulo
;   0x42ec..0x430e  (34 bytes)
DATA_donde_va_cada_rotulo:
	defb 04ch,000h,058h,008h,060h,018h,05ch,022h,068h,02ch,064h,036h,060h,040h,06ch,04ah	; 42ec  L.X.`.\"h,d6`@lJ
	defb 06ch,054h,070h,05eh,06ch,068h,064h,072h,068h,07ch,054h,086h,054h,090h,06ch,09ah	; 42fc  lTp^lhdrh|T.T.l.
	defb 06ch,0a4h	; 430c

; ----------------------------------------------------------------------
; DATOS los_rotulos: Los rotulos
;   0x430e..0x43ca  (188 bytes)
DATA_los_rotulos:
	defb 030h,043h,03eh,043h,049h,043h,052h,043h,05dh,043h,064h,043h,06ch,043h,076h,043h	; 430e  0C>CICRC]CdClCvC
	defb 07dh,043h,083h,043h,089h,043h,08fh,043h,098h,043h,09fh,043h,0afh,043h,0bdh,043h	; 431e  }C.C.C.C.C.C.C.C
	defb 0c4h,043h,052h,055h,04eh,045h,020h,04dh,041h,053h,054h,045h,052h,020h,033h,0ffh	; 432e  .CRUNE MASTER 3.
	defb 053h,04fh,055h,04eh,044h,020h,054h,045h,053h,054h,0ffh,0c0h,0b2h,0c4h,0d9h,0e9h	; 433e  SOUND TEST......
	defb 097h,08eh,098h,0ffh,0cch,0dfh,0dah,0b2h,0d4h,0b0h,09eh,0fdh,0e0h,098h,0ffh,0d2h	; 434e  ................
	defb 0b2h,0ddh,042h,047h,04dh,0ffh,09eh,0fdh,0e4h,093h,042h,047h,04dh,0ffh,0e1h,08dh	; 435e  ..BGM.....BGM...
	defb 093h,0ceh,0deh,0bdh,042h,047h,04dh,0ffh,0ceh,0deh,0bdh,042h,047h,04dh,0ffh,0f4h	; 436e  ....BGM....BGM..
	defb 08fh,0e0h,087h,021h,0ffh,097h,0deh,08eh,094h,021h,0ffh,0f1h,0f7h,0e9h,0e5h,096h	; 437e  ...!.....!......
	defb 0ffh,09ch,0fdh,0e3h,0deh,09ch,0efh,08fh,0e0h,0ffh,0bbh,0d9h,0e9h,0c3h,0b0h,0cfh	; 438e  ................
	defb 0ffh,0b4h,0ddh,0c3h,0deh,0a8h,0ddh,0b8h,0deh,028h,0cah,0deh,0afh,0c4h,0deh,029h	; 439e  .........(.....)
	defb 0ffh,0b4h,0ddh,0c3h,0deh,0a8h,0ddh,0b8h,0deh,028h,0b8h,0d8h,0b1h,029h,0ffh,0e0h	; 43ae  .........(...)..
	defb 0e9h,0f0h,09ah,0deh,0e4h,0ffh,096h,099h,0e6h,096h,0e2h,0ffh	; 43be  ............

; ----------------------------------------------------------------------
; DATOS esto_es_el_disco_2: «Esto es el disco 2»
;   0x43ca..0x43d8  (14 bytes)
DATA_esto_es_el_disco_2:
	defb 09ah,0fah,0eah,020h,044h,049h,053h,04bh,032h,0e3h,0deh,09dh,0a1h,0ffh	; 43ca  ... DISK2.....

; ----------------------------------------------------------------------
; DATOS mete_el_disco_1_y_reinicia: «Mete el disco 1 y reinicia»
;   0x43d8..0x43f0  (24 bytes)
DATA_mete_el_disco_1_y_reinicia:
	defb 044h,049h,053h,04bh,031h,086h,020h,092h,0fah,0e3h,020h,0d8h,0beh,0afh,0c4h,09ch	; 43d8  DISK1. ... .....
	defb 0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh	; 43e8  ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_pantalla: La orden que borra la pantalla
;   0x43f0..0x43ff  (15 bytes)
DATA_la_orden_que_borra_la_pantalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,001h,000h,000h,0c0h	; 43f0  ...............

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_cursor: La orden que pinta el cursor
;   0x43ff..0x4403  (4 bytes)
DATA_la_orden_que_pinta_el_cursor:
	defb 020h,000h,0c0h,000h	; 43ff

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x4403..0x4405  (2 bytes)
DATA_su_columna:
	defb 000h,000h	; 4403

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x4405..0x440e  (9 bytes)
DATA_su_linea:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 4405  .........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_el_cursor: La orden que borra el cursor
;   0x440e..0x4412  (4 bytes)
DATA_la_orden_que_borra_el_cursor:
	defb 000h,000h,000h,000h	; 440e

; ----------------------------------------------------------------------
; DATOS su_columna_4412: Su columna
;   0x4412..0x4414  (2 bytes)
DATA_su_columna_4412:
	defb 000h,000h	; 4412

; ----------------------------------------------------------------------
; DATOS su_linea_4414: Su linea
;   0x4414..0x441d  (9 bytes)
DATA_su_linea_4414:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0c0h	; 4414  .........

; ======================================================================
; CODIGO 0x441d..0x4441  (36 bytes)
; ======================================================================


colores_de_las_estrellas:
	ld hl,0f800h		;441d
	ld (04441h),hl		;4420   ; por que sprite va
	ld (04443h),de		;4423   ; de donde salen
un_juego_de_colores:
	push bc			;4427
	ld hl,(04443h)		;4428   ; de donde salen
	ld de,(04441h)		;442b   ; por que sprite va
	ld bc,00040h		;442f   ; 64 bytes
	call 0c815h		;4432   ; igual, a la segunda mitad (10000 en adelante)
	ld a,(04441h)		;4435   ; por que sprite va
	add a,040h		;4438   ; los sprites siguientes
	ld (04441h),a		;443a   ; por que sprite va
	pop bc			;443d
	djnz un_juego_de_colores		;443e
	ret			;4440

; ----------------------------------------------------------------------
; DATOS por_que_sprite_va: Por que sprite va
;   0x4441..0x4443  (2 bytes)
DATA_por_que_sprite_va:
	defb 000h,000h	; 4441

; ----------------------------------------------------------------------
; DATOS de_donde_salen: De donde salen
;   0x4443..0x4445  (2 bytes)
DATA_de_donde_salen:
	defb 000h,000h	; 4443

; ----------------------------------------------------------------------
; DATOS los_dibujos_de_las_estrellas: Los dibujos de las estrellas
;   0x4445..0x4485  (64 bytes)
DATA_los_dibujos_de_las_estrellas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4445  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4455  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4465  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4475  ................

; ----------------------------------------------------------------------
; DATOS los_colores_de_las_estrellas: Los colores de las estrellas
;   0x4485..0x44c5  (64 bytes)
DATA_los_colores_de_las_estrellas:
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 4485  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 4495  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; 44a5  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 44b5  ................

; ======================================================================
; CODIGO 0x44c5..0x451a  (85 bytes)
; ======================================================================


prepara_las_estrellas:
	ld a,010h		;44c5   ; dieciseis
	ld (046deh),a		;44c7   ; cuantas quedan
	ld hl,0d000h		;44ca   ; las fichas de las estrellas
	ld (0451ah),hl		;44cd   ; por que ficha va
una_estrella:
	call 0c84eh		;44d0   ; la velocidad
	and 007h		;44d3   ; lo rapida que va: ocho pasos
	inc a			;44d5
	ld b,a			;44d6   ; de 64 en adelante
	ld hl,00040h		;44d7
	ld de,00020h		;44da
un_paso_mas:
	add hl,de			;44dd
	djnz un_paso_mas		;44de
	ld (04522h),hl		;44e0   ; la misma de lado que hacia abajo
	ld (04524h),hl		;44e3   ; su velocidad hacia abajo
	call 0c84eh		;44e6   ; un numero al azar de 0 a 255, en A
	and 01fh		;44e9   ; la columna, de ocho en ocho
	rlca			;44eb
	rlca			;44ec
	rlca			;44ed
	ld (0451fh),a		;44ee   ; su columna
	call 0c84eh		;44f1   ; un numero al azar de 0 a 255, en A
	and 017h		;44f4   ; y la linea
	rlca			;44f6   ; lineas de ocho en ocho
	rlca			;44f7
	rlca			;44f8
	ld (04521h),a		;44f9   ; su linea
	ld hl,0451ch		;44fc   ; la ficha de una estrella, al empezar
	ld de,(0451ah)		;44ff   ; por que ficha va
	ld bc,00010h		;4503   ; dieciseis bytes de ficha
	ldir		;4506   ; 16 bytes
siguiente_estrella:
	ld hl,(0451ah)		;4508   ; por que ficha va
	ld de,00010h		;450b   ; la ficha siguiente
	add hl,de			;450e
	ld (0451ah),hl		;450f   ; por que ficha va
	ld hl,046deh		;4512   ; la siguiente ficha
	dec (hl)			;4515
	ret z			;4516
	jp una_estrella		;4517

; ----------------------------------------------------------------------
; DATOS por_que_ficha_va: Por que ficha va
;   0x451a..0x451c  (2 bytes)
DATA_por_que_ficha_va:
	defb 000h,000h	; 451a

; ----------------------------------------------------------------------
; DATOS la_ficha_de_una_estrella_al_empezar: La ficha de una estrella, al
;   empezar
;   0x451c..0x451f  (3 bytes)
DATA_la_ficha_de_una_estrella_al_empezar:
	defb 001h,000h,000h	; 451c

; ----------------------------------------------------------------------
; DATOS su_columna_451F: Su columna
;   0x451f..0x4521  (2 bytes)
DATA_su_columna_451F:
	defb 000h,000h	; 451f

; ----------------------------------------------------------------------
; DATOS su_linea_4521: Su linea
;   0x4521..0x4522  (1 bytes)
DATA_su_linea_4521:
	defb 000h	; 4521

; ----------------------------------------------------------------------
; DATOS su_velocidad_de_lado: Su velocidad de lado
;   0x4522..0x4524  (2 bytes)
DATA_su_velocidad_de_lado:
	defb 000h,000h	; 4522

; ----------------------------------------------------------------------
; DATOS su_velocidad_hacia_abajo: Su velocidad hacia abajo
;   0x4524..0x4527  (3 bytes)
DATA_su_velocidad_hacia_abajo:
	defb 000h,000h,000h	; 4524

; ======================================================================
; CODIGO 0x4527..0x45f0  (201 bytes)
; ======================================================================


prepara_el_fundido:
	ld de,0d690h		;4527   ; los colores a los que se va
	ld bc,00020h		;452a   ; 32 bytes de colores
	ldir		;452d   ; 32 bytes
	ld a,001h		;452f   ; primero, el verde
	ld (0cf4eh),a		;4531   ; primero, el verde
	ld a,015h		;4534   ; 21 cambios
	ld (0cf4fh),a		;4536   ; cambios que faltan del fundido
	ld a,004h		;4539   ; cada cuatro cuadros
	ld (0cf50h),a		;453b   ; cuadros hasta el cambio siguiente
	ret			;453e
un_paso_del_fundido:
	ld hl,0cf4dh		;453f   ; 1: hay colores que pasar al VDP
espera_al_vdp:
	ld a,(hl)			;4542
	or a			;4543   ; los colores anteriores aun no estan puestos
	jr nz,espera_al_vdp		;4544
	ld hl,0cf50h		;4546   ; aun no toca
	dec (hl)			;4549   ; aun no toca
	ret nz			;454a
	ld a,(045f0h)		;454b   ; cada cuantos cuadros cambia
	ld (hl),a			;454e
	ld hl,0cf4fh		;454f   ; cambios que faltan del fundido
	dec (hl)			;4552
	ld hl,0d670h		;4553   ; los colores que se estan viendo
	ld de,0d690h		;4556   ; los colores a los que se va
	ld a,(0cf4eh)		;4559   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	bit 0,a		;455c   ; bit 0: el verde
	jp nz,el_verde		;455e
	bit 1,a		;4561   ; bit 1: el rojo
	jp nz,el_rojo		;4563
	bit 2,a		;4566   ; bit 2: el azul
	jp nz,el_azul		;4568
	ret			;456b
el_verde:
	inc hl			;456c
	inc de			;456d
	exx			;456e
	ld b,010h		;456f
un_verde:
	exx			;4571
	ld a,(de)			;4572   ; el que tiene que haber
	and 00fh		;4573
	ld c,a			;4575
	ld a,(hl)			;4576   ; y el que hay
	and 00fh		;4577
	cp c			;4579
	jr z,L_4583		;457a
	jr c,L_4581		;457c
	dec a			;457e
	jr guarda_el_verde		;457f
L_4581:
	inc a			;4581
guarda_el_verde:
	ld (hl),a			;4582
L_4583:
	inc hl			;4583
	inc hl			;4584
	inc de			;4585
	inc de			;4586
	exx			;4587
	djnz un_verde		;4588
	exx			;458a
	ld a,002h		;458b
	ld (0cf4eh),a		;458d   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;4590
	ld (0cf4dh),a		;4592   ; 1: hay colores que pasar al VDP
	ret			;4595
el_rojo:
	exx			;4596
	ld b,010h		;4597
un_rojo:
	exx			;4599
	ld a,(de)			;459a   ; el que tiene que haber
	and 0f0h		;459b
	ld c,a			;459d
	ld a,(hl)			;459e   ; y el que hay
	and 0f0h		;459f
	cp c			;45a1
	jr z,L_45B2		;45a2
	jr c,L_45AA		;45a4
	sub 010h		;45a6
	jr guarda_el_rojo		;45a8
L_45AA:
	add a,010h		;45aa
guarda_el_rojo:
	ld c,a			;45ac
	ld a,(hl)			;45ad
	and 00fh		;45ae
	or c			;45b0
	ld (hl),a			;45b1
L_45B2:
	inc hl			;45b2
	inc hl			;45b3
	inc de			;45b4
	inc de			;45b5
	exx			;45b6
	djnz un_rojo		;45b7
	exx			;45b9
	ld a,004h		;45ba
	ld (0cf4eh),a		;45bc   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;45bf
	ld (0cf4dh),a		;45c1   ; 1: hay colores que pasar al VDP
	ret			;45c4
el_azul:
	exx			;45c5
	ld b,010h		;45c6
un_azul:
	exx			;45c8
	ld a,(de)			;45c9   ; el que tiene que haber
	and 00fh		;45ca
	ld c,a			;45cc
	ld a,(hl)			;45cd   ; y el que hay
	and 00fh		;45ce
	cp c			;45d0
	jr z,L_45DF		;45d1
	jr c,L_45D8		;45d3
	dec a			;45d5
	jr guarda_el_azul		;45d6
L_45D8:
	inc a			;45d8
guarda_el_azul:
	ld c,a			;45d9
	ld a,(hl)			;45da
	and 0f0h		;45db
	or c			;45dd
	ld (hl),a			;45de
L_45DF:
	inc hl			;45df
	inc hl			;45e0
	inc de			;45e1
	inc de			;45e2
	exx			;45e3
	djnz un_azul		;45e4
	exx			;45e6
	ld a,001h		;45e7
	ld (0cf4eh),a		;45e9   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld (0cf4dh),a		;45ec   ; 1: hay colores que pasar al VDP
	ret			;45ef

; ----------------------------------------------------------------------
; DATOS cada_cuantos_cuadros_cambia: Cada cuantos cuadros cambia
;   0x45f0..0x45f1  (1 bytes)
DATA_cada_cuantos_cuadros_cambia:
	defb 004h	; 45f0

; ======================================================================
; CODIGO 0x45f1..0x46de  (237 bytes)
; ======================================================================


lee_una_fila:
	ld c,a			;45f1
	di			;45f2   ; A = que fila
	in a,(0aah)		;45f3   ; el puerto del 8255
	and 0f0h		;45f5
	add a,c			;45f7
	out (0aah),a		;45f8
	in a,(0a9h)		;45fa   ; lo que hay apretado: 0 es apretado
	ei			;45fc
	ret			;45fd
mueve_las_estrellas:
	ld ix,0d000h		;45fe   ; las fichas de las estrellas
	ld a,010h		;4602
	ld (046deh),a		;4604   ; cuantas quedan
mira_una_estrella:
	ld a,(ix+000h)		;4607   ; 0 no hay, 1 en marcha, 2 parado
	or a			;460a
	jp nz,anda_en_diagonal		;460b   ; hay estrella
la_siguiente:
	ld de,00010h		;460e   ; 16 bytes cada una
	add ix,de		;4611
	ld hl,046deh		;4613   ; cuantas quedan
	dec (hl)			;4616
	jp nz,mira_una_estrella		;4617   ; las dieciseis
	ld a,001h		;461a   ; que la interrupcion las pinte
	ld (046e0h),a		;461c   ; 1: hay estrellas que pintar
	ret			;461f
anda_en_diagonal:
	ld l,(ix+002h)		;4620   ; la columna, con su fraccion
	ld h,(ix+003h)		;4623   ; la columna
	ld e,(ix+006h)		;4626   ; la velocidad de lado
	ld d,(ix+007h)		;4629   ; la velocidad de lado, el byte alto
	add hl,de			;462c
	ld (ix+002h),l		;462d   ; se ha movido
	ld (ix+003h),h		;4630   ; la columna
	ld a,h			;4633
	cp 0f8h		;4634   ; el borde de la derecha
	jr nc,vuelve_a_entrar		;4636   ; se ha salido
	ld l,(ix+004h)		;4638   ; la linea, con su fraccion
	ld h,(ix+005h)		;463b   ; la linea
	ld e,(ix+008h)		;463e   ; la velocidad hacia abajo
	ld d,(ix+009h)		;4641   ; la velocidad hacia abajo, el byte alto
	add hl,de			;4644
	ld (ix+004h),l		;4645   ; se ha movido
	ld (ix+005h),h		;4648   ; la linea
	ld a,h			;464b
	cp 0c0h		;464c   ; el borde de abajo
	jp c,la_siguiente		;464e   ; sigue dentro
vuelve_a_entrar:
	call 0c84eh		;4651   ; un numero al azar de 0 a 255, en A
	cp 080h		;4654   ; la mitad entran por arriba y la mitad por la izquierda
	jr c,por_la_izquierda		;4656
	ld (ix+005h),002h		;4658   ; por arriba
	and 01fh		;465c
	rlca			;465e
	rlca			;465f
	rlca			;4660
	ld (ix+003h),a		;4661   ; la columna
	jr otra_velocidad		;4664
por_la_izquierda:
	ld (ix+003h),002h		;4666   ; por la izquierda
	and 017h		;466a
	rlca			;466c
	rlca			;466d
	rlca			;466e
	ld (ix+005h),a		;466f   ; la linea
otra_velocidad:
	call 0c84eh		;4672   ; un numero al azar de 0 a 255, en A
	and 007h		;4675
	inc a			;4677
	ld b,a			;4678
	ld hl,00040h		;4679
	ld de,00020h		;467c
un_paso_mas_2:
	add hl,de			;467f   ; mas deprisa
	djnz un_paso_mas_2		;4680
	ld (ix+006h),l		;4682   ; de lado y hacia abajo, lo mismo
	ld (ix+007h),h		;4685   ; la velocidad de lado, el byte alto
	ld (ix+008h),l		;4688   ; la velocidad hacia abajo
	ld (ix+009h),h		;468b   ; la velocidad hacia abajo, el byte alto
	jp la_siguiente		;468e
pinta_las_estrellas:		; La llama la interrupcion
	xor a			;4691
	ld (046e0h),a		;4692   ; 1: hay estrellas que pintar
	ld ix,0d000h		;4695   ; las fichas de las estrellas
	ld a,010h		;4699
	ld (046deh),a		;469b   ; cuantas quedan
	ld a,004h		;469e
	ld (0cf38h),a		;46a0   ; que mitad de la VRAM
	ld hl,0fa00h		;46a3   ; la tabla de sprites
	call 0c827h		;46a6   ; la tabla de sprites
mira_si_se_ve:
	ld a,(ix+000h)		;46a9   ; 0 no hay, 1 en marcha, 2 parado
	or a			;46ac
	jr nz,pinta_una_estrella		;46ad   ; hay algo que pintar
L_46AF:
	ld de,00010h		;46af   ; la siguiente
	add ix,de		;46b2
	ld hl,046deh		;46b4   ; cuantas quedan
	dec (hl)			;46b7
	jr nz,mira_si_se_ve		;46b8
	ld a,0d8h		;46ba   ; D8: de aqui en adelante, nada
	di			;46bc
	out (c),a		;46bd
	ei			;46bf
	ret			;46c0
pinta_una_estrella:
	ld a,(ix+005h)		;46c1   ; la linea
	sub 008h		;46c4   ; la linea
	di			;46c6
	out (c),a		;46c7
	ld a,(ix+003h)		;46c9   ; la columna
	sub 008h		;46cc
	out (c),a		;46ce
	ld a,(ix+001h)		;46d0   ; que dibujo ensena
	add a,a			;46d3   ; cuatro dibujos por sprite
	add a,a			;46d4
	out (c),a		;46d5
	xor a			;46d7
	out (c),a		;46d8   ; y el color, aparte
	ei			;46da
	jp L_46AF		;46db

; ----------------------------------------------------------------------
; DATOS cuantas_quedan: Cuantas quedan
;   0x46de..0x46e0  (2 bytes)
DATA_cuantas_quedan:
	defb 000h,000h	; 46de

; ----------------------------------------------------------------------
; DATOS 1_hay_estrellas_que_pintar: 1: hay estrellas que pintar
;   0x46e0..0x46e1  (1 bytes)
DATA_46E0:
	defb 000h	; 46e0

; ======================================================================
; CODIGO 0x46e1..0x4774  (147 bytes)
; ======================================================================


que_chips_hay:		; Deja en A que chips tiene: bit 7 MSX-MUSIC, bit 5 MSX-AUDIO
	push af			;46e1
	call busca_el_msx_audio		;46e2
	jr c,sin_audio		;46e5
	pop af			;46e7   ; bits 7 y 5
	or 0a0h		;46e8
	ret			;46ea
sin_audio:
	call busca_el_fm		;46eb   ; con acarreo si no hay
	jr c,sin_nada		;46ee
	pop af			;46f0
	or 080h		;46f1   ; bit 7
	ret			;46f3
sin_nada:
	pop af			;46f4
	sub a			;46f5
	ret			;46f6
busca_el_fm:		; Con acarreo si no hay
	ld ix,04774h		;46f7   ; el letrero que hay que buscar
	ld hl,04018h		;46fb
	ld b,008h		;46fe
	call recorre_las_ranuras		;4700
	scf			;4703
	ccf			;4704
	ei			;4705
	ret z			;4706
	ld ix,04778h		;4707   ; el letrero que hay que buscar: «OPLL»
	ld hl,0401ch		;470b
	ld b,004h		;470e
	call recorre_las_ranuras		;4710
	scf			;4713
	ei			;4714
	ret nz			;4715
	ld hl,07ff6h		;4716   ; el cartucho hay que encenderlo
	ld e,001h		;4719
	call 00014h		;471b   ; BIOS WRSLT - Writes a value to an address in another slot
	or 0ffh		;471e
	ei			;4720
	ret			;4721
recorre_las_ranuras:
	ld de,0fcc1h		;4722   ; que ranuras estan partidas
	ld c,000h		;4725
mira_una_ranura:
	ld a,(de)			;4727
	and a			;4728   ; bit 7: tiene subranuras
	jp m,con_subranuras		;4729
	ld a,c			;472c
	call compara_el_letrero		;472d
	ret z			;4730
	jr siguiente_ranura		;4731
con_subranuras:
	ld a,c			;4733   ; la primera subranura
	or 080h		;4734
	call compara_el_letrero		;4736   ; bit 7: es una ranura partida
	ret z			;4739   ; ahi estaba
	ld a,c			;473a   ; la segunda
	or 084h		;473b
	call compara_el_letrero		;473d
	ret z			;4740
	ld a,c			;4741   ; la tercera
	or 088h		;4742
	call compara_el_letrero		;4744
	ret z			;4747
	ld a,c			;4748   ; la cuarta
	or 08ch		;4749
	call compara_el_letrero		;474b
	ret z			;474e
siguiente_ranura:
	inc de			;474f   ; la ranura siguiente
	inc c			;4750
	ld a,c			;4751
	cp 004h		;4752   ; solo hay cuatro
	jr nz,mira_una_ranura		;4754
	and a			;4756   ; sin acarreo: no esta
	ret			;4757
compara_el_letrero:
	push bc			;4758
	push de			;4759
	push hl			;475a
	push ix		;475b
compara_un_byte:
	ld c,a			;475d
	push bc			;475e
	call 0000ch		;475f   ; BIOS RDSLT - Reads the value of an address in another slot | lee un byte de otra ranura
	pop bc			;4762
	cp (ix+000h)		;4763   ; 0 no hay, 1 en marcha, 2 parado
	jr nz,L_476E		;4766
	inc hl			;4768
	inc ix		;4769
	ld a,c			;476b
	djnz compara_un_byte		;476c
L_476E:
	pop ix		;476e
	pop hl			;4770
	pop de			;4771
	pop bc			;4772
	ret			;4773

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar: El letrero que hay que buscar
;   0x4774..0x4778  (4 bytes)
DATA_el_letrero_que_hay_que_buscar:
	defb 041h,050h,052h,04ch	; 4774

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar_opll: El letrero que hay que buscar:
;   «OPLL»
;   0x4778..0x477c  (4 bytes)
DATA_el_letrero_que_hay_que_buscar_opll:
	defb 04fh,050h,04ch,04ch	; 4778

; ======================================================================
; CODIGO 0x477c..0x47e8  (108 bytes)
; ======================================================================


busca_el_msx_audio:		; Por la BIOS ampliada. Con acarreo si no hay
	ld a,(0fb20h)		;477c   ; bit 0: hay BIOS ampliada
	and 001h		;477f
	scf			;4781
	ret z			;4782
	ld hl,(0fd9ah)		;4783   ; los dos ganchos, guardados
	ld a,(0fd9fh)		;4786   ; gancho del cuadro
	ld h,a			;4789
	ld a,0c9h		;478a
	ld (0fd9ah),a		;478c   ; un `ret` en cada uno mientras pregunta
	ld (0fd9fh),a		;478f   ; gancho del cuadro
	push hl			;4792
	push hl			;4793
	push hl			;4794
	ld hl,00000h		;4795
	add hl,sp			;4798
	push hl			;4799
	ld a,h			;479a
	rlca			;479b
	rlca			;479c   ; en que pagina esta la pila
	and 003h		;479d
	ld d,a			;479f
	ld e,a			;47a0
	call 00138h		;47a1   ; BIOS RSLREG - Reads the primary slot register
L_47A4:
	dec d			;47a4
	jp m,L_47AC		;47a5
	rrca			;47a8
	rrca			;47a9
	jr L_47A4		;47aa
L_47AC:
	and 003h		;47ac
	ld c,a			;47ae
	ld b,000h		;47af   ; y en que ranura
	ld hl,0fcc1h		;47b1   ; que ranuras estan partidas
	add hl,bc			;47b4
	ld a,(hl)			;47b5
	and 080h		;47b6
	or c			;47b8
	ld c,a			;47b9
	inc hl			;47ba
	inc hl			;47bb
	inc hl			;47bc
	inc hl			;47bd
	ld a,(hl)			;47be
L_47BF:
	dec e			;47bf
	jp m,L_47C7		;47c0
	rrca			;47c3
	rrca			;47c4
	jr L_47BF		;47c5
L_47C7:
	rlca			;47c7
	rlca			;47c8
	and 00ch		;47c9
	or c			;47cb
	ld b,a			;47cc
	pop hl			;47cd   ; aparato 0A: el MSX-AUDIO
	push hl			;47ce
	ld d,00ah		;47cf
	ld e,000h		;47d1
	call 0ffcah		;47d3   ; BIOS ampliada
	pop de			;47d6
	ex de,hl			;47d7
	and a			;47d8   ; si ha escrito algo, es que esta
	sbc hl,de		;47d9
	pop hl			;47db
	pop hl			;47dc
	pop hl			;47dd
	ld a,l			;47de
	ld (0fd9ah),a		;47df   ; gancho de la interrupcion
	ld a,h			;47e2
	ld (0fd9fh),a		;47e3   ; gancho del cuadro
	ccf			;47e6
	ret			;47e7

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   trozos de este mismo programa
;   0x47e8..0x4800  (24 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 001h,032h,04eh,0cfh,032h,04dh,0cfh,0c9h,004h,04fh,0f3h,0dbh,0aah,0e6h,0f0h,081h	; 47e8  .2N.2M...O......
	defb 0d3h,0aah,0dbh,0a9h,0fbh,0c9h,0ddh,021h	; 47f8  .......!
