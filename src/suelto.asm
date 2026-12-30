; ==========================================================================
; Rune Master III - un programa suelto, que nadie carga (disco 3, sector 500, se ejecuta en 4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x40ca  (202 bytes)
; ======================================================================


empieza:		; Gira una cara de los heroes sin parar. Usa la biblioteca del juego, y nadie lo carga
	di			;4000
	ld sp,0d800h		;4001   ; la pila, en D800
	ld a,0c3h		;4004
	ld (0fd9ah),a		;4006   ; FD9A: el gancho de la interrupcion
	ld hl,0415eh		;4009
	ld (0fd9bh),hl		;400c   ; a donde salta el gancho
	call 0c800h		;400f   ; quita la interrupcion de cuadro en R#1
	ld hl,(00006h)		;4012   ; el puerto del VDP, a la pila mientras quita la BIOS
	push hl			;4015
	call 0c85dh		;4016   ; la RAM en la pagina 0
	pop hl			;4019
	ld (00006h),hl		;401a
	ld sp,0d800h		;401d
	ld a,0c3h		;4020   ; la interrupcion, en 0038
	ld (00038h),a		;4022   ; la interrupcion, en 0038
	ld hl,0414dh		;4025   ; «Vacio»
	ld (00039h),hl		;4028
	call prepara_el_vdp		;402b   ; los chips que ha encontrado
	ld hl,041f6h		;402e   ; la pantalla, a cero
	call 0c806h		;4031   ; da al VDP la orden de 15 bytes de HL
	ld hl,002cfh		;4034   ; las caras de los heroes 1 y 2: sector 2CF
	ld b,018h		;4037   ; 24 sectores
	call 0c80ch		;4039   ; B sectores desde el HL, a 8000
	ld hl,08000h		;403c
	ld de,00000h		;403f   ; arriba a la izquierda de la primera pagina
	call 0c821h		;4042   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,041d6h		;4045   ; los colores de la partida
	call 0c833h		;4048   ; pone de golpe los 32 bytes de colores de HL
	call pantalla_y_sprites		;404b   ; los chips que ha encontrado
	ld hl,07000h		;404e   ; de 7000 a BFFF, a cero
	ld de,07001h		;4051
	ld bc,04fffh		;4054
	ld (hl),000h		;4057
	ldir		;4059
	call trae_la_cara		;405b   ; trae la cara a la memoria
	call separa_los_puntos		;405e   ; un byte por punto
	call 0c803h		;4061   ; 26 sectores
otra_vuelta:		; Sin fin
	ld hl,04243h		;4064   ; los numeros del giro: dieciseis bytes
	ld de,04482h		;4067   ; el angulo
	ld bc,00010h		;406a
	ldir		;406d   ; de 8000 a 0100
	call gira		;406f   ; la gira
	call junta_los_puntos		;4072   ; y la vuelve a juntar, dos puntos por byte
	call ensena_la_cara		;4075   ; a la pantalla
	ld a,(04243h)		;4078   ; los numeros del giro: angulo, esquina, medidas, donde empieza y donde esta la cara
	add a,010h		;407b   ; 10 (hex.) de 100: un dieciseisavo de vuelta mas
	ld (04243h),a		;407d   ; los numeros del giro: angulo, esquina, medidas, donde empieza y donde esta la cara
	ld hl,08480h		;4080   ; borra donde se gira
	ld de,08481h		;4083
	ld bc,00c77h		;4086
	ld (hl),000h		;4089
	ldir		;408b
	jp otra_vuelta		;408d   ; sin fin
espera_y_mira:		; Nadie llega: espera un cuadro y vuelve a esperar
	call espera_un_cuadro		;4090
	jp espera_y_mira		;4093
trae_la_cara:		; De la VRAM a 7000: 56 por 56 puntos
	ld hl,07000h		;4096
	ld (040cah),hl		;4099   ; a donde va la linea
	ld hl,00000h		;409c   ; desde la esquina de arriba
	ld (040cch),hl		;409f   ; de donde sale
	ld b,038h		;40a2   ; 56 lineas
una_linea:
	push bc			;40a4
	ld hl,(040cch)		;40a5   ; de donde sale
	ld de,(040cah)		;40a8   ; a donde va la linea
	ld bc,0001ch		;40ac   ; 28 bytes: 56 puntos
	call 0c818h		;40af   ; BC bytes de la VRAM a la memoria
	ld hl,(040cch)		;40b2   ; de donde sale
	ld de,00080h		;40b5   ; la linea siguiente
	add hl,de			;40b8
	ld (040cch),hl		;40b9   ; de donde sale
	ld hl,(040cah)		;40bc   ; a donde va la linea
	ld de,0001ch		;40bf
	add hl,de			;40c2
	ld (040cah),hl		;40c3   ; a donde va la linea
	pop bc			;40c6
	djnz una_linea		;40c7
	ret			;40c9

; ----------------------------------------------------------------------
; DATOS a_donde_va_la_linea: A donde va la linea
;   0x40ca..0x40cc  (2 bytes)
DATA_a_donde_va_la_linea:
	defb 000h,000h	; 40ca

; ----------------------------------------------------------------------
; DATOS de_donde_sale: De donde sale
;   0x40cc..0x40ce  (2 bytes)
DATA_de_donde_sale:
	defb 000h,000h	; 40cc

; ======================================================================
; CODIGO 0x40ce..0x41c5  (247 bytes)
; ======================================================================


ensena_la_cara:		; Al lado de la original
	ld hl,0001ch		;40ce   ; columna 56
	ld (040cah),hl		;40d1   ; a donde va la linea
	ld hl,09100h		;40d4
	ld (040cch),hl		;40d7   ; de donde sale
	ld b,038h		;40da   ; 56 lineas
una_linea_mas:
	push bc			;40dc
	ld hl,(040cch)		;40dd   ; de donde sale
	ld de,(040cah)		;40e0   ; a donde va la linea
	ld bc,0001ch		;40e4
	call 0c812h		;40e7   ; BC bytes de HL a la VRAM, DE; primera mitad
	ld hl,(040cch)		;40ea   ; de donde sale
	ld de,0001ch		;40ed
	add hl,de			;40f0
	ld (040cch),hl		;40f1   ; de donde sale
	ld hl,(040cah)		;40f4   ; a donde va la linea
	ld de,00080h		;40f7
	add hl,de			;40fa
	ld (040cah),hl		;40fb   ; a donde va la linea
	pop bc			;40fe
	djnz una_linea_mas		;40ff
	ret			;4101
separa_los_puntos:		; Un punto por byte
	ld hl,07000h		;4102
	ld de,07800h		;4105   ; 56 lineas y una columna de mas
	ld b,038h		;4108
	ld c,01ch		;410a
dos_puntos:
	ld a,(hl)			;410c
	and 0f0h		;410d   ; el de la izquierda
	rrca			;410f
	rrca			;4110   ; cuatro bits
	rrca			;4111
	rrca			;4112
	ld (de),a			;4113
	inc de			;4114
	ld a,(hl)			;4115   ; y el de la derecha
	and 00fh		;4116
	ld (de),a			;4118
	inc de			;4119
	inc hl			;411a
	dec c			;411b
	jr nz,dos_puntos		;411c
	xor a			;411e   ; un cero al final de cada linea
	ld (de),a			;411f
	inc de			;4120
	ld c,01ch		;4121
	djnz dos_puntos		;4123
	ret			;4125
junta_los_puntos:		; Dos puntos por byte
	ld hl,08480h		;4126
	ld de,09100h		;4129
	ld b,038h		;412c
	ld c,01ch		;412e
junta_dos:
	ld a,(hl)			;4130
	rlca			;4131   ; el de la izquierda, arriba
	rlca			;4132
	rlca			;4133
	rlca			;4134
	inc hl			;4135
	or (hl)			;4136   ; y el de la derecha
	inc hl			;4137
	ld (de),a			;4138
	inc de			;4139
	dec c			;413a
	jr nz,junta_dos		;413b
	inc hl			;413d   ; el de sobra
	ld c,01ch		;413e
	djnz junta_dos		;4140
	ret			;4142
espera_un_cuadro:		; Nadie la llama
	ld hl,0cf54h		;4143   ; la interrupcion la pone a 0
	ld (hl),001h		;4146
L_4148:
	ld a,(hl)			;4148   ; la interrupcion lo pone a 0
	or a			;4149
	jr nz,L_4148		;414a
	ret			;414c
interrupcion:
	di			;414d   ; guarda todos los registros
	push hl			;414e
	push de			;414f
	push bc			;4150
	push af			;4151
	exx			;4152
	ex af,af'			;4153
	push hl			;4154
	push de			;4155
	push bc			;4156   ; tambien los registros de reserva
	push af			;4157   ; los de indice tambien
	push iy		;4158
	push ix		;415a
	jr cada_cuadro		;415c
interrupcion_con_la_bios:
	pop hl			;415e   ; la direccion de vuelta a la BIOS sobra
	di			;415f
cada_cuadro:
	ld bc,(00006h)		;4160   ; puerto de lectura del VDP
	inc c			;4164   ; el estado 0: quita el aviso
	in a,(c)		;4165
	ld a,(0cf4dh)		;4167   ; si hay colores nuevos
	or a			;416a
	call nz,0c836h		;416b   ; un cuadro de musica
	xor a			;416e   ; ya ha pasado el cuadro
	ld (0cf54h),a		;416f   ; un cuadro mas
	pop ix		;4172   ; los devuelve, en el orden contrario
	pop iy		;4174
	pop af			;4176   ; y los devuelve en el orden contrario
	pop bc			;4177   ; los registros, como estaban
	pop de			;4178   ; los de reserva
	pop hl			;4179
	ex af,af'			;417a   ; los de reserva
	exx			;417b   ; los de reserva
	pop af			;417c   ; los de reserva
	pop bc			;417d
	pop de			;417e   ; y sale abriendo la interrupcion
	pop hl			;417f
	ei			;4180
	ret			;4181
prepara_el_vdp:
	di			;4182
	ld bc,(00007h)		;4183   ; puerto de escritura del VDP
	inc c			;4187
	ld a,006h		;4188
	ld (0f3dfh),a		;418a   ; R#0: SCREEN 5
	out (c),a		;418d
	ld a,080h		;418f   ; registro 0: modo de pantalla
	out (c),a		;4191
	ld a,002h		;4193
	ld (0f3e0h),a		;4195   ; R#1: apagada
	out (c),a		;4198
	ld a,081h		;419a   ; registro 1: pantalla e interrupcion
	out (c),a		;419c
	ld a,(0ffe7h)		;419e   ; copia del registro 8 del VDP
	and 018h		;41a1   ; R#8: sin sprites
	or 002h		;41a3
	ld (0ffe7h),a		;41a5   ; copia del registro 8 del VDP
	out (c),a		;41a8
	ld a,088h		;41aa   ; registro 8: sprites
	out (c),a		;41ac
	ld a,(0ffe8h)		;41ae   ; copia del registro 9 del VDP
	and 077h		;41b1   ; R#9: 192 lineas, a 60 Hz
	ld (0ffe8h),a		;41b3   ; copia del registro 9 del VDP
	out (c),a		;41b6
	ld a,089h		;41b8   ; registro 9: lineas y cuadros por segundo
	out (c),a		;41ba
	ld hl,041c5h		;41bc   ; los registros 16 a 23 y 1 a 7
	ld b,(hl)			;41bf   ; el primer byte dice por que puerto
	inc hl			;41c0
	otir		;41c1
	ei			;41c3
	ret			;41c4

; ----------------------------------------------------------------------
; DATOS los_registros_16_a_23_y_1: Los registros 16 a 23 y 1 a 7
;   0x41c5..0x41d6  (17 bytes)
DATA_los_registros_16_a_23_y_1:
	defb 010h,01fh,082h,0f7h,085h,003h,08bh,03eh,086h,000h,087h,000h,097h,0e5h,093h,000h	; 41c5  .......>........
	defb 0aeh	; 41d5

; ----------------------------------------------------------------------
; DATOS los_colores: Los colores
;   0x41d6..0x41f6  (32 bytes)
DATA_los_colores:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h,070h,005h	; 41d6  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 41e6  q.p. .Q.r.3.U.w.

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_pantalla: La orden que borra la pantalla
;   0x41f6..0x4205  (15 bytes)
DATA_la_orden_que_borra_la_pantalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,004h,000h,000h,0c0h	; 41f6  ...............

; ======================================================================
; CODIGO 0x4205..0x4243  (62 bytes)
; ======================================================================


pantalla_y_sprites:
	call enciende_la_pantalla		;4205
	jp con_sprites		;4208
ni_pantalla_ni_sprites:		; Nadie la llama
	call apaga_la_pantalla		;420b
	jp sin_sprites		;420e
enciende_la_pantalla:
	ld a,(0f3e0h)		;4211   ; copia del registro 1 del VDP
	or 040h		;4214   ; enciende
	jr escribe_r1		;4216
apaga_la_pantalla:
	ld a,(0f3e0h)		;4218   ; copia del registro 1 del VDP
	and 0bfh		;421b   ; apaga
	jr escribe_r1		;421d
con_sprites:
	ld a,(0ffe7h)		;421f   ; copia del registro 8 del VDP
	and 0fdh		;4222
	jr escribe_r8		;4224
sin_sprites:
	ld a,(0ffe7h)		;4226   ; copia del registro 8 del VDP
	or 002h		;4229
escribe_r8:
	ld (0ffe7h),a		;422b   ; copia del registro 8 del VDP
	ld e,088h		;422e
	jr escribe_el_registro		;4230
escribe_r1:
	ld e,081h		;4232   ; registro 1
	ld (0f3e0h),a		;4234   ; copia del registro 1 del VDP
escribe_el_registro:
	di			;4237
	ld bc,(00007h)		;4238   ; puerto de escritura del VDP
	inc c			;423c
	out (c),a		;423d
	out (c),e		;423f
	ei			;4241
	ret			;4242

; ----------------------------------------------------------------------
; DATOS los_numeros_del_giro_angulo_esquina_me: Los numeros del giro: angulo,
;   esquina, medidas, donde empieza y donde esta la cara
;   0x4243..0x4253  (16 bytes)
DATA_los_numeros_del_giro_angulo_esquina_me:
	defb 010h,0e4h,0e4h,0e4h,0e4h,01ch,01ch,039h,039h,039h,039h,080h,084h,058h,07eh,039h	; 4243  .......9999..X~9

; ======================================================================
; CODIGO 0x4253..0x437a  (295 bytes)
; ======================================================================


gira:		; Por cada punto de la cara nueva, busca de que punto de la vieja sale
	ld a,(04482h)		;4253   ; el angulo
	ld de,(04483h)		;4256   ; columna y linea desde el centro
	call columna_girada		;425a   ; la columna en la cara vieja
	ld (04480h),a		;425d   ; la columna en la cara vieja
	bit 7,a		;4260   ; si es negativa, sin el signo
	jr z,L_4266		;4262
	neg		;4264
L_4266:
	ld hl,(04487h)		;4266   ; lo mas lejos que se puede ir
	cp l			;4269
	jr z,mira_la_linea		;426a   ; se sale de la cara: no hay punto
	jr nc,siguiente_punto		;426c
mira_la_linea:
	ld a,(04482h)		;426e   ; el angulo
	ld de,(04483h)		;4271   ; la columna, desde el centro
	call linea_girada		;4275   ; la linea en la cara vieja
	ld (04481h),a		;4278   ; la linea en la cara vieja
	bit 7,a		;427b
	jr z,L_4281		;427d
	neg		;427f
L_4281:
	ld hl,(04487h)		;4281   ; lo mas lejos que se puede ir
	cp h			;4284
	jr z,copia_el_punto		;4285
	jr nc,siguiente_punto		;4287
copia_el_punto:
	ld a,(04491h)		;4289   ; lo que mide una linea
	ld l,a			;428c   ; por 57, lo que mide una linea
	ld a,(04481h)		;428d   ; la linea en la cara vieja
	call multiplica_con_signo		;4290   ; donde esta
	ld hl,(04480h)		;4293   ; la columna en la cara vieja
	ld h,000h		;4296
	bit 7,l		;4298   ; con su signo
	jr z,L_429D		;429a
	dec h			;429c
L_429D:
	add hl,de			;429d   ; mas la columna
	ld de,(0448fh)		;429e   ; desde el centro de la cara
	add hl,de			;42a2
	ld a,(hl)			;42a3
	ld hl,(0448dh)		;42a4   ; el punto
	ld (hl),a			;42a7   ; el punto, a la cara nueva
	inc hl			;42a8
	ld (0448dh),hl		;42a9   ; a donde va el punto
siguiente_punto:
	ld hl,04483h		;42ac   ; la columna, desde el centro
	inc (hl)			;42af   ; y la siguiente columna
	ld hl,04489h		;42b0   ; columnas que faltan
	dec (hl)			;42b3
	jp nz,gira		;42b4
	ld a,(0448bh)		;42b7   ; otra linea
	ld (hl),a			;42ba
	ld a,(04485h)		;42bb   ; desde la columna de la izquierda
	ld (04483h),a		;42be   ; la columna, desde el centro
	ld hl,04484h		;42c1   ; la linea, desde el centro
	inc (hl)			;42c4
	ld hl,0448ah		;42c5   ; lineas que faltan
	dec (hl)			;42c8   ; quedan lineas
	jp nz,gira		;42c9
	ret			;42cc
multiplica:
	ld de,00000h		;42cd
	ld h,d			;42d0
	jp mira_un_bit		;42d1
mas_a_la_izquierda:
	add hl,hl			;42d4
mira_un_bit:
	or a			;42d5   ; ya no quedan bits
	ret z			;42d6
	rra			;42d7
	jr nc,mas_a_la_izquierda		;42d8
	ex de,hl			;42da   ; el bit estaba puesto: suma
	add hl,de			;42db
	ex de,hl			;42dc
	jp mas_a_la_izquierda		;42dd
multiplica_con_signo:
	ld c,000h		;42e0
	bit 7,a		;42e2   ; A, sin signo
	jr z,L_42E9		;42e4   ; y apunta que era negativo
	neg		;42e6
	inc c			;42e8
L_42E9:
	bit 7,l		;42e9   ; L, sin signo
	jr z,L_42F4		;42eb
	ld h,a			;42ed
	ld a,l			;42ee
	neg		;42ef
	ld l,a			;42f1   ; y apunta que era negativo
	ld a,h			;42f2
	inc c			;42f3
L_42F4:
	call multiplica		;42f4   ; los dos sin signo
	ld a,c			;42f7   ; si uno de los dos era negativo, el resultado tambien
	cp 001h		;42f8
	ret nz			;42fa
	ex de,hl			;42fb
	call cambia_el_signo		;42fc
	ex de,hl			;42ff
	ret			;4300
cambia_el_signo:
	dec hl			;4301   ; uno menos
	ld a,l			;4302
	cpl			;4303   ; y del reves, los dos bytes
	ld l,a			;4304
	ld a,h			;4305
	cpl			;4306
	ld h,a			;4307
	ret			;4308
columna_girada:		; Columna por coseno, menos linea por seno
	push de			;4309
	push de			;430a
	push af			;430b
	call por_el_coseno		;430c   ; por el coseno
	pop af			;430f
	pop de			;4310
	push hl			;4311
	ld e,d			;4312
	call por_el_seno		;4313   ; por el seno
	ex de,hl			;4316   ; lo segundo, a DE
	pop hl			;4317   ; menos
	xor a			;4318
	sbc hl,de		;4319
	call redondea		;431b
	ld a,h			;431e   ; la parte entera
	pop de			;431f
	ret			;4320
linea_girada:		; Columna por seno, mas linea por coseno
	push de			;4321
	push de			;4322
	push af			;4323
	call por_el_seno		;4324   ; por el seno
	pop af			;4327
	pop de			;4328
	push hl			;4329
	ld e,d			;432a
	call por_el_coseno		;432b   ; por el coseno
	pop de			;432e
	add hl,de			;432f   ; mas
	call redondea		;4330
	ld a,h			;4333
	pop de			;4334
	ret			;4335
redondea:
	ld a,l			;4336
	ld l,000h		;4337
	add a,080h		;4339   ; medio punto o mas sube al siguiente
	ret nc			;433b
	inc h			;433c
	ret			;433d
por_el_coseno:		; El coseno es el seno de un cuarto de vuelta mas alla
	add a,040h		;433e   ; un cuarto de vuelta: 40 (hex.) de 100
por_el_seno:		; E por el seno de A
	push af			;4340
	and 07fh		;4341   ; media vuelta; la otra media es igual, con el signo cambiado
	ld b,000h		;4343   ; dos bytes cada angulo
	rlca			;4345
	rl b		;4346
	ld c,a			;4348   ; la tabla de senos: 100 (hex.) es uno
	ld hl,0437ah		;4349   ; los senos de media vuelta: 128 angulos, y 100 (hex.) es uno
	add hl,bc			;434c
	ld c,(hl)			;434d
	inc hl			;434e
	ld b,(hl)			;434f
	ld d,000h		;4350
	ld hl,00000h		;4352
	ld a,e			;4355
	and a			;4356   ; E, con su signo
	jp p,un_bit_del_seno		;4357
	dec d			;435a
un_bit_del_seno:
	ld a,b			;435b
	or c			;435c
	jp z,pone_el_signo		;435d   ; no quedan bits
	srl b		;4360   ; el bit de mas abajo del seno
	rr c		;4362
	jp nc,L_4368		;4364   ; si esta puesto, suma
	add hl,de			;4367
L_4368:
	sla e		;4368   ; E, el doble para el bit siguiente
	rl d		;436a
	jp un_bit_del_seno		;436c
pone_el_signo:
	pop af			;436f   ; el angulo, otra vez
	and a			;4370
	ret p			;4371   ; de la primera media vuelta
	ld a,l			;4372   ; del otro lado: el signo contrario
	cpl			;4373   ; y del reves, los dos bytes
	ld l,a			;4374
	ld a,h			;4375
	cpl			;4376
	ld h,a			;4377
	inc hl			;4378
	ret			;4379

; ----------------------------------------------------------------------
; DATOS los_senos_de_media_vuelta_128_angulos: Los senos de media vuelta: 128
;   angulos, y 100 (hex.) es uno
;   0x437a..0x447a  (256 bytes)
DATA_los_senos_de_media_vuelta_128_angulos:
	defb 000h,000h,006h,000h,00dh,000h,013h,000h,019h,000h,01fh,000h,026h,000h,02ch,000h	; 437a  ............&.,.
	defb 032h,000h,038h,000h,03eh,000h,044h,000h,04ah,000h,050h,000h,056h,000h,05ch,000h	; 438a  2.8.>.D.J.P.V.\.
	defb 062h,000h,068h,000h,06dh,000h,073h,000h,079h,000h,07eh,000h,084h,000h,089h,000h	; 439a  b.h.m.s.y.~.....
	defb 08eh,000h,093h,000h,098h,000h,09dh,000h,0a2h,000h,0a7h,000h,0ach,000h,0b1h,000h	; 43aa  ................
	defb 0b5h,000h,0b9h,000h,0beh,000h,0c2h,000h,0c6h,000h,0cah,000h,0ceh,000h,0d1h,000h	; 43ba  ................
	defb 0d5h,000h,0d8h,000h,0dch,000h,0dfh,000h,0e2h,000h,0e5h,000h,0e7h,000h,0eah,000h	; 43ca  ................
	defb 0edh,000h,0efh,000h,0f1h,000h,0f3h,000h,0f5h,000h,0f7h,000h,0f8h,000h,0fah,000h	; 43da  ................
	defb 0fbh,000h,0fch,000h,0fdh,000h,0feh,000h,0ffh,000h,0ffh,000h,000h,001h,000h,001h	; 43ea  ................
	defb 000h,001h,000h,001h,000h,001h,0ffh,000h,0ffh,000h,0feh,000h,0fdh,000h,0fch,000h	; 43fa  ................
	defb 0fbh,000h,0fah,000h,0f8h,000h,0f7h,000h,0f5h,000h,0f3h,000h,0f1h,000h,0efh,000h	; 440a  ................
	defb 0edh,000h,0eah,000h,0e7h,000h,0e5h,000h,0e2h,000h,0dfh,000h,0dch,000h,0d8h,000h	; 441a  ................
	defb 0d5h,000h,0d1h,000h,0ceh,000h,0cah,000h,0c6h,000h,0c2h,000h,0beh,000h,0b9h,000h	; 442a  ................
	defb 0b5h,000h,0b1h,000h,0ach,000h,0a7h,000h,0a2h,000h,09dh,000h,098h,000h,093h,000h	; 443a  ................
	defb 08eh,000h,089h,000h,084h,000h,07eh,000h,079h,000h,073h,000h,06dh,000h,068h,000h	; 444a  ......~.y.s.m.h.
	defb 062h,000h,05ch,000h,056h,000h,050h,000h,04ah,000h,044h,000h,03eh,000h,038h,000h	; 445a  b.\.V.P.J.D.>.8.
	defb 032h,000h,02ch,000h,026h,000h,01fh,000h,019h,000h,013h,000h,00dh,000h,006h,000h	; 446a  2.,.&...........

; ----------------------------------------------------------------------
; DATOS sitio_de_trabajo: Sitio de trabajo
;   0x447a..0x4480  (6 bytes)
DATA_sitio_de_trabajo:
	defb 000h,000h,000h,000h,000h,000h	; 447a

; ----------------------------------------------------------------------
; DATOS la_columna_en_la_cara_vieja: La columna en la cara vieja
;   0x4480..0x4481  (1 bytes)
DATA_la_columna_en_la_cara_vieja:
	defb 000h	; 4480

; ----------------------------------------------------------------------
; DATOS la_linea_en_la_cara_vieja: La linea en la cara vieja
;   0x4481..0x4482  (1 bytes)
DATA_la_linea_en_la_cara_vieja:
	defb 000h	; 4481

; ----------------------------------------------------------------------
; DATOS el_angulo: El angulo
;   0x4482..0x4483  (1 bytes)
DATA_el_angulo:
	defb 000h	; 4482

; ----------------------------------------------------------------------
; DATOS la_columna_desde_el_centro: La columna, desde el centro
;   0x4483..0x4484  (1 bytes)
DATA_la_columna_desde_el_centro:
	defb 000h	; 4483

; ----------------------------------------------------------------------
; DATOS la_linea_desde_el_centro: La linea, desde el centro
;   0x4484..0x4485  (1 bytes)
DATA_la_linea_desde_el_centro:
	defb 000h	; 4484

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_izquierda: La columna de la izquierda
;   0x4485..0x4487  (2 bytes)
DATA_la_columna_de_la_izquierda:
	defb 000h,000h	; 4485

; ----------------------------------------------------------------------
; DATOS lo_mas_lejos_que_se_puede_ir: Lo mas lejos que se puede ir
;   0x4487..0x4489  (2 bytes)
DATA_lo_mas_lejos_que_se_puede_ir:
	defb 000h,000h	; 4487

; ----------------------------------------------------------------------
; DATOS columnas_que_faltan: Columnas que faltan
;   0x4489..0x448a  (1 bytes)
DATA_columnas_que_faltan:
	defb 000h	; 4489

; ----------------------------------------------------------------------
; DATOS lineas_que_faltan: Lineas que faltan
;   0x448a..0x448b  (1 bytes)
DATA_lineas_que_faltan:
	defb 000h	; 448a

; ----------------------------------------------------------------------
; DATOS cuantas_columnas: Cuantas columnas
;   0x448b..0x448d  (2 bytes)
DATA_cuantas_columnas:
	defb 000h,000h	; 448b

; ----------------------------------------------------------------------
; DATOS a_donde_va_el_punto: A donde va el punto
;   0x448d..0x448f  (2 bytes)
DATA_a_donde_va_el_punto:
	defb 000h,000h	; 448d

; ----------------------------------------------------------------------
; DATOS el_centro_de_la_cara: El centro de la cara
;   0x448f..0x4491  (2 bytes)
DATA_el_centro_de_la_cara:
	defb 000h,000h	; 448f

; ----------------------------------------------------------------------
; DATOS lo_que_mide_una_linea: Lo que mide una linea
;   0x4491..0x4492  (1 bytes)
DATA_lo_que_mide_una_linea:
	defb 000h	; 4491

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   el mismo programa, mas arriba, y la tabla otra vez
;   0x4492..0x4600  (366 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 042h,02ah,080h,044h,026h,000h,0cbh,07dh,028h,001h,025h,019h,0edh,05bh,08fh,044h	; 4492  B*.D&..}(.%..[.D
	defb 019h,07eh,02ah,08dh,044h,077h,023h,022h,08dh,044h,021h,083h,044h,034h,021h,089h	; 44a2  .~*.Dw#".D!.D4!.
	defb 044h,035h,0c2h,053h,042h,03ah,08bh,044h,077h,03ah,085h,044h,032h,083h,044h,021h	; 44b2  D5.SB:.Dw:.D2.D!
	defb 084h,044h,034h,021h,08ah,044h,035h,0c2h,053h,042h,0c9h,011h,000h,000h,062h,0c3h	; 44c2  .D4!.D5.SB....b.
	defb 0d5h,042h,029h,0b7h,0c8h,01fh,030h,0fah,0ebh,019h,0ebh,0c3h,0d4h,042h,00eh,000h	; 44d2  .B)...0......B..
	defb 0cbh,07fh,028h,003h,0edh,044h,00ch,0cbh,07dh,028h,007h,067h,07dh,0edh,044h,06fh	; 44e2  ..(..D..}(.g}.Do
	defb 07ch,00ch,0cdh,0cdh,042h,079h,0feh,001h,0c0h,0ebh,0cdh,001h,043h,0ebh,0c9h,02bh	; 44f2  |...By......C..+
	defb 07dh,02fh,06fh,07ch,02fh,067h,0c9h,0d5h,0d5h,0f5h,0cdh,03eh,043h,0f1h,0d1h,0e5h	; 4502  }/o|/g.....>C...
	defb 05ah,0cdh,040h,043h,0ebh,0e1h,0afh,0edh,052h,0cdh,036h,043h,07ch,0d1h,0c9h,0d5h	; 4512  Z.@C....R.6C|...
	defb 0d5h,0f5h,0cdh,040h,043h,0f1h,0d1h,0e5h,05ah,0cdh,03eh,043h,0d1h,019h,0cdh,036h	; 4522  ...@C...Z.>C...6
	defb 043h,07ch,0d1h,0c9h,07dh,02eh,000h,0c6h,080h,0d0h,024h,0c9h,0c6h,040h,0f5h,0e6h	; 4532  C|..}.....$..@..
	defb 07fh,006h,000h,007h,0cbh,010h,04fh,021h,07ah,043h,009h,04eh,023h,046h,016h,000h	; 4542  ......O!zC.N#F..
	defb 021h,000h,000h,07bh,0a7h,0f2h,05bh,043h,015h,078h,0b1h,0cah,06fh,043h,0cbh,038h	; 4552  !..{..[C.x..oC.8
	defb 0cbh,019h,0d2h,068h,043h,019h,0cbh,023h,0cbh,012h,0c3h,05bh,043h,0f1h,0a7h,0f0h	; 4562  ...hC..#...[C...
	defb 07dh,02fh,06fh,07ch,02fh,067h,023h,0c9h,000h,000h,006h,000h,00dh,000h,013h,000h	; 4572  }/o|/g#.........
	defb 019h,000h,01fh,000h,026h,000h,02ch,000h,032h,000h,038h,000h,03eh,000h,044h,000h	; 4582  ....&.,.2.8.>.D.
	defb 04ah,000h,050h,000h,056h,000h,05ch,000h,062h,000h,068h,000h,06dh,000h,073h,000h	; 4592  J.P.V.\.b.h.m.s.
	defb 079h,000h,07eh,000h,084h,000h,089h,000h,08eh,000h,093h,000h,098h,000h,09dh,000h	; 45a2  y.~.............
	defb 0a2h,000h,0a7h,000h,0ach,000h,0b1h,000h,0b5h,000h,0b9h,000h,0beh,000h,0c2h,000h	; 45b2  ................
	defb 0c6h,000h,0cah,000h,0ceh,000h,0d1h,000h,0d5h,000h,0d8h,000h,0dch,000h,0dfh,000h	; 45c2  ................
	defb 0e2h,000h,0e5h,000h,0e7h,000h,0eah,000h,0edh,000h,0efh,000h,0f1h,000h,0f3h,000h	; 45d2  ................
	defb 0f5h,000h,0f7h,000h,0f8h,000h,0fah,000h,0fbh,000h,0fch,000h,0fdh,000h,0feh,000h	; 45e2  ................
	defb 0ffh,000h,0ffh,000h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h	; 45f2  ..............
