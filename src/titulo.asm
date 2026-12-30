; ==========================================================================
; Rune Master III - titulo (disco 1, sector 300, se ejecuta en 4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x4137  (311 bytes)
; ======================================================================


empieza:		; Lo carga el arranque del disco 1
	di			;4000
	call 0c800h		;4001   ; quita la interrupcion de cuadro en R#1
	ld sp,0d800h		;4004   ; la pila, en D800
	xor a			;4007
	call que_chips_hay		;4008   ; que chips de sonido hay
	push af			;400b   ; se guarda para despues
	ld hl,(00006h)		;400c   ; el puerto del VDP: hay que copiarlo antes de quitar la BIOS
	ld (0cfaeh),hl		;400f   ; el sector que se lee
	call 0c85dh		;4012   ; la RAM en la pagina 0
	ld hl,(0cfaeh)		;4015   ; el sector que se lee
	ld (00006h),hl		;4018
	ld a,0c3h		;401b   ; un `jp` en 0038: la interrupcion, sin pasar por la BIOS
	ld (00038h),a		;401d
	ld hl,05cfdh		;4020   ; la de aqui
	ld (00039h),hl		;4023
	call 0c860h		;4026   ; vuelve a poner la BIOS
	ld de,08000h		;4029
	ld hl,000e2h		;402c   ; el programa de sonido: sector 0E2, 26 sectores
	ld b,01ah		;402f   ; 26 sectores
	xor a			;4031
	call 0c103h		;4032   ; lee B sectores desde el HL en DE
	call 0c85dh		;4035   ; pone la RAM donde esta la BIOS
	ld hl,08000h		;4038   ; de 8000 a 0100
	ld de,00100h		;403b
	ld bc,03400h		;403e
	ldir		;4041   ; 13312 bytes
	pop af			;4043
	call 00eb7h		;4044   ; los chips que ha encontrado
	ld hl,0d000h		;4047   ; las fichas de los cuatro
	ld de,0d001h		;404a   ; la memoria de trabajo, a cero
	ld bc,007ffh		;404d
	ld (hl),000h		;4050
	ldir		;4052
	call prepara_el_vdp		;4054
	call borra_la_vram		;4057   ; una orden que la pone toda a cero
	ld bc,(00007h)		;405a   ; puerto de escritura del VDP
	inc c			;405e
	ld a,(0f3e0h)		;405f   ; bit 6: enciende la pantalla
	or 040h		;4062
	ld (0f3e0h),a		;4064   ; copia del registro 1 del VDP
	di			;4067
	out (c),a		;4068
	ld a,081h		;406a   ; registro 1: pantalla e interrupcion
	out (c),a		;406c
	ei			;406e
	call 0c803h		;406f   ; la vuelve a poner
	call 00f87h		;4072   ; calla
	ld hl,048aeh		;4075   ; todo en negro
	call 0c833h		;4078   ; pone de golpe los 32 bytes de colores de HL
	call borra_la_vram		;407b   ; una orden que la pone toda a cero
	ld hl,047ceh		;407e   ; el (C) 1991 COMPILE
	call lee_y_coloca		;4081
	ld hl,047d5h		;4084   ; la otra mitad del paisaje
	call lee_y_coloca		;4087
	ld hl,047dch		;408a   ; los tres generales
	call lee_y_coloca		;408d
	ld hl,047f8h		;4090   ; el cartel
	call lee_y_coloca		;4093
	ld hl,047f1h		;4096   ; dibujo del titulo
	call lee_y_coloca		;4099
	ld hl,047eah		;409c   ; dibujo del titulo
	call lee_y_coloca		;409f
	ld hl,047e3h		;40a2   ; dibujo del titulo
	call lee_y_coloca		;40a5
	ld hl,047c7h		;40a8   ; los dibujos del titulo: sector, cuantos, donde y como
	call lee_y_coloca		;40ab
	ld hl,041b3h		;40ae   ; coloca el paisaje
	call 0c806h		;40b1   ; da al VDP la orden de 15 bytes de HL
	ld hl,04137h		;40b4   ; y el aviso de Compile
	call 0c806h		;40b7   ; da al VDP la orden de 15 bytes de HL
	ld a,01eh		;40ba   ; la musica del rotulo
	call 00fc3h		;40bc   ; toca lo que diga A
	xor a			;40bf   ; sin quitar nada: los colores suben del todo
	ld (0d605h),a		;40c0   ; que no cambia en el fundido
	ld hl,0ffffh		;40c3   ; las subranuras
	ld (0d606h),hl		;40c6   ; que colores cambian, un bit cada uno
	ld a,001h		;40c9
	ld hl,048eeh		;40cb   ; los colores del paisaje
	call funde		;40ce
	ld b,078h		;40d1   ; dos segundos
	call espera_b_cuadros		;40d3
	xor a			;40d6
	ld (0d605h),a		;40d7   ; que no cambia en el fundido
	ld a,001h		;40da
	ld hl,048aeh		;40dc   ; todo negro
	call funde		;40df
	ld b,03ch		;40e2   ; un segundo
	call espera_b_cuadros		;40e4
	ld a,001h		;40e7   ; la musica del titulo
	call 00fc3h		;40e9   ; toca lo que diga A
	ld a,080h		;40ec   ; empieza abajo
	ld (04146h),a		;40ee   ; la linea del paisaje
	ld hl,04146h		;40f1   ; la linea del paisaje
	call 0c806h		;40f4   ; da al VDP la orden de 15 bytes de HL
	xor a			;40f7
	ld (0d605h),a		;40f8   ; que no cambia en el fundido
	ld hl,0ffffh		;40fb   ; las subranuras
	ld (0d606h),hl		;40fe   ; que colores cambian, un bit cada uno
	ld a,004h		;4101
	ld hl,048eeh		;4103   ; los colores del paisaje
	call funde		;4106
	ld b,080h		;4109   ; 128 lineas
baja_el_paisaje:
	push bc			;410b
	ld a,b			;410c   ; de una en una
	ld (04146h),a		;410d   ; la linea del paisaje
	call espera_un_cuadro		;4110   ; dos cuadros por linea
	call espera_un_cuadro		;4113
	ld hl,04146h		;4116   ; la linea del paisaje
	call 0c806h		;4119   ; da al VDP la orden de 15 bytes de HL
	pop bc			;411c
	ld a,(0cf48h)		;411d   ; lo que esta apretado
	or a			;4120   ; una tecla se la salta
	jp nz,al_menu		;4121
	djnz baja_el_paisaje		;4124
	ld b,0d2h		;4126
espera_o_tecla:
	call espera_un_cuadro		;4128
	ld a,(0cf48h)		;412b   ; lo que esta apretado
	or a			;412e
	jp nz,al_menu		;412f
	djnz espera_o_tecla		;4132
	jp los_tres_generales		;4134

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_el_paisaje: La orden que coloca el paisaje
;   0x4137..0x4146  (15 bytes)
DATA_la_orden_que_coloca_el_paisaje:
	defb 000h,000h,060h,001h,040h,000h,050h,000h,080h,000h,010h,000h,000h,000h,0d0h	; 4137  ..`.@.P........

; ----------------------------------------------------------------------
; DATOS la_linea_del_paisaje: La linea del paisaje
;   0x4146..0x4155  (15 bytes)
DATA_la_linea_del_paisaje:
	defb 000h,000h,000h,001h,040h,000h,030h,000h,080h,000h,060h,000h,000h,000h,0d0h	; 4146  ....@.0...`....

; ======================================================================
; CODIGO 0x4155..0x41b3  (94 bytes)
; ======================================================================


los_tres_generales:
	xor a			;4155
	ld (0d605h),a		;4156   ; que no cambia en el fundido
	ld a,004h		;4159
	ld hl,048aeh		;415b   ; todo negro
	call funde		;415e
	ld a,003h		;4161   ; la pagina que se ve
	ld (0d602h),a		;4163   ; la pagina que se ensena
	ld a,006h		;4166
	ld (0d605h),a		;4168   ; que no cambia en el fundido
	ld hl,0ffffh		;416b   ; las subranuras
	ld (0d606h),hl		;416e   ; que colores cambian, un bit cada uno
	ld a,005h		;4171
	ld hl,048ceh		;4173   ; los colores de los tres generales
	call funde		;4176
	ld a,002h		;4179   ; los colores, poco a poco
	ld (0d605h),a		;417b   ; que no cambia en el fundido
	ld a,005h		;417e
	ld hl,048ceh		;4180   ; los colores de los tres generales
	call funde		;4183
	xor a			;4186
	ld (0d605h),a		;4187   ; que no cambia en el fundido
	ld a,005h		;418a
	ld hl,048ceh		;418c   ; los colores de los tres generales
	call funde		;418f
	ld hl,041c2h		;4192   ; el dibujo a su sitio
	call 0c806h		;4195   ; da al VDP la orden de 15 bytes de HL
	ld b,03ch		;4198
	call espera_b_cuadros		;419a
	xor a			;419d
	ld (0d602h),a		;419e   ; la pagina que se ensena
	ld b,03ch		;41a1
	call espera_b_cuadros		;41a3
	call sube_el_cartel		;41a6   ; el cartel, que sube
espera_el_titulo:
	ld a,(0cf48h)		;41a9   ; lo que esta apretado
	or a			;41ac
	jp z,espera_el_titulo		;41ad
	jp al_menu		;41b0

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_el_cartel: La orden que borra el cartel
;   0x41b3..0x41c2  (15 bytes)
DATA_la_orden_que_borra_el_cartel:
	defb 000h,000h,000h,003h,000h,000h,000h,002h,000h,001h,0c0h,000h,000h,000h,098h	; 41b3  ...............

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_a_los_tres: La orden que coloca a los tres
;   0x41c2..0x41d1  (15 bytes)
DATA_la_orden_que_coloca_a_los_tres:
	defb 000h,000h,000h,002h,000h,000h,000h,000h,000h,001h,0c0h,000h,000h,000h,0d0h	; 41c2  ...............

; ======================================================================
; CODIGO 0x41d1..0x420a  (57 bytes)
; ======================================================================


sube_el_cartel:		; Tres mil cuatrocientos... de abajo arriba, linea a linea, turnando dos paginas
	ld b,030h		;41d1   ; 48 lineas
L_41D3:
	push bc			;41d3
	ld a,b			;41d4
	and 001h		;41d5   ; en una pagina y en la otra
	rlca			;41d7
	ld (04220h),a		;41d8   ; en que pagina
	xor 002h		;41db
	ld (0d602h),a		;41dd   ; la que se ensena es la que se acaba de pintar
	ld a,031h		;41e0
	sub b			;41e2
	ld (04223h),a		;41e3   ; la linea del cartel
	sub 0f0h		;41e6
	neg		;41e8
	ld (0421bh),a		;41ea   ; cuanto se ve del cartel
	call espera_un_cuadro		;41ed
	ld hl,04219h		;41f0   ; lo que cabe del cartel
	call 0c806h		;41f3   ; da al VDP la orden de 15 bytes de HL
	call espera_un_cuadro		;41f6
	pop bc			;41f9
	ld a,(0cf48h)		;41fa   ; lo que esta apretado
	or a			;41fd
	jp nz,al_menu		;41fe
	djnz L_41D3		;4201
	ld hl,0420ah		;4203   ; la orden que fija el cartel
	call 0c806h		;4206   ; da al VDP la orden de 15 bytes de HL
	ret			;4209

; ----------------------------------------------------------------------
; DATOS la_orden_que_fija_el_cartel: La orden que fija el cartel
;   0x420a..0x4219  (15 bytes)
DATA_la_orden_que_fija_el_cartel:
	defb 040h,000h,0c0h,001h,040h,000h,070h,000h,080h,000h,018h,000h,000h,000h,098h	; 420a  @...@.p........

; ----------------------------------------------------------------------
; DATOS la_orden_que_sube_el_cartel: La orden que sube el cartel
;   0x4219..0x421b  (2 bytes)
DATA_la_orden_que_sube_el_cartel:
	defb 000h,000h	; 4219

; ----------------------------------------------------------------------
; DATOS cuanto_se_ve_del_cartel: Cuanto se ve del cartel
;   0x421b..0x4220  (5 bytes)
DATA_cuanto_se_ve_del_cartel:
	defb 0c0h,002h,000h,000h,088h	; 421b

; ----------------------------------------------------------------------
; DATOS en_que_pagina: En que pagina
;   0x4220..0x4223  (3 bytes)
DATA_en_que_pagina:
	defb 000h,000h,001h	; 4220

; ----------------------------------------------------------------------
; DATOS la_linea_del_cartel: La linea del cartel
;   0x4223..0x4228  (5 bytes)
DATA_la_linea_del_cartel:
	defb 000h,000h,000h,000h,0e0h	; 4223

; ======================================================================
; CODIGO 0x4228..0x452a  (770 bytes)
; ======================================================================


al_menu:
	ld a,014h		;4228   ; ruido de aceptar
	call 00fc3h		;422a   ; toca lo que diga A
	ld a,002h		;422d   ; la musica de elegir
	call 00fc3h		;422f   ; toca lo que diga A
menu_de_historias:		; Las tres, cada una con su disco
	xor a			;4232
	ld (0d605h),a		;4233   ; que no cambia en el fundido
	ld a,001h		;4236
	ld hl,048aeh		;4238   ; todo negro
	call funde		;423b
	xor a			;423e
	ld (0d602h),a		;423f   ; la pagina que se ensena
L_4242:
	ld hl,053fdh		;4242   ; el dibujo del menu ya esta en la VRAM: se compone por casillas
	ld de,00003h		;4245
	call compone_con_casillas		;4248
	ld hl,053b6h		;424b   ; que hay que elegir
	ld e,048h		;424e
	ld d,020h		;4250
	call 0c854h		;4252   ; escribe el texto de HL en la columna E y la linea D
	ld a,001h		;4255
	ld (0d600h),a		;4257   ; la opcion senalada
ilumina_la_opcion:		; El color de la elegida cambia; los demas, no
	ld a,(0d600h)		;425a   ; la opcion senalada
	dec a			;425d   ; 32 bytes de colores cada una
	add a,a			;425e
	add a,a			;425f
	add a,a			;4260
	add a,a			;4261
	add a,a			;4262
	ld hl,0490eh		;4263   ; los colores del menu, uno por opcion
	add a,l			;4266
	ld l,a			;4267
	jr nc,L_426B		;4268
	inc h			;426a
L_426B:
	ld a,001h		;426b
	call funde		;426d
espera_la_historia:
	call espera_un_cuadro		;4270
	ld a,(0cf48h)		;4273   ; lo que esta apretado
	bit 0,a		;4276   ; arriba
	jr nz,historia_anterior		;4278
	bit 1,a		;427a   ; abajo
	jr nz,historia_siguiente		;427c
	bit 4,a		;427e   ; la barra
	jr z,espera_la_historia		;4280
	ld a,014h		;4282   ; ruido de aceptar
	call 00fc3h		;4284   ; toca lo que diga A
	ld a,(0d600h)		;4287   ; la opcion senalada
	dec a			;428a
	ld (0d601h),a		;428b   ; que historia: 0, 1 o 2
	call pide_el_disco		;428e   ; que este metido su disco
	jp c,menu_de_historias		;4291   ; las tres, cada una con su disco
	jp menu_de_partida		;4294   ; empezar de nuevo o seguir la guardada
historia_anterior:
	ld a,013h		;4297   ; ruido de mover la flecha
	call 00fc3h		;4299   ; toca lo que diga A
	ld a,(0d600h)		;429c   ; la opcion senalada
	dec a			;429f
	jr nz,L_42A4		;42a0
	ld a,003h		;42a2
L_42A4:
	ld (0d600h),a		;42a4   ; la opcion senalada
	jp ilumina_la_opcion		;42a7   ; el color de la elegida cambia; los demas, no
historia_siguiente:
	ld a,013h		;42aa   ; ruido de mover la flecha
	call 00fc3h		;42ac   ; toca lo que diga A
	ld a,(0d600h)		;42af   ; la opcion senalada
	cp 003h		;42b2
	jr nz,L_42B7		;42b4
	xor a			;42b6
L_42B7:
	inc a			;42b7
	ld (0d600h),a		;42b8   ; la opcion senalada
	jp ilumina_la_opcion		;42bb   ; el color de la elegida cambia; los demas, no
menu_de_partida:		; Empezar de nuevo o seguir la guardada
	ld a,014h		;42be   ; ruido de aceptar
	call 00fc3h		;42c0   ; toca lo que diga A
	ld hl,056fdh		;42c3   ; el menu de empezar o seguir
	ld de,00003h		;42c6
	call compone_con_casillas		;42c9
	ld a,001h		;42cc
	ld (0d600h),a		;42ce   ; la opcion senalada
L_42D1:
	ld a,(0d600h)		;42d1   ; la opcion senalada
	dec a			;42d4
	add a,a			;42d5
	add a,a			;42d6
	add a,a			;42d7
	add a,a			;42d8
	add a,a			;42d9
	ld hl,0490eh		;42da   ; los colores del menu, uno por opcion
	add a,l			;42dd
	ld l,a			;42de
	jr nc,L_42E2		;42df
	inc h			;42e1
L_42E2:
	ld a,001h		;42e2
	call funde		;42e4
espera_la_partida:
	call espera_un_cuadro		;42e7
	ld a,(0cf48h)		;42ea   ; lo que esta apretado
	bit 0,a		;42ed   ; arriba
	jr nz,la_otra		;42ef
	bit 1,a		;42f1   ; bit 1: que diga que no
	jr nz,la_otra		;42f3
	bit 5,a		;42f5   ; SHIFT: atras
	jp nz,L_4242		;42f7
	bit 4,a		;42fa   ; la barra
	jr z,espera_la_partida		;42fc
	ld a,(0d600h)		;42fe   ; la opcion senalada
	cp 002h		;4301
	jr c,menu_de_jugadores		;4303
	jp sigue_la_partida		;4305   ; la guardada
la_otra:
	ld a,013h		;4308   ; ruido de mover la flecha
	call 00fc3h		;430a   ; toca lo que diga A
	ld a,(0d600h)		;430d   ; la opcion senalada
	xor 003h		;4310   ; 3 menos la que era
	ld (0d600h),a		;4312   ; la opcion senalada
	jp L_42D1		;4315
menu_de_jugadores:
	ld a,014h		;4318   ; ruido de aceptar
	call 00fc3h		;431a   ; toca lo que diga A
	ld hl,059fdh		;431d   ; el menu de cuantos juegan
	ld de,00003h		;4320
	call compone_con_casillas		;4323
	ld a,001h		;4326
	ld (0d600h),a		;4328   ; la opcion senalada
L_432B:
	ld a,(0d600h)		;432b   ; la opcion senalada
	dec a			;432e
	add a,a			;432f
	add a,a			;4330
	add a,a			;4331
	add a,a			;4332
	add a,a			;4333
	ld hl,0490eh		;4334   ; los colores del menu, uno por opcion
	add a,l			;4337
	ld l,a			;4338
	jr nc,L_433C		;4339
	inc h			;433b
L_433C:
	ld a,001h		;433c
	call funde		;433e
espera_los_jugadores:
	call espera_un_cuadro		;4341
	ld a,(0cf48h)		;4344   ; lo que esta apretado
	bit 0,a		;4347   ; arriba
	jr nz,uno_menos		;4349
	bit 1,a		;434b   ; bit 1: que diga que no
	jr nz,uno_mas		;434d
	bit 5,a		;434f   ; SHIFT: atras
	jp nz,menu_de_partida		;4351   ; empezar de nuevo o seguir la guardada
	bit 4,a		;4354   ; la barra
	jr z,espera_los_jugadores		;4356
	jp elige_los_heroes		;4358
uno_menos:
	ld a,013h		;435b   ; ruido de mover la flecha
	call 00fc3h		;435d   ; toca lo que diga A
	ld a,(0d600h)		;4360   ; la opcion senalada
	dec a			;4363
	jr nz,L_4368		;4364
	ld a,004h		;4366
L_4368:
	ld (0d600h),a		;4368   ; la opcion senalada
	jp L_432B		;436b
uno_mas:
	ld a,013h		;436e   ; ruido de mover la flecha
	call 00fc3h		;4370   ; toca lo que diga A
	ld a,(0d600h)		;4373   ; la opcion senalada
	cp 004h		;4376
	jr nz,L_437B		;4378
	xor a			;437a
L_437B:
	inc a			;437b
	ld (0d600h),a		;437c   ; la opcion senalada
	jp L_432B		;437f
elige_los_heroes:
	call pide_el_disco		;4382   ; lee el sector 0 y mira su numero
	jp c,menu_de_jugadores		;4385
	ld hl,047ffh		;4388   ; las caras de los cuatro
	ld a,(0d601h)		;438b   ; que historia es: 0, 1 o 2
	call palabra_a		;438e
	call lee_y_coloca		;4391
	ld hl,0481ah		;4394   ; las caras de los heroes 3 y 4
	ld a,(0d601h)		;4397   ; que historia es: 0, 1 o 2
	call palabra_a		;439a
	call lee_y_coloca		;439d
	ld hl,04563h		;43a0   ; la orden que borra la pantalla
	call 0c806h		;43a3   ; da al VDP la orden de 15 bytes de HL
	ld hl,0498eh		;43a6   ; los colores de elegir heroe
	call 0c833h		;43a9   ; pone de golpe los 32 bytes de colores de HL
	ld bc,00400h		;43ac   ; los cuatro marcos
	ld hl,0452ah		;43af   ; donde va cada heroe
pinta_un_heroe:
	push bc			;43b2
	ld a,(hl)			;43b3
	inc hl			;43b4
	ld (0453ah),a		;43b5   ; la columna donde va
	ld (04549h),a		;43b8   ; la columna donde va
	add a,020h		;43bb
	ld (04558h),a		;43bd   ; la cara
	ld a,(hl)			;43c0
	inc hl			;43c1
	ld (0453ch),a		;43c2   ; la linea donde va
	add a,038h		;43c5
	ld (0454bh),a		;43c7   ; la linea donde va
	ld (0455ah),a		;43ca   ; la linea donde va
	push hl			;43cd
	ld a,c			;43ce   ; el nombre, debajo
	ld l,038h		;43cf
	call 0c84bh		;43d1   ; 56 lineas cada cara
	ld a,e			;43d4
	ld (04538h),a		;43d5   ; su linea en la lamina
	add a,010h		;43d8
	ld (04547h),a		;43da   ; su linea en la lamina
	add a,010h		;43dd
	ld (04556h),a		;43df   ; su linea en la lamina
	ld hl,04536h		;43e2   ; la orden que pinta la cara
	call 0c806h		;43e5   ; da al VDP la orden de 15 bytes de HL
	ld hl,04545h		;43e8   ; la orden de medio nombre
	call 0c806h		;43eb   ; da al VDP la orden de 15 bytes de HL
	ld hl,04554h		;43ee   ; la orden del otro medio nombre
	call 0c806h		;43f1   ; da al VDP la orden de 15 bytes de HL
	pop hl			;43f4
	pop bc			;43f5
	inc c			;43f6
	djnz pinta_un_heroe		;43f7
	ld hl,00000h		;43f9   ; aun no hay nadie elegido
	ld (04532h),hl		;43fc   ; que heroe ha cogido cada uno
	ld (04534h),hl		;43ff   ; los dos ultimos
	ld a,(0d600h)		;4402   ; cuantas personas juegan
	ld (0d0f0h),a		;4405   ; cuantas personas juegan
	ld b,a			;4408
	xor a			;4409
	ld (0d600h),a		;440a   ; la opcion senalada
elige_uno:
	push bc			;440d
mueve_la_flecha:
	ld a,0c0h		;440e
	ld (04580h),a		;4410   ; si se pinta o se borra
	ld hl,04572h		;4413   ; la orden que pinta la flecha
	call 0c806h		;4416   ; da al VDP la orden de 15 bytes de HL
	ld a,(0d600h)		;4419   ; la opcion senalada
	ld hl,0452ah		;441c   ; donde va cada heroe
	call palabra_a		;441f
	ld a,h			;4422
	add a,038h		;4423
	ld (04578h),a		;4425   ; la linea de la flecha
	ld a,l			;4428
	sub 008h		;4429
	ld (04576h),a		;442b   ; la columna de la flecha
	ld a,0d0h		;442e   ; la flecha, a la izquierda de la cara
	ld (04580h),a		;4430   ; si se pinta o se borra
	ld hl,04572h		;4433   ; la orden que pinta la flecha
	call 0c806h		;4436   ; da al VDP la orden de 15 bytes de HL
espera_el_heroe:
	call espera_un_cuadro		;4439
	ld a,(0cf49h)		;443c   ; lo que se acaba de apretar
	bit 0,a		;443f   ; arriba
	jr nz,cambia_de_fila		;4441
	bit 1,a		;4443   ; bit 1: que diga que no
	jr nz,cambia_de_fila		;4445
	bit 2,a		;4447   ; izquierda: la opcion de antes
	jr nz,cambia_de_columna		;4449
	bit 3,a		;444b   ; derecha
	jr nz,cambia_de_columna		;444d
	bit 4,a		;444f   ; la barra
	jr z,espera_el_heroe		;4451
	ld a,(0d600h)		;4453   ; la opcion senalada
	inc a			;4456   ; que no lo tenga ya otro
	ld b,004h		;4457
	ld hl,04532h		;4459   ; que heroe ha cogido cada uno
L_445C:
	cp (hl)			;445c
	jr z,espera_el_heroe		;445d
	inc hl			;445f
	djnz L_445C		;4460
	jp lo_coge		;4462
cambia_de_fila:
	ld a,013h		;4465   ; ruido de mover la flecha
	call 00fc3h		;4467   ; toca lo que diga A
	ld a,(0d600h)		;446a   ; la opcion senalada
	xor 002h		;446d
	ld (0d600h),a		;446f   ; la opcion senalada
	jp mueve_la_flecha		;4472
cambia_de_columna:
	ld a,013h		;4475   ; ruido de mover la flecha
	call 00fc3h		;4477   ; toca lo que diga A
	ld a,(0d600h)		;447a   ; la opcion senalada
	xor 001h		;447d
	ld (0d600h),a		;447f   ; la opcion senalada
	jp mueve_la_flecha		;4482
lo_coge:
	ld a,014h		;4485   ; ruido de aceptar
	call 00fc3h		;4487   ; toca lo que diga A
	ld a,(0d600h)		;448a   ; la opcion senalada
	ld hl,0452ah		;448d   ; donde va cada heroe
	call palabra_a		;4490
	ld a,h			;4493
	add a,038h		;4494
	ld d,a			;4496
	ld e,l			;4497
	ld a,(0d0f0h)		;4498   ; escribe PLAYER 1 encima, 2, 3 o 4
	pop bc			;449b
	sub b			;449c
	push af			;449d
	push bc			;449e
	ld hl,04581h		;449f   ; «PLAYER 1» a «PLAYER 4»
	call palabra_a		;44a2
	call 0c854h		;44a5   ; escribe el texto de HL en la columna E y la linea D
	pop bc			;44a8   ; en que orden
	pop af			;44a9
	ld hl,04532h		;44aa   ; que heroe ha cogido cada uno
	add a,l			;44ad
	ld l,a			;44ae
	jr nc,L_44B2		;44af
	inc h			;44b1
L_44B2:
	ld a,(0d600h)		;44b2   ; la opcion senalada
	inc a			;44b5
	ld (hl),a			;44b6
	dec b			;44b7
	jp nz,elige_uno		;44b8
	ld a,0c0h		;44bb
	ld (04580h),a		;44bd   ; si se pinta o se borra
	ld hl,04572h		;44c0   ; la orden que pinta la flecha
	call 0c806h		;44c3   ; da al VDP la orden de 15 bytes de HL
reparte_los_demas:		; Los que nadie ha querido los lleva el ordenador
	ld a,001h		;44c6
busca_un_hueco:
	ld bc,(0d0efh)		;44c8   ; lo de antes de las personas que juegan
	ld hl,04532h		;44cc   ; que heroe ha cogido cada uno
L_44CF:
	cp (hl)			;44cf
	jr z,siguiente_heroe		;44d0
	inc hl			;44d2
	djnz L_44CF		;44d3
	push af			;44d5
L_44D6:
	ld a,(hl)			;44d6   ; el primer sitio libre
	inc hl			;44d7
	or a			;44d8
	jr nz,L_44D6		;44d9
	dec hl			;44db
	pop af			;44dc
	ld (hl),a			;44dd
siguiente_heroe:
	inc a			;44de
	cp 005h		;44df
	jr c,busca_un_hueco		;44e1
	ld b,004h		;44e3   ; y ahora, sus fichas
	ld de,0d000h		;44e5   ; las fichas de los cuatro
copia_una_ficha:
	push bc			;44e8
	push de			;44e9
	ld a,004h		;44ea
	sub b			;44ec
	ld hl,04532h		;44ed   ; que heroe ha cogido cada uno
	call byte_a		;44f0
	dec a			;44f3
	add a,a			;44f4   ; 48 bytes cada una
	add a,a			;44f5
	add a,a			;44f6
	add a,a			;44f7
	ld c,a			;44f8
	add a,a			;44f9
	add a,c			;44fa
	push af			;44fb
	ld a,(0d601h)		;44fc   ; que historia es: 0, 1 o 2
	ld hl,04c02h		;44ff   ; las cuatro de esta historia
	call palabra_a		;4502
	pop af			;4505
	add a,l			;4506
	ld l,a			;4507
	jr nc,L_450B		;4508
	inc h			;450a
L_450B:
	pop de			;450b
	ld bc,00030h		;450c
	ldir		;450f   ; a D000, en el orden de los turnos
	inc a			;4511
	pop bc			;4512
	djnz copia_una_ficha		;4513
	ld hl,0d0f2h		;4515   ; los generales que ya estan con alguien
	ld de,0d0f3h		;4518
	ld bc,00015h		;451b
	ld (hl),000h		;451e
	ldir		;4520
	ld a,001h		;4522
	ld (0d0f1h),a		;4524   ; empieza el primero
	jp carga_la_historia		;4527

; ----------------------------------------------------------------------
; DATOS donde_va_cada_heroe: Donde va cada heroe
;   0x452a..0x4532  (8 bytes)
DATA_donde_va_cada_heroe:
	defb 030h,018h,090h,018h,030h,068h,090h,068h	; 452a  0...0h.h

; ----------------------------------------------------------------------
; DATOS que_heroe_ha_cogido_cada_uno: Que heroe ha cogido cada uno
;   0x4532..0x4534  (2 bytes)
DATA_que_heroe_ha_cogido_cada_uno:
	defb 000h,000h	; 4532

; ----------------------------------------------------------------------
; DATOS los_dos_ultimos: Los dos ultimos
;   0x4534..0x4536  (2 bytes)
DATA_los_dos_ultimos:
	defb 000h,000h	; 4534

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_cara: La orden que pinta la cara
;   0x4536..0x4538  (2 bytes)
DATA_la_orden_que_pinta_la_cara:
	defb 000h,000h	; 4536

; ----------------------------------------------------------------------
; DATOS su_linea_en_la_lamina: Su linea en la lamina
;   0x4538..0x453a  (2 bytes)
DATA_su_linea_en_la_lamina:
	defb 000h,003h	; 4538

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va: La columna donde va
;   0x453a..0x453c  (2 bytes)
DATA_la_columna_donde_va:
	defb 000h,000h	; 453a

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va: La linea donde va
;   0x453c..0x4545  (9 bytes)
DATA_la_linea_donde_va:
	defb 000h,000h,038h,000h,038h,000h,000h,000h,0d0h	; 453c  ..8.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_medio_nombre: La orden de medio nombre
;   0x4545..0x4547  (2 bytes)
DATA_la_orden_de_medio_nombre:
	defb 0e0h,000h	; 4545

; ----------------------------------------------------------------------
; DATOS su_linea_en_la_lamina_4547: Su linea en la lamina
;   0x4547..0x4549  (2 bytes)
DATA_su_linea_en_la_lamina_4547:
	defb 000h,003h	; 4547

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va_4549: La columna donde va
;   0x4549..0x454b  (2 bytes)
DATA_la_columna_donde_va_4549:
	defb 000h,000h	; 4549

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va_454B: La linea donde va
;   0x454b..0x4554  (9 bytes)
DATA_la_linea_donde_va_454B:
	defb 000h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 454b  .. ......

; ----------------------------------------------------------------------
; DATOS la_orden_del_otro_medio_nombre: La orden del otro medio nombre
;   0x4554..0x4556  (2 bytes)
DATA_la_orden_del_otro_medio_nombre:
	defb 0e0h,000h	; 4554

; ----------------------------------------------------------------------
; DATOS su_linea_en_la_lamina_4556: Su linea en la lamina
;   0x4556..0x4558  (2 bytes)
DATA_su_linea_en_la_lamina_4556:
	defb 000h,003h	; 4556

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va_4558: La columna donde va
;   0x4558..0x455a  (2 bytes)
DATA_la_columna_donde_va_4558:
	defb 000h,000h	; 4558

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va_455A: La linea donde va
;   0x455a..0x4563  (9 bytes)
DATA_la_linea_donde_va_455A:
	defb 000h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 455a  .. ......

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_pantalla: La orden que borra la pantalla
;   0x4563..0x4572  (15 bytes)
DATA_la_orden_que_borra_la_pantalla:
	defb 000h,000h,000h,000h,008h,000h,008h,000h,0f0h,000h,0b0h,000h,000h,000h,0c0h	; 4563  ...............

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha: La orden que pinta la flecha
;   0x4572..0x4576  (4 bytes)
DATA_la_orden_que_pinta_la_flecha:
	defb 020h,000h,0c0h,000h	; 4572

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_flecha: La columna de la flecha
;   0x4576..0x4578  (2 bytes)
DATA_la_columna_de_la_flecha:
	defb 020h,000h	; 4576

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_flecha: La linea de la flecha
;   0x4578..0x4580  (8 bytes)
DATA_la_linea_de_la_flecha:
	defb 050h,000h,008h,000h,008h,000h,000h,000h	; 4578  P.......

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra: Si se pinta o se borra
;   0x4580..0x4581  (1 bytes)
DATA_si_se_pinta_o_se_borra:
	defb 0d0h	; 4580

; ----------------------------------------------------------------------
; DATOS player_1_a_player_4: «PLAYER 1» a «PLAYER 4»
;   0x4581..0x45d1  (80 bytes)
DATA_player_1_a_player_4:
	defb 089h,045h,09bh,045h,0adh,045h,0bfh,045h,050h,04ch,041h,059h,045h,052h,031h,020h	; 4581  .E.E.E.EPLAYER1 
	defb 040h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh,050h,04ch,041h,059h,045h,052h	; 4591  @        .PLAYER
	defb 032h,020h,040h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh,050h,04ch,041h,059h	; 45a1  2 @        .PLAY
	defb 045h,052h,033h,020h,040h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh,050h,04ch	; 45b1  ER3 @        .PL
	defb 041h,059h,045h,052h,034h,020h,040h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 45c1  AYER4 @        .

; ======================================================================
; CODIGO 0x45d1..0x46b6  (229 bytes)
; ======================================================================


sigue_la_partida:
	xor a			;45d1
	ld (0d605h),a		;45d2   ; que no cambia en el fundido
	ld a,002h		;45d5
	ld hl,048aeh		;45d7   ; todo negro
	call funde		;45da
	call 00f87h		;45dd   ; calla
	call pide_el_disco		;45e0   ; lee el sector 0 y mira su numero
	jp c,menu_de_partida		;45e3   ; no esta el disco
	ld hl,047ffh		;45e6   ; las caras de los heroes 1 y 2
	ld a,(0d601h)		;45e9   ; que historia es: 0, 1 o 2
	call palabra_a		;45ec
	call lee_y_coloca		;45ef
	ld hl,0481ah		;45f2   ; las caras de los heroes 3 y 4
	ld a,(0d601h)		;45f5   ; que historia es: 0, 1 o 2
	call palabra_a		;45f8
	call lee_y_coloca		;45fb
	ld hl,047bfh		;45fe   ; los sectores 591 y 592, sin descomprimir
	call lee_y_coloca		;4601
	ld hl,08000h		;4604   ; los 512 primeros bytes: las cuatro fichas y el dia
	ld de,0d000h		;4607   ; las fichas de los cuatro
	ld bc,00200h		;460a
	ldir		;460d   ; 512 bytes
carga_la_historia:
	xor a			;460f
	ld (0d605h),a		;4610   ; que no cambia en el fundido
	ld a,002h		;4613
	ld hl,048aeh		;4615   ; todo negro
	call funde		;4618
	call 00f87h		;461b   ; calla
	call prepara_los_dados		;461e   ; los dibujos de los dados, para los sprites, y sus colores
	ld hl,04850h		;4621   ; las baldosas
	ld a,(0d601h)		;4624   ; que historia es: 0, 1 o 2
	call palabra_a		;4627
	call lee_y_coloca		;462a
	ld hl,0486bh		;462d   ; el mapa
	ld a,(0d601h)		;4630   ; que historia es: 0, 1 o 2
	call palabra_a		;4633
	call lee_y_coloca		;4636
	call ordena_el_mapa		;4639   ; el mapa viene por pantallas de 16 por 16; lo deja por filas de 32
	ld hl,04887h		;463c   ; el marco de la pantalla
	ld a,(0d601h)		;463f   ; que historia es: 0, 1 o 2
	call palabra_a		;4642
	call lee_y_coloca		;4645
	ld hl,04835h		;4648   ; las piezas de las caras de los generales
	ld a,(0d601h)		;464b   ; que historia es: 0, 1 o 2
	call palabra_a		;464e
	call lee_y_coloca		;4651
	ld hl,cargador		;4654   ; el cargador, a 8000: va a pisar esto
	ld de,08000h		;4657
	ld bc,00010h		;465a
	ldir		;465d   ; 16 bytes
	call 0c860h		;465f   ; vuelve a poner la BIOS
	jp 08000h		;4662
cargador:		; Se copia a 8000 y se ejecuta alli
	ld hl,00010h		;4665   ; sector 10: el programa de la historia
	ld de,04000h		;4668
	ld bc,020ffh		;466b   ; 32 sectores
	xor a			;466e
	call 0c109h		;466f   ; lee sectores en la ranura que diga C
	jp empieza		;4672
pide_el_disco:		; Lee el sector 0 y mira su numero. Con acarreo si se ha apretado SHIFT
	ld hl,047b7h		;4675   ; el sector 0, para mirar el disco
	call lee_y_coloca		;4678
	ld a,(0d601h)		;467b   ; que historia es: 0, 1 o 2
	ld hl,046b6h		;467e   ; el numero de cada disco: 1, 2 y 3
	call byte_a		;4681
	ld hl,08005h		;4684   ; el sexto byte: el numero del disco, 1, 2 o 3
	cp (hl)			;4687
	ret z			;4688
	ld a,(0d601h)		;4689   ; que historia es: 0, 1 o 2
	inc a			;468c
	ld hl,053aeh		;468d   ; «Mete el disco n»
	call palabra_a		;4690
	ld e,048h		;4693
	ld d,020h		;4695
	call 0c854h		;4697   ; escribe el texto de HL en la columna E y la linea D
espera_el_disco:
	call espera_un_cuadro		;469a
	ld a,(0cf48h)		;469d   ; lo que esta apretado
	bit 4,a		;46a0   ; la barra
	jp nz,pide_el_disco		;46a2   ; lee el sector 0 y mira su numero
	bit 5,a		;46a5   ; SHIFT: lo deja
	jp z,espera_el_disco		;46a7
	ld hl,053b6h		;46aa   ; «Elige la historia»
	ld e,048h		;46ad
	ld d,020h		;46af
	call 0c854h		;46b1   ; escribe el texto de HL en la columna E y la linea D
	scf			;46b4
	ret			;46b5

; ----------------------------------------------------------------------
; DATOS el_numero_de_cada_disco_1_2: El numero de cada disco: 1, 2 y 3
;   0x46b6..0x46b9  (3 bytes)
DATA_el_numero_de_cada_disco_1_2:
	defb 031h,032h,033h	; 46b6

; ======================================================================
; CODIGO 0x46b9..0x46fc  (67 bytes)
; ======================================================================


prepara_el_vdp:
	di			;46b9
	ld bc,(00007h)		;46ba   ; puerto de escritura del VDP
	inc c			;46be
	ld a,006h		;46bf
	ld (0f3dfh),a		;46c1   ; R#0: SCREEN 5
	out (c),a		;46c4
	ld a,080h		;46c6   ; registro 0: modo de pantalla
	out (c),a		;46c8
	ld a,002h		;46ca
	ld (0f3e0h),a		;46cc   ; R#1: apagada
	out (c),a		;46cf
	ld a,081h		;46d1   ; registro 1: pantalla e interrupcion
	out (c),a		;46d3
	ld a,(0ffe7h)		;46d5   ; copia del registro 8 del VDP
	and 018h		;46d8   ; R#8: sin sprites
	or 002h		;46da
	ld (0ffe7h),a		;46dc   ; copia del registro 8 del VDP
	out (c),a		;46df
	ld a,088h		;46e1   ; registro 8: sprites
	out (c),a		;46e3
	ld a,(0ffe8h)		;46e5   ; copia del registro 9 del VDP
	and 077h		;46e8   ; R#9: 192 lineas, a 60 Hz
	ld (0ffe8h),a		;46ea   ; copia del registro 9 del VDP
	out (c),a		;46ed
	ld a,089h		;46ef   ; registro 9: lineas y cuadros por segundo
	out (c),a		;46f1
	ld hl,046fch		;46f3   ; y los demas, de una lista
	ld b,(hl)			;46f6
	inc hl			;46f7
	otir		;46f8
	ei			;46fa
	ret			;46fb

; ----------------------------------------------------------------------
; DATOS los_registros_16_a_23_y_1: Los registros 16 a 23 y 1 a 7
;   0x46fc..0x470d  (17 bytes)
DATA_los_registros_16_a_23_y_1:
	defb 010h,01fh,082h,0f7h,085h,003h,08bh,03eh,086h,000h,087h,000h,097h,0e5h,093h,000h	; 46fc  .......>........
	defb 0aeh	; 470c

; ======================================================================
; CODIGO 0x470d..0x4713  (6 bytes)
; ======================================================================


borra_la_vram:		; Una orden que la pone toda a cero
	ld hl,04713h		;470d   ; la orden que borra la VRAM
	jp 0c806h		;4710   ; da al VDP la orden de 15 bytes de HL

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_vram: La orden que borra la VRAM
;   0x4713..0x4722  (15 bytes)
DATA_la_orden_que_borra_la_vram:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,004h,000h,000h,0c0h	; 4713  ...............

; ======================================================================
; CODIGO 0x4722..0x4779  (87 bytes)
; ======================================================================


byte_a:		; A = el byte A de la tabla HL
	add a,l			;4722
	ld l,a			;4723
	jr nc,L_4727		;4724
	inc h			;4726
L_4727:
	ld a,(hl)			;4727
	ret			;4728
palabra_a:		; HL = la palabra A de la tabla
	add a,a			;4729
	jr nc,L_472D		;472a
	inc h			;472c
L_472D:
	add a,l			;472d
	ld l,a			;472e
	jr nc,L_4732		;472f
	inc h			;4731
L_4732:
	ld a,(hl)			;4732
	inc hl			;4733
	ld h,(hl)			;4734
	ld l,a			;4735
	ret			;4736
compone_con_casillas:		; HL = 32 por 24 casillas de 8 por 8; DE = de que pagina a que pagina
	ld a,e			;4737
	ld (0477ch),a		;4738   ; de que pagina
	ld a,d			;473b
	ld (04780h),a		;473c   ; a que pagina
	ld c,000h		;473f
	ld b,018h		;4741   ; 24 filas
	xor a			;4743
una_fila_de_casillas:
	ld (0477fh),a		;4744   ; la linea donde va
	push bc			;4747
	xor a			;4748
una_casilla:
	ld (0477dh),a		;4749   ; la columna donde va
	push af			;474c
	ld c,(hl)			;474d
	ld a,c			;474e
	and 01fh		;474f   ; la columna en la lamina
	add a,a			;4751
	add a,a			;4752
	add a,a			;4753
	ld (04779h),a		;4754   ; la orden que copia una casilla
	ld a,c			;4757
	and 0e0h		;4758   ; y la fila
	rrca			;475a
	rrca			;475b
	add a,0c0h		;475c
	ld (0477bh),a		;475e   ; la linea en la lamina
	push hl			;4761
	push de			;4762
	ld hl,04779h		;4763   ; la orden que copia una casilla
	call 0c806h		;4766   ; da al VDP la orden de 15 bytes de HL
	pop de			;4769
	pop hl			;476a
	inc hl			;476b
	pop af			;476c
	add a,008h		;476d
	jr nc,una_casilla		;476f
	pop bc			;4771
	ld a,c			;4772
	add a,008h		;4773
	ld c,a			;4775
	djnz una_fila_de_casillas		;4776
	ret			;4778

; ----------------------------------------------------------------------
; DATOS la_orden_que_copia_una_casilla: La orden que copia una casilla
;   0x4779..0x477b  (2 bytes)
DATA_la_orden_que_copia_una_casilla:
	defb 000h,000h	; 4779

; ----------------------------------------------------------------------
; DATOS la_linea_en_la_lamina: La linea en la lamina
;   0x477b..0x477c  (1 bytes)
DATA_la_linea_en_la_lamina:
	defb 000h	; 477b

; ----------------------------------------------------------------------
; DATOS de_que_pagina: De que pagina
;   0x477c..0x477d  (1 bytes)
DATA_de_que_pagina:
	defb 002h	; 477c

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va_477D: La columna donde va
;   0x477d..0x477f  (2 bytes)
DATA_la_columna_donde_va_477D:
	defb 000h,000h	; 477d

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va_477F: La linea donde va
;   0x477f..0x4780  (1 bytes)
DATA_la_linea_donde_va_477F:
	defb 000h	; 477f

; ----------------------------------------------------------------------
; DATOS a_que_pagina: A que pagina
;   0x4780..0x4788  (8 bytes)
DATA_a_que_pagina:
	defb 000h,008h,000h,008h,000h,000h,000h,0d0h	; 4780  ........

; ======================================================================
; CODIGO 0x4788..0x47b7  (47 bytes)
; ======================================================================


lee_y_coloca:		; HL = sector, cuantos, donde va y que se hace con ello
	push hl			;4788
	call 0c800h		;4789   ; quita la interrupcion de cuadro en R#1
	pop ix		;478c
	ld l,(ix+000h)		;478e   ; el sector
	ld h,(ix+001h)		;4791
	ld b,(ix+002h)		;4794   ; cuantos sectores
	ld de,08000h		;4797
	push ix		;479a
L_479C:
	xor a			;479c
	call 0c103h		;479d   ; lee B sectores desde el HL en DE
	jr c,L_479C		;47a0   ; si falla, otra vez
	call 0c85dh		;47a2   ; pone la RAM donde esta la BIOS
	call 0c803h		;47a5   ; la vuelve a poner
	pop ix		;47a8
	ld e,(ix+003h)		;47aa   ; donde va en la VRAM
	ld d,(ix+004h)		;47ad
	ld l,(ix+005h)		;47b0   ; y la rutina que lo pone
	ld h,(ix+006h)		;47b3
	jp (hl)			;47b6   ; salta ahi

; ----------------------------------------------------------------------
; DATOS el_sector_0_para_mirar_el_disco: El sector 0, para mirar el disco
;   0x47b7..0x47be  (7 bytes)
DATA_el_sector_0_para_mirar_el_disco:
	defb 000h,000h,001h,000h,000h,0beh,047h	; 47b7

; ======================================================================
; CODIGO 0x47be..0x47bf  (1 bytes)
; ======================================================================


solo_leer:
	ret			;47be

; ----------------------------------------------------------------------
; DATOS la_partida_guardada: La partida guardada
;   0x47bf..0x47c6  (7 bytes)
DATA_la_partida_guardada:
	defb 091h,005h,001h,000h,000h,0c6h,047h	; 47bf

; ======================================================================
; CODIGO 0x47c6..0x47c7  (1 bytes)
; ======================================================================


solo_leer_2:
	ret			;47c6

; ----------------------------------------------------------------------
; DATOS los_dibujos_del_titulo_sector_cuantos: Los dibujos del titulo: sector,
;   cuantos, donde y como
;   0x47c7..0x47ce  (7 bytes)
DATA_los_dibujos_del_titulo_sector_cuantos:
	defb 079h,003h,001h,000h,0b0h,0a2h,048h	; 47c7

; ----------------------------------------------------------------------
; DATOS las_casillas_de_los_menus: Las casillas de los menus
;   0x47ce..0x47d5  (7 bytes)
DATA_las_casillas_de_los_menus:
	defb 035h,001h,00ah,000h,060h,0a2h,048h	; 47ce

; ----------------------------------------------------------------------
; DATOS el_cartel: El cartel
;   0x47d5..0x47dc  (7 bytes)
DATA_el_cartel:
	defb 020h,003h,01eh,000h,080h,0a8h,048h	; 47d5

; ----------------------------------------------------------------------
; DATOS los_tres_generales: Los tres generales
;   0x47dc..0x47e3  (7 bytes)
DATA_los_tres_generales:
	defb 03eh,003h,01ch,000h,000h,0a8h,048h	; 47dc

; ----------------------------------------------------------------------
; DATOS dibujo_del_titulo: Dibujo del titulo
;   0x47e3..0x47ea  (7 bytes)
DATA_dibujo_del_titulo:
	defb 060h,003h,007h,000h,0e0h,0a8h,048h	; 47e3

; ----------------------------------------------------------------------
; DATOS dibujo_del_titulo_47EA: Dibujo del titulo
;   0x47ea..0x47f1  (7 bytes)
DATA_dibujo_del_titulo_47EA:
	defb 067h,003h,008h,000h,080h,0a2h,048h	; 47ea

; ----------------------------------------------------------------------
; DATOS dibujo_del_titulo_47F1: Dibujo del titulo
;   0x47f1..0x47f8  (7 bytes)
DATA_dibujo_del_titulo_47F1:
	defb 06fh,003h,008h,000h,060h,0a8h,048h	; 47f1

; ----------------------------------------------------------------------
; DATOS dibujo_del_titulo_47F8: Dibujo del titulo
;   0x47f8..0x47ff  (7 bytes)
DATA_dibujo_del_titulo_47F8:
	defb 077h,003h,002h,000h,0e0h,0a2h,048h	; 47f8

; ----------------------------------------------------------------------
; DATOS las_caras_de_los_heroes_1_y: Las caras de los heroes 1 y 2
;   0x47ff..0x481a  (27 bytes)
DATA_las_caras_de_los_heroes_1_y:
	defb 005h,048h,00ch,048h,013h,048h,000h,001h,01ah,000h,080h,0a8h,048h,0cfh,002h,01ah	; 47ff  .H.H.H......H...
	defb 000h,080h,0a8h,048h,0cfh,002h,01ah,000h,080h,0a8h,048h	; 480f  ...H......H

; ----------------------------------------------------------------------
; DATOS las_caras_de_los_heroes_3_y: Las caras de los heroes 3 y 4
;   0x481a..0x4835  (27 bytes)
DATA_las_caras_de_los_heroes_3_y:
	defb 020h,048h,027h,048h,02eh,048h,01ah,001h,01ah,000h,0b8h,0a8h,048h,0e9h,002h,01ah	; 481a   H'H.H......H...
	defb 000h,0b8h,0a8h,048h,0e9h,002h,01ah,000h,0b8h,0a8h,048h	; 482a  ...H......H

; ----------------------------------------------------------------------
; DATOS las_piezas_de_las_caras_de_los: Las piezas de las caras de los
;   generales
;   0x4835..0x4850  (27 bytes)
DATA_las_piezas_de_las_caras_de_los:
	defb 03bh,048h,042h,048h,049h,048h,041h,000h,00ch,000h,000h,0a8h,048h,05eh,000h,00ch	; 4835  ;HBHIHA.....H^..
	defb 000h,000h,0a8h,048h,05eh,000h,00ch,000h,000h,0a8h,048h	; 4845  ...H^.....H

; ----------------------------------------------------------------------
; DATOS las_baldosas_del_mapa: Las baldosas del mapa
;   0x4850..0x486b  (27 bytes)
DATA_las_baldosas_del_mapa:
	defb 056h,048h,05dh,048h,064h,048h,05eh,000h,013h,000h,038h,0a8h,048h,04bh,000h,013h	; 4850  VH]HdH^...8.HK..
	defb 000h,038h,0a8h,048h,04bh,000h,013h,000h,038h,0a8h,048h	; 4860  .8.HK...8.H

; ----------------------------------------------------------------------
; DATOS el_mapa: El mapa
;   0x486b..0x4887  (28 bytes)
DATA_el_mapa:
	defb 071h,048h,078h,048h,07fh,048h,071h,000h,004h,000h,000h,086h,048h,092h,000h,006h	; 486b  qHxH.Hq.....H...
	defb 000h,000h,086h,048h,092h,000h,006h,000h,000h,086h,048h,0c9h	; 487b  ...H......H.

; ----------------------------------------------------------------------
; DATOS el_marco_de_la_partida: El marco de la partida
;   0x4887..0x48a2  (27 bytes)
DATA_el_marco_de_la_partida:
	defb 08dh,048h,094h,048h,09bh,048h,04dh,000h,011h,000h,000h,0a2h,048h,03ah,000h,011h	; 4887  .H.H.HM.....H:..
	defb 000h,000h,0a2h,048h,03ah,000h,011h,000h,000h,0a2h,048h	; 4897  ...H:.....H

; ======================================================================
; CODIGO 0x48a2..0x48ae  (12 bytes)
; ======================================================================


lo_suelta:		; Comprimido, a la primera mitad de la VRAM
	ld hl,08000h		;48a2   ; lo que se acaba de leer del disco
	jp 0c821h		;48a5   ; descomprime HL en la VRAM, DE; primera mitad
lo_suelta_alta:		; A la segunda
	ld hl,08000h		;48a8   ; lo que se acaba de leer del disco
	jp 0c824h		;48ab   ; descomprime en la segunda mitad

; ----------------------------------------------------------------------
; DATOS todo_negro: Todo negro
;   0x48ae..0x48ce  (32 bytes)
DATA_todo_negro:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 48ae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 48be  ................

; ----------------------------------------------------------------------
; DATOS los_colores_de_los_tres_generales: Los colores de los tres generales
;   0x48ce..0x48ee  (32 bytes)
DATA_los_colores_de_los_tres_generales:
	defb 000h,000h,000h,000h,026h,003h,063h,004h,042h,002h,030h,000h,064h,005h,013h,001h	; 48ce  ....&.c.B.0.d...
	defb 064h,005h,052h,003h,061h,002h,070h,003h,070h,004h,074h,006h,075h,007h,077h,007h	; 48de  d.R.a.p.p.t.u.w.

; ----------------------------------------------------------------------
; DATOS los_colores_del_paisaje: Los colores del paisaje
;   0x48ee..0x490e  (32 bytes)
DATA_los_colores_del_paisaje:
	defb 000h,000h,000h,000h,010h,000h,010h,001h,010h,000h,030h,002h,040h,003h,062h,004h	; 48ee  ..........0.@.b.
	defb 072h,006h,076h,007h,020h,001h,020h,001h,060h,004h,040h,002h,000h,007h,077h,007h	; 48fe  r.v. . .`.@...w.

; ----------------------------------------------------------------------
; DATOS los_colores_del_menu_uno_por_opcion: Los colores del menu, uno por
;   opcion
;   0x490e..0x498e  (128 bytes)
DATA_los_colores_del_menu_uno_por_opcion:
	defb 000h,000h,000h,000h,073h,007h,007h,003h,007h,003h,007h,003h,040h,000h,070h,005h	; 490e  ....s.......@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 491e  q.p. .Q.r.3.U.w.
	defb 000h,000h,000h,000h,007h,003h,073h,007h,007h,003h,007h,003h,040h,000h,070h,005h	; 492e  ......s.....@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 493e  q.p. .Q.r.3.U.w.
	defb 000h,000h,000h,000h,007h,003h,007h,003h,073h,007h,007h,003h,040h,000h,070h,005h	; 494e  ........s...@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 495e  q.p. .Q.r.3.U.w.
	defb 000h,000h,000h,000h,007h,003h,007h,003h,007h,003h,073h,007h,040h,000h,070h,005h	; 496e  ..........s.@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 497e  q.p. .Q.r.3.U.w.

; ----------------------------------------------------------------------
; DATOS los_colores_de_elegir_heroe: Los colores de elegir heroe
;   0x498e..0x49ae  (32 bytes)
DATA_los_colores_de_elegir_heroe:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,007h,000h,040h,000h,070h,005h	; 498e  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 499e  q.p. .Q.r.3.U.w.

; ======================================================================
; CODIGO 0x49ae..0x4b8e  (480 bytes)
; ======================================================================


funde:		; A = cada cuantos cuadros; HL = a que colores. D605 dice que no se toca: 1 rojo, 2 azul, 4 verde
	ld (0d608h),a		;49ae   ; cada cuantos cuadros
	ld de,0d60ah		;49b1   ; los colores a los que hay que llegar
	ld bc,00020h		;49b4
	ldir		;49b7   ; 32 bytes
	ld a,001h		;49b9
	ld (0d609h),a		;49bb   ; cuadros que faltan
sigue_fundiendo:
	call un_paso_del_fundido		;49be
	ld hl,0d603h		;49c1   ; cuenta de cuadros
	ld a,(0d604h)		;49c4   ; la cuenta, la ultima vez que se miro
espera_el_cuadro:
	cp (hl)			;49c7
	jp z,espera_el_cuadro		;49c8
	ld a,(hl)			;49cb
	ld (0d604h),a		;49cc   ; la cuenta, la ultima vez que se miro
	ld a,(0d608h)		;49cf   ; cada cuantos cuadros
	or a			;49d2
	jr nz,sigue_fundiendo		;49d3
	ret			;49d5
un_paso_del_fundido:
	ld a,(0d608h)		;49d6   ; cada cuantos cuadros
	or a			;49d9
	ret z			;49da
	ld hl,0d609h		;49db   ; cuadros que faltan
	dec (hl)			;49de
	ret nz			;49df   ; aun no toca
	xor a			;49e0
	ld (0d630h),a		;49e1   ; cuantos colores han cambiado
	ld bc,(0d606h)		;49e4   ; que colores cambian, un bit cada uno
	ld ix,0d60ah		;49e8   ; que colores cambian: un bit cada uno
	ld iy,0d670h		;49ec   ; los colores que se estan viendo
L_49F0:
	srl b		;49f0
	rr c		;49f2   ; el siguiente color
	push bc			;49f4
	jp nc,siguiente_color		;49f5
	call cuanto_le_falta_al_rojo		;49f8
	call cuanto_le_falta_al_azul		;49fb
	call cuanto_le_falta_al_verde		;49fe
mira_el_rojo:
	ld a,(0d62ah)		;4a01   ; lo que le falta al rojo
	ld c,a			;4a04
	ld a,(0d62ch)		;4a05   ; lo que le falta al azul
	cp c			;4a08
	jr nc,mira_el_azul		;4a09
	ld a,(0d62eh)		;4a0b   ; de los tres, el que mas lejos este
	cp c			;4a0e
	jr nc,mira_el_verde		;4a0f
	ld a,(iy+000h)		;4a11
	and 007h		;4a14
	ld hl,0d62bh		;4a16   ; el rojo siguiente
	or (hl)			;4a19
	ld (iy+000h),a		;4a1a
	jp L_4A3F		;4a1d
mira_el_azul:
	ld c,a			;4a20
	ld a,(0d62eh)		;4a21   ; lo que le falta al verde
	cp c			;4a24
	jr nc,mira_el_verde		;4a25
	ld a,(iy+000h)		;4a27
	and 070h		;4a2a
	ld hl,0d62dh		;4a2c   ; el azul siguiente
	or (hl)			;4a2f
	ld (iy+000h),a		;4a30
	jp L_4A3F		;4a33
mira_el_verde:
	or a			;4a36
	jr z,siguiente_color		;4a37
	ld a,(0d62fh)		;4a39   ; el verde siguiente
	ld (iy+001h),a		;4a3c
L_4A3F:
	ld hl,0d630h		;4a3f   ; cuantos colores han cambiado
	inc (hl)			;4a42
siguiente_color:
	pop bc			;4a43
	inc ix		;4a44
	inc ix		;4a46
	inc iy		;4a48
	inc iy		;4a4a
	ld a,b			;4a4c
	or c			;4a4d
	jp nz,L_49F0		;4a4e
	ld a,001h		;4a51   ; que la interrupcion los pase al VDP
	ld (0cf4dh),a		;4a53   ; 1: hay colores que pasar al VDP
	ld a,(0d608h)		;4a56   ; cada cuantos cuadros
	ld (0d609h),a		;4a59   ; cuadros que faltan
	ld a,(0d630h)		;4a5c   ; cuantos colores han cambiado
	or a			;4a5f
	ret nz			;4a60   ; ninguno ha cambiado: se acabo
	ld (0d608h),a		;4a61   ; cada cuantos cuadros
	ret			;4a64
cuanto_le_falta_al_rojo:
	ld a,(0d605h)		;4a65   ; que no cambia en el fundido
	bit 0,a		;4a68
	jr nz,L_4A9A		;4a6a
	ld a,(iy+000h)		;4a6c
	and 070h		;4a6f
	ld c,a			;4a71   ; el que hay
	ld a,(ix+000h)		;4a72
	and 070h		;4a75
	sub c			;4a77
	jr z,L_4A9A		;4a78   ; el que tiene que haber
	jr nc,L_4A8C		;4a7a
	neg		;4a7c
	rrca			;4a7e
	rrca			;4a7f
	rrca			;4a80
	rrca			;4a81
	ld (0d62ah),a		;4a82   ; lo que le falta al rojo
	ld a,c			;4a85
	sub 010h		;4a86
	ld (0d62bh),a		;4a88   ; el rojo siguiente
	ret			;4a8b
L_4A8C:
	rrca			;4a8c
	rrca			;4a8d
	rrca			;4a8e
	rrca			;4a8f
	ld (0d62ah),a		;4a90   ; lo que le falta al rojo
	ld a,c			;4a93
	add a,010h		;4a94
	ld (0d62bh),a		;4a96   ; el rojo siguiente
	ret			;4a99
L_4A9A:
	xor a			;4a9a
	ld (0d62ah),a		;4a9b   ; lo que le falta al rojo
	ret			;4a9e
cuanto_le_falta_al_azul:
	ld a,(0d605h)		;4a9f   ; que no cambia en el fundido
	bit 1,a		;4aa2
	jr nz,L_4ACA		;4aa4
	ld a,(iy+000h)		;4aa6
	and 007h		;4aa9
	ld c,a			;4aab
	ld a,(ix+000h)		;4aac
	and 007h		;4aaf
	sub c			;4ab1
	jr z,L_4ACA		;4ab2
	jr nc,L_4AC1		;4ab4
	neg		;4ab6
	dec c			;4ab8
	ld (0d62ch),a		;4ab9   ; lo que le falta al azul
	ld a,c			;4abc
	ld (0d62dh),a		;4abd   ; el azul siguiente
	ret			;4ac0
L_4AC1:
	inc c			;4ac1
	ld (0d62ch),a		;4ac2   ; lo que le falta al azul
	ld a,c			;4ac5
	ld (0d62dh),a		;4ac6   ; el azul siguiente
	ret			;4ac9
L_4ACA:
	xor a			;4aca
	ld (0d62ch),a		;4acb   ; lo que le falta al azul
	ret			;4ace
cuanto_le_falta_al_verde:
	ld a,(0d605h)		;4acf   ; que no cambia en el fundido
	bit 2,a		;4ad2
	jr nz,L_4AF6		;4ad4
	ld a,(iy+001h)		;4ad6
	ld c,a			;4ad9
	ld a,(ix+001h)		;4ada
	sub c			;4add
	jr z,L_4AF6		;4ade
	jr nc,L_4AED		;4ae0
	neg		;4ae2
	dec c			;4ae4
	ld (0d62eh),a		;4ae5   ; lo que le falta al verde
	ld a,c			;4ae8
	ld (0d62fh),a		;4ae9   ; el verde siguiente
	ret			;4aec
L_4AED:
	inc c			;4aed
	ld (0d62eh),a		;4aee   ; lo que le falta al verde
	ld a,c			;4af1
	ld (0d62fh),a		;4af2   ; el verde siguiente
	ret			;4af5
L_4AF6:
	xor a			;4af6
	ld (0d62eh),a		;4af7   ; lo que le falta al verde
	ret			;4afa
que_chips_hay:		; Deja en A que chips tiene: bit 7 MSX-MUSIC, bit 5 MSX-AUDIO
	push af			;4afb
	call busca_el_msx_audio		;4afc
	jr c,sin_audio		;4aff
	pop af			;4b01   ; bits 7 y 5
	or 0a0h		;4b02
	ret			;4b04
sin_audio:
	call busca_el_fm		;4b05   ; con acarreo si no hay
	jr c,sin_nada		;4b08
	pop af			;4b0a
	or 080h		;4b0b   ; bit 7
	ret			;4b0d
sin_nada:
	pop af			;4b0e
	sub a			;4b0f
	ret			;4b10
busca_el_fm:		; Con acarreo si no hay
	ld ix,04b8eh		;4b11   ; «APRLOPLL», en 4018 de alguna ranura: el que va dentro del ordenador
	ld hl,04018h		;4b15
	ld b,008h		;4b18
	call recorre_las_ranuras		;4b1a
	scf			;4b1d
	ccf			;4b1e
	ei			;4b1f
	ret z			;4b20
	ld ix,04b92h		;4b21   ; «OPLL», en 401C: un cartucho
	ld hl,0401ch		;4b25
	ld b,004h		;4b28
	call recorre_las_ranuras		;4b2a
	scf			;4b2d
	ei			;4b2e
	ret nz			;4b2f
	ld hl,07ff6h		;4b30   ; el cartucho hay que encenderlo
	ld e,001h		;4b33
	call 00014h		;4b35   ; BIOS WRSLT - Writes a value to an address in another slot
	or 0ffh		;4b38
	ei			;4b3a
	ret			;4b3b
recorre_las_ranuras:
	ld de,0fcc1h		;4b3c   ; que ranuras estan partidas
	ld c,000h		;4b3f
mira_una_ranura:
	ld a,(de)			;4b41
	and a			;4b42   ; bit 7: tiene subranuras
	jp m,con_subranuras		;4b43
	ld a,c			;4b46
	call compara_el_letrero		;4b47
	ret z			;4b4a
	jr siguiente_ranura		;4b4b
con_subranuras:
	ld a,c			;4b4d   ; la primera subranura
	or 080h		;4b4e
	call compara_el_letrero		;4b50   ; bit 7: es una ranura partida
	ret z			;4b53   ; ahi estaba
	ld a,c			;4b54   ; la segunda
	or 084h		;4b55
	call compara_el_letrero		;4b57
	ret z			;4b5a
	ld a,c			;4b5b   ; la tercera
	or 088h		;4b5c
	call compara_el_letrero		;4b5e
	ret z			;4b61
	ld a,c			;4b62   ; la cuarta
	or 08ch		;4b63
	call compara_el_letrero		;4b65
	ret z			;4b68
siguiente_ranura:
	inc de			;4b69   ; la ranura siguiente
	inc c			;4b6a
	ld a,c			;4b6b
	cp 004h		;4b6c   ; solo hay cuatro
	jr nz,mira_una_ranura		;4b6e
	and a			;4b70   ; sin acarreo: no esta
	ret			;4b71
compara_el_letrero:
	push bc			;4b72
	push de			;4b73
	push hl			;4b74
	push ix		;4b75
compara_un_byte:
	ld c,a			;4b77
	push bc			;4b78
	call 0000ch		;4b79   ; BIOS RDSLT - Reads the value of an address in another slot | lee un byte de otra ranura
	pop bc			;4b7c
	cp (ix+000h)		;4b7d
	jr nz,L_4B88		;4b80
	inc hl			;4b82
	inc ix		;4b83
	ld a,c			;4b85
	djnz compara_un_byte		;4b86
L_4B88:
	pop ix		;4b88
	pop hl			;4b8a
	pop de			;4b8b
	pop bc			;4b8c
	ret			;4b8d

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar: El letrero que hay que buscar
;   0x4b8e..0x4b92  (4 bytes)
DATA_el_letrero_que_hay_que_buscar:
	defb 041h,050h,052h,04ch	; 4b8e

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar_opll: El letrero que hay que buscar:
;   «OPLL»
;   0x4b92..0x4b96  (4 bytes)
DATA_el_letrero_que_hay_que_buscar_opll:
	defb 04fh,050h,04ch,04ch	; 4b92

; ======================================================================
; CODIGO 0x4b96..0x4c02  (108 bytes)
; ======================================================================


busca_el_msx_audio:		; Por la BIOS ampliada. Con acarreo si no hay
	ld a,(0fb20h)		;4b96   ; bit 0: hay BIOS ampliada
	and 001h		;4b99
	scf			;4b9b
	ret z			;4b9c
	ld hl,(0fd9ah)		;4b9d   ; los dos ganchos, guardados
	ld a,(0fd9fh)		;4ba0   ; gancho del cuadro
	ld h,a			;4ba3
	ld a,0c9h		;4ba4
	ld (0fd9ah),a		;4ba6   ; un `ret` en cada uno mientras pregunta
	ld (0fd9fh),a		;4ba9   ; gancho del cuadro
	push hl			;4bac
	push hl			;4bad
	push hl			;4bae
	ld hl,00000h		;4baf
	add hl,sp			;4bb2
	push hl			;4bb3
	ld a,h			;4bb4
	rlca			;4bb5
	rlca			;4bb6   ; en que pagina esta la pila
	and 003h		;4bb7
	ld d,a			;4bb9
	ld e,a			;4bba
	call 00138h		;4bbb   ; BIOS RSLREG - Reads the primary slot register
L_4BBE:
	dec d			;4bbe
	jp m,L_4BC6		;4bbf
	rrca			;4bc2
	rrca			;4bc3
	jr L_4BBE		;4bc4
L_4BC6:
	and 003h		;4bc6
	ld c,a			;4bc8
	ld b,000h		;4bc9   ; y en que ranura
	ld hl,0fcc1h		;4bcb   ; que ranuras estan partidas
	add hl,bc			;4bce
	ld a,(hl)			;4bcf
	and 080h		;4bd0
	or c			;4bd2
	ld c,a			;4bd3
	inc hl			;4bd4
	inc hl			;4bd5
	inc hl			;4bd6
	inc hl			;4bd7
	ld a,(hl)			;4bd8
L_4BD9:
	dec e			;4bd9
	jp m,L_4BE1		;4bda
	rrca			;4bdd
	rrca			;4bde
	jr L_4BD9		;4bdf
L_4BE1:
	rlca			;4be1
	rlca			;4be2
	and 00ch		;4be3
	or c			;4be5
	ld b,a			;4be6
	pop hl			;4be7   ; aparato 0A: el MSX-AUDIO
	push hl			;4be8
	ld d,00ah		;4be9
	ld e,000h		;4beb
	call 0ffcah		;4bed   ; BIOS ampliada
	pop de			;4bf0
	ex de,hl			;4bf1
	and a			;4bf2   ; si ha escrito algo, es que esta
	sbc hl,de		;4bf3
	pop hl			;4bf5
	pop hl			;4bf6
	pop hl			;4bf7
	ld a,l			;4bf8
	ld (0fd9ah),a		;4bf9   ; gancho de la interrupcion
	ld a,h			;4bfc
	ld (0fd9fh),a		;4bfd   ; gancho del cuadro
	ccf			;4c00
	ret			;4c01

; ----------------------------------------------------------------------
; DATOS las_fichas_de_salida_de_cada_historia: Las fichas de salida de cada
;   historia
;   0x4c02..0x4c08  (6 bytes)
DATA_las_fichas_de_salida_de_cada_historia:
	defb 04eh,04dh,02eh,052h,0eeh,052h	; 4c02

; ======================================================================
; CODIGO 0x4c08..0x4c12  (10 bytes)
; ======================================================================


ordena_el_mapa:		; El mapa viene por pantallas de 16 por 16; lo deja por filas de 32
	ld a,(0d601h)		;4c08   ; que historia es: 0, 1 o 2
	ld hl,04c12h		;4c0b   ; como se ordena cada mapa
	call palabra_a		;4c0e
	jp (hl)			;4c11   ; salta ahi

; ----------------------------------------------------------------------
; DATOS como_se_ordena_cada_mapa: Como se ordena cada mapa
;   0x4c12..0x4c18  (6 bytes)
DATA_como_se_ordena_cada_mapa:
	defb 018h,04ch,049h,04ch,083h,04ch	; 4c12

; ======================================================================
; CODIGO 0x4c18..0x4d18  (256 bytes)
; ======================================================================


mapa_de_64_filas:
	ld hl,08000h		;4c18   ; lo que se acaba de leer del disco
	ld de,08800h		;4c1b
	call dos_pantallas		;4c1e   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08200h		;4c21
	ld de,08a00h		;4c24
	call dos_pantallas		;4c27   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08400h		;4c2a
	ld de,08c00h		;4c2d
	call dos_pantallas		;4c30   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08600h		;4c33
	ld de,08e00h		;4c36
	call dos_pantallas		;4c39   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08800h		;4c3c   ; al sitio del mapa en la VRAM: 17000
	ld de,07000h		;4c3f
	ld bc,00800h		;4c42
	call 0c815h		;4c45   ; igual, a la segunda mitad (10000 en adelante)
	ret			;4c48
mapa_de_80_filas:
	ld hl,08000h		;4c49   ; lo que se acaba de leer del disco
	ld de,08a00h		;4c4c
	call dos_pantallas		;4c4f   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08200h		;4c52
	ld de,08c00h		;4c55
	call dos_pantallas		;4c58   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08400h		;4c5b
	ld de,08e00h		;4c5e
	call dos_pantallas		;4c61   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08600h		;4c64
	ld de,09000h		;4c67
	call dos_pantallas		;4c6a   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08800h		;4c6d
	ld de,09200h		;4c70
	call dos_pantallas		;4c73   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08a00h		;4c76
	ld de,07000h		;4c79
	ld bc,00a00h		;4c7c
	call 0c815h		;4c7f   ; igual, a la segunda mitad (10000 en adelante)
	ret			;4c82
mapa_de_96_filas:
	ld hl,08000h		;4c83   ; lo que se acaba de leer del disco
	ld de,08c00h		;4c86
	call dos_pantallas		;4c89   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08200h		;4c8c
	ld de,08e00h		;4c8f
	call dos_pantallas		;4c92   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08400h		;4c95
	ld de,09000h		;4c98
	call dos_pantallas		;4c9b   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08600h		;4c9e
	ld de,09200h		;4ca1
	call dos_pantallas		;4ca4   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08800h		;4ca7
	ld de,09400h		;4caa
	call dos_pantallas		;4cad   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08a00h		;4cb0
	ld de,09600h		;4cb3
	call dos_pantallas		;4cb6   ; junta dos pantallas de 16 por 16, una al lado de la otra
	ld hl,08c00h		;4cb9
	ld de,07000h		;4cbc
	ld bc,00c00h		;4cbf
	call 0c815h		;4cc2   ; igual, a la segunda mitad (10000 en adelante)
	ret			;4cc5
dos_pantallas:		; Junta dos pantallas de 16 por 16, una al lado de la otra
	ld (04d18h),hl		;4cc6   ; de donde sale la mitad izquierda
	ld (04d1ch),de		;4cc9   ; a donde va
	ld de,00100h		;4ccd
	add hl,de			;4cd0
	ld (04d1ah),hl		;4cd1   ; de donde sale la mitad derecha
	ld b,010h		;4cd4   ; dieciseis filas
una_fila:
	push bc			;4cd6
	ld hl,(04d18h)		;4cd7   ; de donde sale la mitad izquierda
	ld de,(04d1ch)		;4cda   ; a donde va
	ld bc,00010h		;4cde   ; dieciseis de la izquierda
	ldir		;4ce1   ; 16 bytes
	ld hl,04d1ch		;4ce3   ; a donde va
	call dieciseis_mas		;4ce6
	ld hl,(04d1ah)		;4ce9   ; de donde sale la mitad derecha
	ld de,(04d1ch)		;4cec   ; a donde va
	ld bc,00010h		;4cf0   ; y dieciseis de la derecha
	ldir		;4cf3   ; 16 bytes
	ld hl,04d1ch		;4cf5   ; a donde va
	call dieciseis_mas		;4cf8
	ld hl,04d18h		;4cfb   ; de donde sale la mitad izquierda
	call dieciseis_mas		;4cfe
	ld hl,00100h		;4d01
	add hl,de			;4d04
	ld (04d1ah),hl		;4d05   ; de donde sale la mitad derecha
	pop bc			;4d08
	djnz una_fila		;4d09
	ret			;4d0b
dieciseis_mas:
	ld a,(hl)			;4d0c   ; dieciseis bytes mas alla
	add a,010h		;4d0d
	ld (hl),a			;4d0f
	ld e,a			;4d10   ; y el byte alto
	inc hl			;4d11
	ld a,(hl)			;4d12
	adc a,000h		;4d13
	ld (hl),a			;4d15
	ld d,a			;4d16
	ret			;4d17

; ----------------------------------------------------------------------
; DATOS de_donde_sale_la_mitad_izquierda: De donde sale la mitad izquierda
;   0x4d18..0x4d1a  (2 bytes)
DATA_de_donde_sale_la_mitad_izquierda:
	defb 000h,000h	; 4d18

; ----------------------------------------------------------------------
; DATOS de_donde_sale_la_mitad_derecha: De donde sale la mitad derecha
;   0x4d1a..0x4d1c  (2 bytes)
DATA_de_donde_sale_la_mitad_derecha:
	defb 000h,000h	; 4d1a

; ----------------------------------------------------------------------
; DATOS a_donde_va: A donde va
;   0x4d1c..0x4d1e  (2 bytes)
DATA_a_donde_va:
	defb 000h,000h	; 4d1c

; ======================================================================
; CODIGO 0x4d1e..0x4d4c  (46 bytes)
; ======================================================================


prepara_los_dados:		; Los dibujos de los dados, para los sprites, y sus colores
	ld hl,04e2eh		;4d1e   ; los dibujos de los dados
	ld de,0f000h		;4d21
	ld bc,00400h		;4d24   ; un kilobyte de dibujos
	call 0c815h		;4d27   ; igual, a la segunda mitad (10000 en adelante)
	ld hl,0f800h		;4d2a
	ld (04d4ch),hl		;4d2d   ; por que sprite va
	ld b,006h		;4d30   ; seis dados
colores_de_un_dado:
	push bc			;4d32
	ld hl,04e0eh		;4d33   ; los colores de los dados
	ld de,(04d4ch)		;4d36   ; por que sprite va
	ld bc,00020h		;4d3a
	call 0c815h		;4d3d   ; igual, a la segunda mitad (10000 en adelante)
	ld a,(04d4ch)		;4d40   ; por que sprite va
	add a,020h		;4d43
	ld (04d4ch),a		;4d45   ; por que sprite va
	pop bc			;4d48
	djnz colores_de_un_dado		;4d49
	ret			;4d4b

; ----------------------------------------------------------------------
; DATOS por_que_sprite_va: Por que sprite va
;   0x4d4c..0x4e0e  (194 bytes)
DATA_por_que_sprite_va:
	defb 000h,000h,001h,000h,01eh,014h,006h,000h,008h,004h,003h,003h,0f4h,001h,000h,000h	; 4d4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,01eh,014h	; 4d5c  .............D..
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,000h,000h,000h	; 4d6c  ............D...
	defb 000h,000h,002h,001h,01eh,01eh,006h,001h,003h,008h,003h,006h,0f4h,001h,000h,000h	; 4d7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,01eh,01eh	; 4d8c  .............D..
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,000h,000h,000h	; 4d9c  ............D...
	defb 000h,000h,003h,002h,023h,00fh,008h,000h,005h,005h,008h,004h,0f4h,001h,000h,000h	; 4dac  ....#...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,023h,00fh	; 4dbc  .............D#.
	defb 001h,002h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,000h,000h,000h	; 4dcc  ............D...
	defb 000h,000h,004h,003h,019h,019h,007h,001h,004h,005h,003h,008h,020h,003h,000h,000h	; 4ddc  ............ ...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,019h,019h	; 4dec  .............D..
	defb 001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,007h,044h,000h,000h,000h	; 4dfc  ............D...
	defb 000h,000h	; 4e0c

; ----------------------------------------------------------------------
; DATOS los_colores_de_los_dados: Los colores de los dados
;   0x4e0e..0x4e2e  (32 bytes)
DATA_los_colores_de_los_dados:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 4e0e  ................
	defb 04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh,04fh	; 4e1e  OOOOOOOOOOOOOOOO

; ----------------------------------------------------------------------
; DATOS los_dibujos_de_los_dados: Los dibujos de los dados
;   0x4e2e..0x53ae  (1408 bytes)
DATA_los_dibujos_de_los_dados:
	defb 000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h	; 4e2e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,000h,000h,000h,000h	; 4e3e  ................
	defb 000h,000h,000h,00fh,01fh,01fh,01fh,01eh,01eh,01fh,01fh,01fh,00fh,000h,000h,000h	; 4e4e  ................
	defb 000h,000h,000h,0f0h,0f8h,0f8h,0f8h,078h,078h,0f8h,0f8h,0f8h,0f0h,000h,000h,000h	; 4e5e  .......xx.......
	defb 000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,001h,001h,000h,000h,000h,000h	; 4e6e  ................
	defb 000h,000h,000h,000h,080h,080h,000h,000h,000h,000h,080h,080h,000h,000h,000h,000h	; 4e7e  ................
	defb 000h,000h,000h,00fh,01eh,01eh,01fh,01fh,01fh,01fh,01eh,01eh,00fh,000h,000h,000h	; 4e8e  ................
	defb 000h,000h,000h,0f0h,078h,078h,0f8h,0f8h,0f8h,0f8h,078h,078h,0f0h,000h,000h,000h	; 4e9e  ....xx....xx....
	defb 000h,000h,000h,000h,00ch,00ch,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h	; 4eae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,030h,030h,000h,000h,000h,000h	; 4ebe  ..........00....
	defb 000h,000h,000h,00fh,013h,013h,01fh,01eh,01eh,01fh,01fh,01fh,00fh,000h,000h,000h	; 4ece  ................
	defb 000h,000h,000h,0f0h,0f8h,0f8h,0f8h,078h,078h,0f8h,0c8h,0c8h,0f0h,000h,000h,000h	; 4ede  .......xx.......
	defb 000h,000h,000h,000h,00ch,00ch,000h,000h,000h,000h,00ch,00ch,000h,000h,000h,000h	; 4eee  ................
	defb 000h,000h,000h,000h,030h,030h,000h,000h,000h,000h,030h,030h,000h,000h,000h,000h	; 4efe  ....00....00....
	defb 000h,000h,000h,00fh,013h,013h,01fh,01fh,01fh,01fh,013h,013h,00fh,000h,000h,000h	; 4f0e  ................
	defb 000h,000h,000h,0f0h,0c8h,0c8h,0f8h,0f8h,0f8h,0f8h,0c8h,0c8h,0f0h,000h,000h,000h	; 4f1e  ................
	defb 000h,000h,000h,000h,00ch,00ch,000h,001h,001h,000h,00ch,00ch,000h,000h,000h,000h	; 4f2e  ................
	defb 000h,000h,000h,000h,030h,030h,000h,080h,080h,000h,030h,030h,000h,000h,000h,000h	; 4f3e  ....00....00....
	defb 000h,000h,000h,00fh,013h,013h,01fh,01eh,01eh,01fh,013h,013h,00fh,000h,000h,000h	; 4f4e  ................
	defb 000h,000h,000h,0f0h,0c8h,0c8h,0f8h,078h,078h,0f8h,0c8h,0c8h,0f0h,000h,000h,000h	; 4f5e  .......xx.......
	defb 000h,000h,000h,000h,00ch,00ch,000h,00ch,00ch,000h,00ch,00ch,000h,000h,000h,000h	; 4f6e  ................
	defb 000h,000h,000h,000h,030h,030h,000h,030h,030h,000h,030h,030h,000h,000h,000h,000h	; 4f7e  ....00.00.00....
	defb 000h,000h,000h,00fh,013h,013h,01fh,013h,013h,01fh,013h,013h,00fh,000h,000h,000h	; 4f8e  ................
	defb 000h,000h,000h,0f0h,0c8h,0c8h,0f8h,0c8h,0c8h,0f8h,0c8h,0c8h,0f0h,000h,000h,000h	; 4f9e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h	; 4fae  ................
	defb 000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,000h,000h,000h,000h,000h	; 4fbe  ................
	defb 000h,000h,001h,003h,007h,00fh,01fh,03eh,03eh,01fh,00fh,007h,003h,001h,000h,000h	; 4fce  .......>>.......
	defb 000h,000h,080h,0c0h,0e0h,0f0h,0f8h,07ch,07ch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h	; 4fde  .......||.......
	defb 000h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4fee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,000h	; 4ffe  .........``.....
	defb 000h,000h,001h,003h,007h,009h,019h,03fh,03fh,01fh,00fh,007h,003h,001h,000h,000h	; 500e  .......??.......
	defb 000h,000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0fch,098h,090h,0e0h,0c0h,080h,000h,000h	; 501e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,00dh,00dh,000h,000h,000h,000h,000h,000h,000h	; 502e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0b0h,0b0h,000h,000h,000h,000h,000h,000h,000h	; 503e  ................
	defb 000h,000h,001h,003h,007h,00fh,01fh,032h,032h,01fh,00fh,007h,003h,001h,000h,000h	; 504e  .......22.......
	defb 000h,000h,080h,0c0h,0e0h,0f0h,0f8h,04ch,04ch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h	; 505e  .......LL.......
	defb 000h,000h,000h,000h,001h,001h,000h,00ch,00ch,000h,001h,001h,000h,000h,000h,000h	; 506e  ................
	defb 000h,000h,000h,000h,080h,080h,000h,030h,030h,000h,080h,080h,000h,000h,000h,000h	; 507e  .......00.......
	defb 000h,000h,001h,003h,006h,00eh,01fh,033h,033h,01fh,00eh,006h,003h,001h,000h,000h	; 508e  .......33.......
	defb 000h,000h,080h,0c0h,060h,070h,0f8h,0cch,0cch,0f8h,070h,060h,0c0h,080h,000h,000h	; 509e  ....`p....p`....
	defb 000h,000h,000h,000h,001h,001h,000h,00dh,00dh,000h,001h,001h,000h,000h,000h,000h	; 50ae  ................
	defb 000h,000h,000h,000h,080h,080h,000h,0b0h,0b0h,000h,080h,080h,000h,000h,000h,000h	; 50be  ................
	defb 000h,000h,001h,003h,006h,00eh,01fh,032h,032h,01fh,00eh,006h,003h,001h,000h,000h	; 50ce  .......22.......
	defb 000h,000h,080h,0c0h,060h,070h,0f8h,04ch,04ch,0f8h,070h,060h,0c0h,080h,000h,000h	; 50de  ....`p.LL.p`....
	defb 000h,000h,000h,001h,001h,000h,000h,018h,018h,006h,006h,001h,001h,000h,000h,000h	; 50ee  ................
	defb 000h,000h,000h,080h,080h,060h,060h,018h,018h,000h,000h,080h,080h,000h,000h,000h	; 50fe  .....``.........
	defb 000h,000h,001h,002h,006h,00fh,01fh,027h,027h,019h,009h,006h,002h,001h,000h,000h	; 510e  .......''.......
	defb 000h,000h,080h,040h,060h,090h,098h,0e4h,0e4h,0f8h,0f0h,060h,040h,080h,000h,000h	; 511e  ...@`......`@...
	defb 000h,000h,000h,000h,001h,001h,010h,008h,004h,012h,011h,005h,005h,001h,001h,001h	; 512e  ................
	defb 000h,000h,000h,000h,080h,080h,008h,010h,020h,050h,080h,050h,000h,040h,000h,000h	; 513e  ........ P.P.@..
	defb 000h,001h,003h,007h,00eh,01eh,02fh,037h,03bh,02dh,02eh,03ah,01ah,00eh,006h,002h	; 514e  ....../7;-.:....
	defb 000h,080h,0c0h,0e0h,070h,078h,0f0h,0e8h,0d8h,0a8h,078h,0a8h,0f0h,0a0h,0c0h,080h	; 515e  ....px....x.....
	defb 001h,003h,001h,009h,003h,021h,00ah,004h,028h,010h,020h,000h,002h,000h,000h,000h	; 516e  .....!..(. .....
	defb 000h,000h,040h,000h,050h,080h,050h,020h,010h,048h,000h,000h,000h,000h,000h,000h	; 517e  ..@.P.P .H......
	defb 002h,004h,00eh,016h,03ch,01eh,035h,03bh,017h,02fh,01fh,01fh,00dh,007h,003h,001h	; 518e  ....<.5;./......
	defb 080h,0c0h,0a0h,0f0h,0a8h,078h,0a8h,0d8h,0e8h,0b0h,0f8h,0f0h,0e0h,0c0h,080h,000h	; 519e  .....x..........
	defb 000h,000h,001h,000h,008h,020h,010h,008h,014h,002h,015h,001h,015h,001h,005h,001h	; 51ae  ..... ..........
	defb 000h,000h,000h,000h,000h,020h,008h,010h,0a0h,050h,080h,070h,000h,040h,000h,000h	; 51be  ..... ...P.p.@..
	defb 001h,003h,006h,00fh,017h,01fh,02fh,037h,02bh,03dh,02ah,03eh,00ah,00eh,002h,002h	; 51ce  ....../7+=*>....
	defb 000h,080h,0c0h,0e0h,0f0h,0d8h,0f0h,0e8h,058h,0a8h,078h,088h,0f0h,0a0h,0c0h,080h	; 51de  ........X.x.....
	defb 000h,000h,002h,000h,00ah,001h,00ah,004h,008h,010h,001h,001h,000h,000h,000h,000h	; 51ee  ................
	defb 080h,080h,080h,0a0h,0a0h,088h,048h,020h,010h,008h,080h,080h,000h,000h,000h,000h	; 51fe  ......H ........
	defb 001h,003h,005h,00fh,015h,01eh,015h,01bh,017h,00fh,01eh,00eh,007h,003h,001h,000h	; 520e  ................
	defb 040h,060h,070h,058h,05ch,074h,0b4h,0dch,0ech,0f4h,078h,070h,0e0h,0c0h,080h,000h	; 521e  @`pX\t....xp....
	defb 001h,000h,01eh,019h,006h,001h,008h,005h,005h,006h,0f4h,001h,000h,000h,000h,000h	; 522e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,01eh,019h,001h,000h	; 523e  ...........D....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,000h,001h,000h,000h,000h	; 524e  ..........D.....
	defb 002h,001h,01eh,014h,006h,000h,005h,008h,004h,006h,0f4h,001h,000h,000h,000h,000h	; 525e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,01eh,014h,001h,000h	; 526e  ...........D....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,000h,001h,000h,000h,000h	; 527e  ..........D.....
	defb 003h,002h,023h,00fh,006h,000h,006h,006h,006h,007h,0f4h,001h,000h,000h,000h,000h	; 528e  ..#.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,023h,00fh,001h,000h	; 529e  ...........D#...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,000h,001h,000h,000h,000h	; 52ae  ..........D.....
	defb 004h,003h,019h,01eh,006h,001h,005h,007h,006h,005h,0f4h,001h,000h,000h,000h,000h	; 52be  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,019h,01eh,001h,000h	; 52ce  ...........D....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,09bh,009h,044h,000h,001h,000h,000h,000h	; 52de  ..........D.....
	defb 001h,000h,019h,01eh,006h,001h,006h,008h,004h,008h,0f4h,001h,000h,000h,000h,000h	; 52ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,005h,00ah,022h,019h,01eh,001h,000h	; 52fe  ..........."....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,005h,00ah,022h,000h,001h,000h,000h,000h	; 530e  ..........".....
	defb 002h,001h,01eh,014h,006h,000h,005h,008h,004h,006h,0f4h,001h,000h,000h,000h,000h	; 531e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,03bh,00bh,044h,01eh,014h,001h,000h	; 532e  .........;.D....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03bh,00bh,044h,000h,001h,000h,000h,000h	; 533e  ........;.D.....
	defb 003h,002h,028h,00fh,006h,000h,006h,004h,007h,004h,058h,002h,000h,000h,000h,000h	; 534e  ..(.......X.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0ech,00ah,022h,028h,00fh,001h,000h	; 535e  ..........."(...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ech,00ah,022h,000h,001h,000h,000h,000h	; 536e  ..........".....
	defb 004h,003h,032h,00ah,006h,001h,005h,003h,00ah,005h,02ch,001h,000h,000h,000h,000h	; 537e  ..2.......,.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,084h,00bh,088h,032h,00ah,001h,000h	; 538e  ............2...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,084h,00bh,088h,000h,001h,000h,000h,000h	; 539e  ................

; ----------------------------------------------------------------------
; DATOS mete_el_disco_n: «Mete el disco n»
;   0x53ae..0x53b6  (8 bytes)
DATA_mete_el_disco_n:
	defb 0b6h,053h,0c7h,053h,0d9h,053h,0ebh,053h	; 53ae  .S.S.S.S

; ----------------------------------------------------------------------
; DATOS elige_la_historia: «Elige la historia»
;   0x53b6..0x53fd  (71 bytes)
DATA_elige_la_historia:
	defb 0bch,0c5h,0d8h,0b5h,086h,094h,0f7h,0fdh,0e3h,0deh,098h,0e0h,0deh,09bh,092h,0a1h	; 53b6  ................
	defb 0ffh,044h,049h,053h,04bh,031h,086h,092h,0fah,0e3h,098h,0e0h,0deh,09bh,092h,0a1h	; 53c6  .DISK1..........
	defb 020h,020h,0ffh,044h,049h,053h,04bh,032h,086h,092h,0fah,0e3h,098h,0e0h,0deh,09bh	; 53d6    .DISK2........
	defb 092h,0a1h,020h,020h,0ffh,044h,049h,053h,04bh,033h,086h,092h,0fah,0e3h,098h,0e0h	; 53e6  ..  .DISK3......
	defb 0deh,09bh,092h,0a1h,020h,020h,0ffh	; 53f6

; ----------------------------------------------------------------------
; DATOS el_menu_de_historias_por_casillas: El menu de historias, por casillas
;   0x53fd..0x56fd  (768 bytes)
DATA_el_menu_de_historias_por_casillas:
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,002h,003h	; 53fd  ................
	defb 004h,005h,00fh,007h,010h,009h,00ah,00bh,011h,012h,013h,014h,015h,016h,017h,018h	; 540d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 541d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 542d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 543d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 544d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 545d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 546d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 547d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 548d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 549d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 54ad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 54bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 54cd  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 54dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 54ed  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ah,01bh,01ch,01dh	; 54fd  ................
	defb 01eh,01fh,020h,021h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 550d  .. !............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,022h,023h,024h,025h	; 551d  ............"#$%
	defb 026h,027h,028h,029h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 552d  &'()............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 553d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 554d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 555d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 556d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,02ah,02bh,000h,02ch	; 557d  ............*+.,
	defb 02dh,000h,02eh,02fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 558d  -../............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h,031h,000h,032h	; 559d  ............01.2
	defb 033h,000h,034h,035h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 55ad  3.45............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 55bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 55cd  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 55dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 55ed  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,036h,037h,038h,039h	; 55fd  ............6789
	defb 03ah,03bh,03ch,03dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 560d  :;<=............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03eh,03fh,040h,041h	; 561d  ............>?@A
	defb 042h,043h,044h,045h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 562d  BCDE............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 563d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 564d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 565d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 566d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 567d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 568d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 569d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 56ad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 56bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 56cd  ................
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,002h,003h	; 56dd  ................
	defb 004h,005h,00fh,007h,010h,009h,00ah,00bh,011h,012h,013h,014h,014h,016h,017h,018h	; 56ed  ................

; ----------------------------------------------------------------------
; DATOS el_menu_de_empezar_o_seguir: El menu de empezar o seguir
;   0x56fd..0x59fd  (768 bytes)
DATA_el_menu_de_empezar_o_seguir:
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,002h,003h	; 56fd  ................
	defb 004h,005h,00fh,007h,010h,009h,00ah,00bh,011h,012h,013h,014h,015h,016h,017h,018h	; 570d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 571d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 572d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 573d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 574d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 575d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 576d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 577d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 578d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 579d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 57ad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 57bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 57cd  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 57dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 57ed  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 57fd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 580d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 581d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 582d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,046h,047h,048h,049h,04ah	; 583d  ...........FGHIJ
	defb 04bh,04ch,04dh,04eh,04fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 584d  KLMNO...........
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 585d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 586d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h,051h,052h,053h,054h,055h	; 587d  ..........PQRSTU
	defb 056h,057h,058h,059h,05ah,05bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 588d  VWXYZ[..........
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 589d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 58ad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 58bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 58cd  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 58dd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 58ed  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 58fd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 590d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 591d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 592d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 593d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 594d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 595d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 596d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 597d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 598d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 599d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 59ad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 59bd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 59cd  ................
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,002h,003h	; 59dd  ................
	defb 004h,005h,00fh,007h,010h,009h,00ah,00bh,011h,012h,013h,014h,014h,016h,017h,018h	; 59ed  ................

; ----------------------------------------------------------------------
; DATOS el_menu_de_cuantos_juegan: El menu de cuantos juegan
;   0x59fd..0x5cfd  (768 bytes)
DATA_el_menu_de_cuantos_juegan:
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,002h,003h	; 59fd  ................
	defb 004h,005h,00fh,007h,010h,009h,00ah,00bh,011h,012h,013h,014h,015h,016h,017h,018h	; 5a0d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5a1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5a2d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5a3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5a4d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5a5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5a6d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5a7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5a8d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,05ch,05dh,05eh,05dh,05fh,000h	; 5a9d  ..........\]^]_.
	defb 060h,061h,062h,063h,064h,065h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5aad  `abcde..........
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5abd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5acd  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5add  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5aed  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,066h,067h	; 5afd  ..............fg
	defb 068h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5b0d  h...............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b1d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5b2d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5b4d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,069h,06ah	; 5b5d  ..............ij
	defb 06bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5b6d  k...............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5b8d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5b9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5bad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,06ch,06dh	; 5bbd  ..............lm
	defb 06eh,06dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5bcd  nm..............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5bdd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5bed  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5bfd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5c0d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,06fh,070h	; 5c1d  ..............op
	defb 071h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5c2d  q...............
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c3d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5c4d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c5d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5c6d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5c8d  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c9d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5cad  ................
	defb 019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5cbd  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h	; 5ccd  ................
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,002h,003h	; 5cdd  ................
	defb 004h,005h,00fh,007h,010h,009h,00ah,00bh,011h,012h,013h,014h,014h,016h,017h,018h	; 5ced  ................

; ======================================================================
; CODIGO 0x5cfd..0x5d8b  (142 bytes)
; ======================================================================


interrupcion:
	di			;5cfd   ; guarda todos los registros
	push hl			;5cfe
	push de			;5cff
	push bc			;5d00
	push af			;5d01
	exx			;5d02
	ex af,af'			;5d03
	push hl			;5d04
	push de			;5d05
	push bc			;5d06   ; tambien los registros de reserva
	push af			;5d07   ; los de indice tambien
	push iy		;5d08
	push ix		;5d0a
	ld bc,(00007h)		;5d0c   ; puerto de escritura del VDP
	inc c			;5d10
	in a,(c)		;5d11
	or a			;5d13   ; bit 7: no es el fin del cuadro
	jp m,cada_cuadro		;5d14
	ld a,001h		;5d17   ; registro 15: el estado 1
	ld de,08f00h		;5d19
	out (c),a		;5d1c
	out (c),d		;5d1e
	in a,(c)		;5d20
	out (c),e		;5d22
	out (c),d		;5d24
	and 001h		;5d26   ; bit 0: el aviso de linea
	jp nz,otra_interrupcion		;5d28
fin_de_la_interrupcion:
	pop ix		;5d2b   ; en el orden contrario
	pop iy		;5d2d
	pop af			;5d2f   ; y los devuelve en el orden contrario
	pop bc			;5d30
	pop de			;5d31   ; los de reserva
	pop hl			;5d32
	ex af,af'			;5d33
	exx			;5d34
	pop af			;5d35   ; los de reserva
	pop bc			;5d36
	pop de			;5d37
	pop hl			;5d38
	ei			;5d39
	ret			;5d3a
cada_cuadro:
	xor a			;5d3b
	out (c),a		;5d3c
	ld a,08fh		;5d3e   ; registro 15: que estado se lee
	out (c),a		;5d40
	ld a,(0d602h)		;5d42   ; la pagina que se ensena
	rrca			;5d45
	rrca			;5d46
	rrca			;5d47
	or 01fh		;5d48   ; R#2
	di			;5d4a
	out (c),a		;5d4b
	ld a,082h		;5d4d   ; registro 2: que pagina se ensena
	out (c),a		;5d4f
	ei			;5d51
	ld a,(0cf4dh)		;5d52   ; si hay colores nuevos
	or a			;5d55
	call nz,0c836h		;5d56   ; pasa al VDP los colores de D670
	call 0c82ah		;5d59   ; los mandos
	call 00100h		;5d5c   ; un cuadro de musica
	ld hl,0d603h		;5d5f   ; las cuentas de los cuadros
	inc (hl)			;5d62
	ld hl,0cf53h		;5d63   ; cuenta de cuadros
	inc (hl)			;5d66
	jp fin_de_la_interrupcion		;5d67
otra_interrupcion:
	jp fin_de_la_interrupcion		;5d6a
espera_un_cuadro:
	ld hl,0d603h		;5d6d   ; cuenta de cuadros
	ld a,(0d604h)		;5d70   ; la cuenta, la ultima vez que se miro
L_5D73:
	cp (hl)			;5d73
	jp z,L_5D73		;5d74
	ld a,(hl)			;5d77
	ld (0d604h),a		;5d78   ; la cuenta, la ultima vez que se miro
	ret			;5d7b
espera_b_cuadros:
	ld hl,0d604h		;5d7c   ; la cuenta, la ultima vez que se miro
L_5D7F:
	ld a,(0d603h)		;5d7f   ; cuenta de cuadros
	sub (hl)			;5d82
	cp b			;5d83
	jr c,L_5D7F		;5d84
	ld a,(0d603h)		;5d86   ; cuenta de cuadros
	ld (hl),a			;5d89
	ret			;5d8a

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   el final del menu de cuantos juegan, repetido, y E5
;   0x5d8b..0x8000  (8821 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d8b  ................
	defb 000h,019h,019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5d9b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dab  ................
	defb 000h,019h,019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dbb  ................
	defb 06ch,06dh,06eh,06dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5dcb  lmnm............
	defb 000h,019h,019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5ddb  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5deb  ................
	defb 000h,019h,019h,000h,000h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5dfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5e9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5eab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5ebb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5ecb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5edb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5eeb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5efb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5f9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5fab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5fbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5fcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5fdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5feb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 5ffb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 600b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 601b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 602b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 603b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 604b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 605b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 606b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 607b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 608b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 609b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 60ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 60bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 60cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 60db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 60eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 60fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 610b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 611b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 612b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 613b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 614b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 615b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 616b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 617b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 618b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 619b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 61ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 61bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 61cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 61db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 61eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 61fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 620b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 621b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 622b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 623b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 624b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 625b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 626b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 627b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 628b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 629b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 62ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 62bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 62cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 62db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 62eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 62fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 630b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 631b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 632b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 633b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 634b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 635b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 636b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 637b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 638b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 639b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 63ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 63bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 63cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 63db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 63eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 63fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 640b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 641b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 642b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 643b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 644b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 645b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 646b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 647b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 648b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 649b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 64ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 64bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 64cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 64db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 64eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 64fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 650b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 651b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 652b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 653b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 654b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 655b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 656b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 657b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 658b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 659b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 65ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 65bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 65cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 65db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 65eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 65fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 660b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 661b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 662b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 663b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 664b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 665b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 666b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 667b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 668b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 669b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 66ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 66bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 66cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 66db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 66eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 66fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 670b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 671b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 672b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 673b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 674b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 675b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 676b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 677b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 678b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 679b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 67ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 67bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 67cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 67db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 67eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 67fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 680b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 681b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 682b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 683b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 684b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 685b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 686b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 687b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 688b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 689b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 68ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 68bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 68cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 68db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 68eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 68fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 690b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 691b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 692b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 693b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 694b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 695b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 696b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 697b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 698b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 699b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 69ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 69bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 69cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 69db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 69eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 69fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6a9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6aab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6abb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6acb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6adb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6aeb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6afb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6b9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6bab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6bbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6bcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6bdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6beb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6bfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6c9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6cab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6cbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6ccb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6cdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6ceb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6cfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6d9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6dab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6dbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6dcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6ddb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6deb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6dfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6e9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6eab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6ebb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6ecb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6edb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6eeb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6efb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6f9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6fab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6fbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6fcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6fdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6feb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 6ffb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 700b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 701b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 702b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 703b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 704b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 705b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 706b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 707b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 708b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 709b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 70ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 70bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 70cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 70db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 70eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 70fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 710b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 711b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 712b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 713b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 714b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 715b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 716b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 717b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 718b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 719b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 71ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 71bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 71cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 71db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 71eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 71fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 720b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 721b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 722b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 723b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 724b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 725b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 726b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 727b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 728b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 729b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 72ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 72bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 72cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 72db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 72eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 72fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 730b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 731b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 732b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 733b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 734b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 735b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 736b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 737b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 738b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 739b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 73ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 73bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 73cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 73db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 73eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 73fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 740b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 741b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 742b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 743b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 744b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 745b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 746b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 747b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 748b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 749b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 74ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 74bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 74cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 74db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 74eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 74fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 750b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 751b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 752b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 753b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 754b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 755b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 756b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 757b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 758b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 759b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 75ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 75bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 75cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 75db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 75eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 75fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 760b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 761b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 762b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 763b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 764b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 765b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 766b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 767b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 768b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 769b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 76ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 76bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 76cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 76db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 76eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 76fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 770b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 771b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 772b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 773b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 774b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 775b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 776b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 777b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 778b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 779b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 77ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 77bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 77cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 77db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 77eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 77fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 780b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 781b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 782b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 783b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 784b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 785b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 786b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 787b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 788b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 789b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 78ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 78bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 78cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 78db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 78eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 78fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 790b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 791b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 792b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 793b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 794b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 795b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 796b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 797b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 798b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 799b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 79ab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 79bb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 79cb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 79db  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 79eb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 79fb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7a9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7aab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7abb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7acb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7adb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7aeb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7afb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7b9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7bab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7bbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7bcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7bdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7beb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7bfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7c9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7cab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7cbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7ccb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7cdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7ceb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7cfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7d9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7dab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7dbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7dcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7ddb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7deb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7dfb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7e9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7eab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7ebb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7ecb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7edb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7eeb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7efb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f0b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f1b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f2b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f3b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f4b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f5b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f6b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f7b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f8b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7f9b  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7fab  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7fbb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7fcb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7fdb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h,0e5h	; 7feb  ................
	defb 0e5h,0e5h,0e5h,0e5h,0e5h	; 7ffb
