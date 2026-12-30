; ==========================================================================
; Rune Master III - la partida, disco 1 (disco 1, sector 010, se ejecuta en 4000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l462eh:	equ 0x0462e
l643ch:	equ 0x0643c

; ======================================================================
; CODIGO 0x4000..0x450a  (1290 bytes)
; ======================================================================


empieza:		; Lo carga el titulo con la partida ya puesta en D000
	ld a,0ffh		;4000   ; todavia no se puede llamar a la musica
	ld (0cf37h),a		;4002   ; la musica que suena
	call 0c800h		;4005   ; quita la interrupcion de cuadro en R#1
	ld sp,0d800h		;4008   ; la pila, en D800
	ld a,0c3h		;400b   ; un `jp`
	ld (0fd9ah),a		;400d   ; FD9A: el gancho de la interrupcion mientras esta la BIOS
	ld hl,interrupcion_con_la_bios		;4010
	ld (0fd9bh),hl		;4013   ; a donde salta el gancho
	ld hl,(00006h)		;4016   ; el puerto del VDP: hay que copiarlo antes de quitar la BIOS
	ld (0cfaeh),hl		;4019   ; el sector que se lee
	call 0c85dh		;401c   ; la RAM en la pagina 0: la musica vive en 0100
	ld hl,(0cfaeh)		;401f   ; el sector que se lee
	ld (00006h),hl		;4022
	ld a,0c3h		;4025   ; y la interrupcion, en 0038, sin pasar por la BIOS
	ld (00038h),a		;4027
	ld hl,interrupcion		;402a
	ld (00039h),hl		;402d
	call prepara_la_memoria		;4030
	call 0c803h		;4033   ; la vuelve a poner
	ld a,0feh		;4036   ; dos cuadros
	call 0c839h		;4038   ; espera: A vale 256 menos los cuadros
	call con_sprites		;403b
	ld ix,0d000h		;403e   ; de cada jugador, con que numero de heroe juega
	ld hl,05f09h		;4042   ; el orden de los cuatro
	ld b,004h		;4045   ; los cuatro
	ld de,00030h		;4047
L_404A:
	ld a,(ix+000h)		;404a   ; su turno
	ld (hl),a			;404d
	inc hl			;404e
	add ix,de		;404f
	djnz L_404A		;4051
	ld hl,(0d106h)		;4053   ; el dia: 0 si la partida es nueva
	ld a,h			;4056
	or l			;4057
	jr z,L_4079		;4058
	call 0c860h		;405a   ; vuelve a poner la BIOS
	ld hl,00591h		;405d   ; sector 591
	ld de,0d000h		;4060   ; los dos sectores de la partida guardada
	ld b,002h		;4063   ; 2 sectores
	xor a			;4065
	call 0c103h		;4066   ; lee B sectores desde el HL en DE
	call 0c85dh		;4069   ; pone la RAM donde esta la BIOS
	ld hl,0d108h		;406c   ; las casillas de sucesos, como estaban al guardar
	ld de,053edh		;406f   ; que pasa en cada casilla
	ld bc,000a5h		;4072
	ldir		;4075   ; 165 bytes
	jr L_407F		;4077
L_4079:
	ld hl,00001h		;4079   ; el primer dia
	ld (0d106h),hl		;407c   ; que dia es
L_407F:
	call pon_el_dia		;407f
	call pinta_a_los_cuatro		;4082   ; abajo
	ld hl,06a7dh		;4085   ; los colores de la partida
	call 0c830h		;4088   ; sube los colores desde lo que haya hasta los de HL
	ld a,003h		;408b   ; musica del mapa
	call 0c872h		;408d   ; toca lo que diga A y, si es musica, la apunta
L_4090:
	xor a			;4090   ; los textos comunes
	call pon_los_textos		;4091
	ld a,(0d0f1h)		;4094   ; a quien le toca
	dec a			;4097
	ld de,06a0eh		;4098   ; las fichas de los cuatro
	call 0c866h		;409b   ; HL = la entrada A de la lista de direcciones DE
	call pinta_su_ficha		;409e   ; su ficha, a D0C0
L_40A1:
	ld a,(0d0c1h)		;40a1   ; que heroe es
	ld (0cfbah),a		;40a4   ; que heroe juega
	ld hl,(0d0d9h)		;40a7   ; donde esta
	call 0c83fh		;40aa   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;40ad   ; pinta el mapa de alrededor
	ld a,(0d0c0h)		;40b0   ; la ficha del que juega: su turno, de 1 a 4
	ld (04cd1h),a		;40b3   ; a quien no hay que pintar
	call pinta_a_los_demas		;40b6   ; los otros tres, si se ven
	ld bc,(0d0c0h)		;40b9   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;40bd   ; y el suyo encima
	call 0c85ah		;40c0   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,(0d0e0h)		;40c3   ; turnos que descansa, y lo que gana
	ld b,a			;40c6   ; los cuatro bits de abajo: turnos que le quedan de descanso
	and 00fh		;40c7
	jr z,turno_sin_descanso		;40c9
	ld l,a			;40cb   ; cuantos
	ld h,000h		;40cc
	call numero		;40ce   ; HL en cinco letras, sin ceros delante
	ld a,023h		;40d1   ; texto 23: A [héroe] le quedan [n] turnos de descanso.
	call dice		;40d3   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e2h		;40d6   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;40d9   ; bit 5: este turno ya esta visto
	call espera_la_barra		;40db   ; el ordenador solo hace una pausa
	ld a,(0d0e0h)		;40de   ; turnos que descansa, y lo que gana
	ld b,a			;40e1
	and 00fh		;40e2
	dec a			;40e4
	jr z,L_40F2		;40e5   ; el ultimo turno de descanso
	ld c,a			;40e7
	ld a,b			;40e8
	and 0f0h		;40e9
	or c			;40eb   ; uno menos
	ld (0d0e0h),a		;40ec   ; turnos que descansa, y lo que gana
	jp acaba_el_turno		;40ef
L_40F2:
	ld (0d0e0h),a		;40f2   ; se acabo el descanso
	ld a,b			;40f5
	and 0f0h		;40f6   ; los cuatro bits de arriba: lo que ganaba por descansar
	jp z,acaba_el_turno		;40f8
	rrca			;40fb
	rrca			;40fc
	rrca			;40fd
	rrca			;40fe
	ld hl,0d0c0h		;40ff   ; la ficha del que juega: su turno, de 1 a 4
	ld de,(0d0e1h)		;4102   ; que cualidad
	ld d,000h		;4106
	add hl,de			;4108
	add a,(hl)			;4109   ; se le suma
	ld (hl),a			;410a
	jp acaba_el_turno		;410b
turno_sin_descanso:
	ld a,(0d0e2h)		;410e   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 0,a		;4111   ; bit 0: retenido por el rio o por la nieve
	jr z,pide_el_dado		;4113
	ld hl,0d0e2h		;4115   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4118   ; bit 5: ya esta visto
	ld hl,(0d0e3h)		;411a   ; la rutina que lo retuvo: tira otra vez el dado
	call 0c869h		;411d   ; para llamar a la rutina que diga HL
L_4120:
	ld a,(0d0e2h)		;4120   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 0,a		;4123   ; aviso 0: retenido
	jp nz,acaba_el_turno		;4125   ; sigue sin poder pasar
	ld a,(04630h)		;4128   ; lo que le deja andar
	jp anda_lo_que_salga		;412b
pide_el_dado:
	call 0c80fh		;412e   ; limpia el cuadro de texto
	ld a,020h		;4131   ; texto 20: Le toca a [héroe]. Tira el dado.
	call dice		;4133   ; escribe en el cuadro el texto A de la lista de A800
	xor a			;4136
	ld (0656bh),a		;4137   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld (0656ch),a		;413a   ; lo que quiere hacer el ordenador
	call 0c86ch		;413d   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,espera_el_dado		;4140   ; el ordenador no mira las teclas
	call 0c86fh		;4142   ; los 30 cuadros que el ordenador espera antes de contestar
	jp piensa_el_ordenador		;4145   ; decide que hacer antes de tirar el dado
espera_el_dado:
	call espera_un_cuadro		;4148
	ld a,(0cf49h)		;414b   ; lo que se acaba de apretar
	bit 5,a		;414e   ; SHIFT: el menu
	jp nz,menu_de_ordenes		;4150   ; SHIFT
	bit 4,a		;4153   ; la barra: tira
	jr nz,tira_el_dado		;4155
	bit 6,a		;4157   ; F1: guardar la partida
	jp nz,guarda_la_partida		;4159
	jp espera_el_dado		;415c
tira_el_dado:
	call 0c80fh		;415f   ; limpia el cuadro de texto
	ld a,001h		;4162   ; un dado
	call echa_los_dados		;4164
L_4167:
	call espera_los_dados		;4167   ; hasta que se paren todos
	call suma_los_dados		;416a
anda_lo_que_salga:
	ld l,a			;416d
	ld de,08048h		;416e   ; las casillas que le quedan, en el cuadro
	call pon_dos_cifras		;4171
	call espera_un_poco		;4174
	call borra_los_dados		;4177   ; quita los dados de la pantalla
	call anda		;417a   ; anda hasta donde haya que parar
	ld a,(0656bh)		;417d   ; FF: ha ganado la partida
	cp 0ffh		;4180
	jp z,final		;4182   ; el dibujo del que ha ganado y el texto, que va subiendo
	call mira_la_casilla		;4185   ; lo que haya en la casilla
	call musica_del_mapa		;4188   ; si no esta puesta ya
	ld a,(04630h)		;418b   ; le quedan pasos: sigue
	or a			;418e
	jr nz,anda_lo_que_salga		;418f
acaba_el_turno:
	ld a,008h		;4191
	ld (048e8h),a		;4193   ; la columna de la cara
	call musica_del_mapa		;4196   ; si no esta puesta ya
	ld a,(0d0e2h)		;4199   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 5,a		;419c   ; bit 5: si ya ha habido suceso, no hay encuentro
	jr nz,pasa_el_turno		;419e
	ld hl,(0d0d9h)		;41a0   ; en que casilla esta
	call 0c83fh		;41a3   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;41a6   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;41a9   ; la ficha del que juega: su turno, de 1 a 4
	ld (04cd1h),a		;41ac   ; a quien no hay que pintar
	call pinta_a_los_demas		;41af   ; A cada uno, si cae dentro de la ventana
	ld bc,(0d0c0h)		;41b2   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;41b6
	ld hl,06adah		;41b9   ; la orden que ensena la ventana
	call 0c806h		;41bc   ; da al VDP la orden de 15 bytes de HL
	call encuentro		;41bf   ; un enemigo o un general, al azar
	call musica_del_mapa		;41c2   ; si no esta puesta ya
pasa_el_turno:
	ld hl,0d0e2h		;41c5   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 5,(hl)		;41c8   ; aviso 5: suceso ya visto
	ld a,(0d0f1h)		;41ca   ; la ficha vuelve a su sitio
	dec a			;41cd
	ld de,06a0eh		;41ce   ; las fichas de los cuatro
	call 0c866h		;41d1   ; HL = la entrada A de la lista de direcciones DE
	ex de,hl			;41d4
	ld hl,0d0c0h		;41d5   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;41d8
	ldir		;41db   ; 48 bytes
	ld hl,0d0f1h		;41dd   ; a quien le toca, de 1 a 4
	ld a,(hl)			;41e0
	cp 004h		;41e1   ; tras el cuarto, un dia mas
	jr z,L_41E9		;41e3
	inc (hl)			;41e5
	jp L_4090		;41e6
L_41E9:
	ld (hl),001h		;41e9
	ld hl,(0d106h)		;41eb   ; que dia es
	inc hl			;41ee
	ld (0d106h),hl		;41ef   ; que dia es
	call pon_el_dia		;41f2
	jp L_4090		;41f5
piensa_el_ordenador:		; Decide que hacer antes de tirar el dado
	ld a,(0d0dch)		;41f8   ; los hombres que puede llevar
	srl a		;41fb   ; la cuarta parte de lo que puede llevar
	srl a		;41fd
	ld c,a			;41ff
	ld a,(0d0c2h)		;4200   ; sus hombres
	cp c			;4203   ; con mas de eso no se preocupa
	jp nc,el_ordenador_y_sus_objetos		;4204
	ld hl,0d0d1h		;4207   ; sus objetos
	ld b,008h		;420a
	ld c,004h		;420c   ; los tres primeros curan
L_420E:
	ld a,(hl)			;420e
	or a			;420f
	jr z,L_4215		;4210
	cp c			;4212
	jr c,L_4225		;4213
L_4215:
	inc hl			;4215   ; el siguiente hueco
	djnz L_420E		;4216
	ld a,(0d0c3h)		;4218   ; sin pildoras: si le llega para la tactica que cura
	cp 028h		;421b
	jp c,tira_el_dado		;421d
	ld hl,0656ch		;4220   ; bit 3: que use una tactica
	set 3,(hl)		;4223   ; que use la tactica que cura
L_4225:
	ld hl,0656ch		;4225   ; bit 0: que se cure
	set 0,(hl)		;4228   ; que se cure con un objeto
	jp menu_de_ordenes		;422a   ; SHIFT
cura_la_enfermedad:
	ld hl,0d0d1h		;422d   ; su arma
	ld b,008h		;4230
	ld c,003h		;4232   ; solo valen las dos primeras pildoras
	jr L_420E		;4234
el_ordenador_y_sus_objetos:
	call 0c84eh		;4236   ; un numero al azar de 0 a 255, en A
	cp 020h		;4239   ; una de cada ocho veces
	jp c,mira_que_lleva		;423b
	ld a,(0d0e2h)		;423e   ; bit 1: enfermo
	bit 1,a		;4241   ; aviso 1: enfermo
	jr nz,cura_la_enfermedad		;4243
	jp tira_el_dado		;4245
mira_que_lleva:
	ld a,005h		;4248   ; 5: la carta secreta
	call lo_lleva		;424a   ; Z si el objeto A esta entre los ocho suyos
	jr z,usa_la_carta		;424d
	ld a,006h		;424f   ; 6: el caballo veloz
	call lo_lleva		;4251   ; Z si el objeto A esta entre los ocho suyos
	jr z,L_426D		;4254
	ld a,007h		;4256   ; 7: el libro de Sun Wu
	call lo_lleva		;4258   ; Z si el objeto A esta entre los ocho suyos
	jr z,L_4275		;425b
	ld a,(0d0c3h)		;425d   ; sus MP
	cp 028h		;4260
	jp c,tira_el_dado		;4262
	ld hl,0656ch		;4265   ; lo que quiere hacer el ordenador
	set 3,(hl)		;4268   ; que use la tactica que cura
	jp menu_de_ordenes		;426a   ; SHIFT
L_426D:
	ld hl,0656ch		;426d   ; lo que quiere hacer el ordenador
	set 1,(hl)		;4270   ; que mande la carta
	jp menu_de_ordenes		;4272   ; SHIFT
L_4275:
	ld hl,0656ch		;4275   ; lo que quiere hacer el ordenador
	set 2,(hl)		;4278   ; que use el caballo
	jp menu_de_ordenes		;427a   ; SHIFT
usa_la_carta:
	ld a,(0d0e6h)		;427d   ; cuantos generales tiene
	cp 005h		;4280   ; con cinco generales no cabe otro
	jp z,tira_el_dado		;4282
	ld a,003h		;4285
	ld (0656ch),a		;4287   ; lo que quiere hacer el ordenador
	jp menu_de_ordenes		;428a   ; SHIFT
lo_lleva:		; Z si el objeto A esta entre los ocho suyos
	ld hl,0d0d1h		;428d   ; su arma
	ld bc,00008h		;4290
	cpir		;4293
	ret			;4295
espera_un_cuadro:
	ld hl,0cf54h		;4296   ; la interrupcion la pone a 0
	ld (hl),001h		;4299
L_429B:
	ld a,(hl)			;429b   ; la interrupcion lo pone a 0
	or a			;429c
	jr nz,L_429B		;429d
	ret			;429f
guarda_la_partida:
	ld a,014h		;42a0   ; ruido de aceptar
	call 0c872h		;42a2   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;42a5   ; limpia el cuadro de texto
	ld hl,06a16h		;42a8   ; «Guardas?»
	call 0c851h		;42ab   ; escribe el texto de HL en el cuadro
	ld a,(0cfb1h)		;42ae   ; la respuesta: 0 si, 1 no
	or a			;42b1   ; dijo que no
	jr z,L_42BA		;42b2
	call 0c80fh		;42b4   ; limpia el cuadro de texto
	jp pide_el_dado		;42b7
L_42BA:
	ld a,001h		;42ba   ; que se vuelva a mirar el disco
	ld (053adh),a		;42bc   ; 1: en 8000 estan los generales y no la ciudad
	ld hl,053edh		;42bf   ; las casillas de sucesos van con la partida
	ld de,0d108h		;42c2   ; lo que se guarda de las casillas
	ld bc,000a5h		;42c5
	ldir		;42c8   ; 165 bytes
mete_el_disco:
	call 0c80fh		;42ca   ; limpia el cuadro de texto
	ld hl,00000h		;42cd   ; sector 000
	ld b,001h		;42d0   ; 1 sectores
	call 0c80ch		;42d2   ; B sectores desde el HL, a 8000
	ld hl,(08003h)		;42d5   ; el nombre del disco
	xor a			;42d8   ; 72 33: el principio del nombre del disco, «r31»
	ld de,03372h		;42d9
	sbc hl,de		;42dc
	jr nz,disco_equivocado		;42de
	ld a,(08005h)		;42e0   ; el numero del disco
	cp 031h		;42e3   ; y el numero: 1
	jr nz,disco_equivocado		;42e5
	call 00f87h		;42e7   ; calla
	call 0c800h		;42ea   ; sin interrupcion mientras escribe
	call 0c860h		;42ed   ; vuelve a poner la BIOS
	ld hl,0d000h		;42f0   ; las fichas de los cuatro
	ld de,00591h		;42f3
	ld b,002h		;42f6   ; sectores 591 y 592
	xor a			;42f8
	call 0c106h		;42f9   ; escribe B sectores
	jr c,disco_protegido		;42fc   ; si falla la escritura, lo dice
	call 0c85dh		;42fe   ; pone la RAM donde esta la BIOS
	call 0c803h		;4301   ; la vuelve a poner
	call 0c80fh		;4304   ; limpia el cuadro de texto
	ld a,003h		;4307   ; musica del mapa
	call 0c872h		;4309   ; toca lo que diga A y, si es musica, la apunta
	jp pide_el_dado		;430c
disco_equivocado:
	call 0c80fh		;430f   ; limpia el cuadro de texto
	ld hl,06a45h		;4312   ; «Mete el disco»
	call 0c851h		;4315   ; escribe el texto de HL en el cuadro
	call espera_la_barra		;4318   ; el ordenador solo hace una pausa
	jp mete_el_disco		;431b
disco_protegido:
	call 0c85dh		;431e   ; pone la RAM donde esta la BIOS
	call 0c803h		;4321   ; la vuelve a poner
	ld hl,06a21h		;4324   ; «Quita la proteccion»
	call 0c851h		;4327   ; escribe el texto de HL en el cuadro
	call espera_la_barra		;432a   ; el ordenador solo hace una pausa
	jp mete_el_disco		;432d
interrupcion:		; Con la RAM en la pagina 0
	di			;4330   ; guarda todos los registros
	push hl			;4331
	push de			;4332
	push bc			;4333
	push af			;4334
	exx			;4335
	ex af,af'			;4336
	push hl			;4337
	push de			;4338
	push bc			;4339   ; tambien los registros de reserva
	push af			;433a   ; los de indice tambien
	push iy		;433b
	push ix		;433d
	jr cada_cuadro		;433f
interrupcion_con_la_bios:		; La llama el gancho FD9A
	pop hl			;4341   ; la direccion de vuelta a la BIOS sobra
	di			;4342
cada_cuadro:
	ld bc,(00006h)		;4343   ; puerto de lectura del VDP
	inc c			;4347   ; el estado 0: quita el aviso
	in a,(c)		;4348
	ld a,(06875h)		;434a   ; 0 mientras no este el final en marcha
	or a			;434d
	jp z,L_43AB		;434e
	ld b,001h		;4351   ; estado 1
	out (c),b		;4353
	ld b,08fh		;4355   ; registro 15: el estado 1
	out (c),b		;4357
	in a,(c)		;4359   ; su bit 0: el aviso de linea
	ld b,000h		;435b   ; estado 0
	out (c),b		;435d
	ld b,08fh		;435f   ; registro 15: que estado se lee
	out (c),b		;4361
	ei			;4363
	bit 0,a		;4364   ; cual de los dos avisos ha sido
	jr z,L_438C		;4366
	ld bc,(00007h)		;4368   ; puerto de escritura del VDP
	inc c			;436c
	ld a,03fh		;436d
	out (c),a		;436f
	ld a,082h		;4371   ; registro 2: que pagina se ensena
	out (c),a		;4373
	ld a,(06877h)		;4375   ; el registro 23 del texto
	out (c),a		;4378
	ld a,097h		;437a   ; registro 23: por que linea empieza la pantalla
	out (c),a		;437c
parte_de_arriba:		; En el final, el texto sube por debajo del dibujo
	ld a,(0f3dfh)		;437e   ; copia del registro 0 del VDP
	and 0efh		;4381
	out (c),a		;4383
	ld a,080h		;4385   ; registro 0: modo de pantalla
	out (c),a		;4387
el_dibujo_del_final:
	jp fin_del_cuadro		;4389
L_438C:
	ld bc,(00007h)		;438c   ; puerto de escritura del VDP
	inc c			;4390
	ld a,01fh		;4391
	out (c),a		;4393
	ld a,082h		;4395   ; registro 2: que pagina se ensena
	out (c),a		;4397
	xor a			;4399
	out (c),a		;439a
	ld a,097h		;439c   ; registro 23: por que linea empieza la pantalla
	out (c),a		;439e
	ld a,(0f3dfh)		;43a0   ; copia del registro 0 del VDP
	or 010h		;43a3
	out (c),a		;43a5
	ld a,080h		;43a7   ; registro 0: modo de pantalla
	out (c),a		;43a9
L_43AB:
	ld hl,0cf53h		;43ab   ; las cuentas de los cuadros
	inc (hl)			;43ae
	ld a,(067ebh)		;43af   ; los dados que haya rodando
	or a			;43b2
	call nz,pinta_los_dados		;43b3
	ld a,(0cf4dh)		;43b6   ; si hay colores nuevos
	or a			;43b9
	call nz,0c836h		;43ba   ; pasa al VDP los colores de D670
	call 0c82ah		;43bd   ; los mandos
	ld a,(0cf49h)		;43c0   ; F2: sin animaciones
	bit 7,a		;43c3   ; F2
	jr z,L_43CF		;43c5
	ld a,(0cf55h)		;43c7   ; 1: sin animaciones (F2)
	xor 001h		;43ca
	ld (0cf55h),a		;43cc   ; 1: sin animaciones (F2)
L_43CF:
	ld a,(00000h)		;43cf   ; si en 0000 no esta la BIOS
	cp 0f3h		;43d2
	jr z,L_43DE		;43d4
	ld a,(0cf37h)		;43d6   ; o si no se puede llamar
	cp 0ffh		;43d9
	call nz,00100h		;43db   ; un cuadro de musica
L_43DE:
	xor a			;43de
	ld (0cf54h),a		;43df   ; la interrupcion la pone a 0
fin_del_cuadro:
	pop ix		;43e2
	pop iy		;43e4
	pop af			;43e6   ; y los devuelve en el orden contrario
	pop bc			;43e7
	pop de			;43e8
	pop hl			;43e9
	ex af,af'			;43ea
	exx			;43eb
	pop af			;43ec   ; los de reserva
	pop bc			;43ed
	pop de			;43ee
	pop hl			;43ef
	ei			;43f0
	ret			;43f1
enciende_la_pantalla:
	ld a,(0f3e0h)		;43f2   ; copia del registro 1 del VDP
	or 040h		;43f5
	jr escribe_r1		;43f7
apaga_la_pantalla:
	ld a,(0f3e0h)		;43f9   ; copia del registro 1 del VDP
	and 0bfh		;43fc
	jr escribe_r1		;43fe
con_sprites:
	call enciende_la_pantalla		;4400
	jp activa_los_sprites		;4403
sin_sprites:
	call apaga_la_pantalla		;4406
	jp quita_los_sprites		;4409
escribe_r1:
	ld e,081h		;440c   ; registro 1
	ld (0f3e0h),a		;440e   ; copia del registro 1 del VDP
escribe_el_registro:
	di			;4411
	ld bc,(00007h)		;4412   ; puerto de escritura del VDP
	inc c			;4416
	out (c),a		;4417
	out (c),e		;4419
	ei			;441b
	ret			;441c
activa_los_sprites:
	ld a,(0ffe7h)		;441d   ; copia del registro 8 del VDP
	and 0fdh		;4420
	jr escribe_r8		;4422
quita_los_sprites:
	ld a,(0ffe7h)		;4424   ; copia del registro 8 del VDP
	or 002h		;4427
escribe_r8:
	ld (0ffe7h),a		;4429   ; copia del registro 8 del VDP
	ld e,088h		;442c
	jp escribe_el_registro		;442e
dice:		; Escribe en el cuadro el texto A de la lista de A800
	ld de,(0a800h)		;4431   ; los textos: primero, la lista
	call 0c866h		;4435   ; HL = la entrada A de la lista de direcciones DE
	jp 0c851h		;4438   ; escribe el texto de HL en el cuadro
dice_en:		; Igual, en la columna E y la linea D
	push de			;443b
	ld de,(0a800h)		;443c   ; los textos: primero, la lista
	call 0c866h		;4440   ; HL = la entrada A de la lista de direcciones DE
	pop de			;4443
	jp 0c854h		;4444   ; escribe el texto de HL en la columna E y la linea D
borra_los_dados:		; Las seis fichas de los dados, a cero
	ld hl,0d200h		;4447   ; las fichas de los dados o de las estrellas
	ld de,0d201h		;444a
	ld bc,0005fh		;444d
	ld (hl),000h		;4450
	ldir		;4452
	ld a,001h		;4454
	ld (067ebh),a		;4456   ; 1: hay dados que pintar
	ret			;4459
byte_de_la_tabla:		; A = el byte E de la tabla HL
	ld d,000h		;445a
	add hl,de			;445c
	ld a,(hl)			;445d
	ret			;445e
musica_del_mapa:		; Si no esta puesta ya
	ld a,(0cf37h)		;445f   ; la musica que suena
	cp 003h		;4462
	ret z			;4464
L_4465:
	call 00f87h		;4465   ; calla
	ld a,003h		;4468
	ld (0cf37h),a		;446a   ; la musica que suena
	jp 00fc3h		;446d   ; toca lo que diga A
espera_un_poco:
	call 0c86ch		;4470   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_447A		;4473
	ld a,(0cf55h)		;4475   ; con F2, no
	or a			;4478
	ret nz			;4479
L_447A:
	ld a,0ech		;447a   ; veinte cuadros
	jp 0c839h		;447c   ; espera: A vale 256 menos los cuadros
mira_el_mapa:		; Con las flechas se pasea por todo el mapa
	call 0c80fh		;447f   ; limpia el cuadro de texto
	ld a,001h		;4482   ; que se pinte tambien al que juega
	ld (0450ch),a		;4484   ; 1: se esta mirando el mapa
	ld hl,(0d0d9h)		;4487   ; en que casilla esta
L_448A:
	ld (0450ah),hl		;448a   ; donde mira
	ld (0cf5dh),hl		;448d   ; el centro de la ventana
	call 0c83fh		;4490   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;4493   ; pinta las 7 por 7 baldosas de D6B0
	call pinta_a_los_demas		;4496   ; A cada uno, si cae dentro de la ventana
	ld hl,06adah		;4499   ; la orden que ensena la ventana
	call 0c806h		;449c   ; da al VDP la orden de 15 bytes de HL
pasea:
	call espera_un_cuadro		;449f
	ld a,(0cf48h)		;44a2   ; lo que esta apretado
	bit 5,a		;44a5   ; SHIFT: vuelve al menu
	jp nz,deja_de_mirar		;44a7
	call mueve_la_vista		;44aa   ; con acarreo si se ha movido
	jr c,L_448A		;44ad
	jr pasea		;44af
mueve_la_vista:		; Con acarreo si se ha movido
	bit 0,a		;44b1   ; arriba
	jr nz,vista_arriba		;44b3
	bit 1,a		;44b5   ; abajo
	jr nz,vista_abajo		;44b7
	bit 2,a		;44b9   ; izquierda
	jr nz,vista_izquierda		;44bb
	bit 3,a		;44bd   ; derecha
	jr nz,vista_derecha		;44bf
L_44C1:
	xor a			;44c1   ; nada: sin acarreo
	ret			;44c2
vista_arriba:
	ld de,0ffe0h		;44c3   ; una fila son 32 casillas
	jr vista_nueva		;44c6
vista_abajo:
	ld de,00020h		;44c8
	jr vista_nueva		;44cb
vista_izquierda:
	ld a,(0450ah)		;44cd   ; la casilla que se mira
	and 01fh		;44d0
	cp 003h		;44d2   ; el borde del mapa
	jr z,L_44C1		;44d4
	ld de,0ffffh		;44d6   ; las subranuras
	jr vista_nueva		;44d9
vista_derecha:
	ld a,(0450ah)		;44db   ; la casilla que se mira
	and 01fh		;44de
	cp 01ch		;44e0   ; el borde del mapa
	jr z,L_44C1		;44e2
	ld de,00001h		;44e4
vista_nueva:
	ld hl,(0450ah)		;44e7   ; la casilla que se mira
	add hl,de			;44ea
	ld a,h			;44eb
	or a			;44ec   ; las tres primeras filas no se ensenan
	jr nz,L_44F6		;44ed
	ld a,l			;44ef
	and 0f0h		;44f0
	cp 060h		;44f2
	jr c,L_44C1		;44f4
L_44F6:
	cp 007h		;44f6   ; ni las ultimas
	jr nz,L_4501		;44f8
	ld a,l			;44fa
	and 0f0h		;44fb
	cp 0a0h		;44fd
	jr nc,L_44C1		;44ff
L_4501:
	scf			;4501   ; que se mueva
	ret			;4502
deja_de_mirar:
	xor a			;4503
	ld (0450ch),a		;4504   ; 1: se esta mirando el mapa
	jp L_40A1		;4507

; ----------------------------------------------------------------------
; DATOS la_casilla_que_se_mira: La casilla que se mira
;   0x450a..0x450c  (2 bytes)
DATA_la_casilla_que_se_mira:
	defb 000h,000h	; 450a

; ----------------------------------------------------------------------
; DATOS 1_se_esta_mirando_el_mapa: 1: se esta mirando el mapa
;   0x450c..0x450d  (1 bytes)
DATA_450C:
	defb 000h	; 450c

; ======================================================================
; CODIGO 0x450d..0x455d  (80 bytes)
; ======================================================================


pinta_a_los_cuatro:		; Abajo: el nombre y los hombres de cada uno
	ld a,(0d0f1h)		;450d   ; a quien le toca, de 1 a 4
	ld (0455dh),a		;4510   ; el turno, guardado
	ld a,001h		;4513
	ld (0d0f1h),a		;4515   ; a quien le toca, de 1 a 4
L_4518:
	ld a,(0d0f1h)		;4518   ; a quien le toca, de 1 a 4
	dec a			;451b
	ld l,030h		;451c
	call 0c84bh		;451e   ; A por L, en DE
	ld hl,0d000h		;4521   ; su ficha
	add hl,de			;4524
	ld de,0d0c0h		;4525   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;4528
	ldir		;452b   ; 48 bytes
	call pon_los_hombres_abajo		;452d
	ld a,(0d0c1h)		;4530   ; que heroe es
	ld de,06b08h		;4533   ; los nombres de los heroes
	call 0c866h		;4536   ; HL = la entrada A de la lista de direcciones DE
	push hl			;4539
	ld l,030h		;453a
	ld a,(0d0f1h)		;453c   ; a quien le toca, de 1 a 4
	dec a			;453f
	call 0c84bh		;4540   ; A por L, en DE
	ld a,e			;4543   ; 48 puntos cada uno
	add a,040h		;4544
	ld e,a			;4546
	ld d,0a8h		;4547
	pop hl			;4549
	call 0c854h		;454a   ; escribe el texto de HL en la columna E y la linea D
	ld hl,0d0f1h		;454d   ; a quien le toca, de 1 a 4
	ld a,(hl)			;4550
	cp 004h		;4551
	jr z,deja_el_turno		;4553
	inc (hl)			;4555
	jr L_4518		;4556
deja_el_turno:
	ld a,(0455dh)		;4558   ; el turno, guardado
	ld (hl),a			;455b
	ret			;455c

; ----------------------------------------------------------------------
; DATOS el_turno_guardado: El turno, guardado
;   0x455d..0x455e  (1 bytes)
DATA_el_turno_guardado:
	defb 000h	; 455d

; ======================================================================
; CODIGO 0x455e..0x462f  (209 bytes)
; ======================================================================


prepara_la_memoria:
	ld hl,047c6h		;455e   ; donde se escribe un numero
	ld (0cfbfh),hl		;4561   ; las cifras del numero
	ld hl,04c96h		;4564   ; que hace el ordenador ante un si o no
	ld (0cfa9h),hl		;4567   ; que hace el ordenador ante un si o no
	ld hl,06b08h		;456a   ; los nombres de los cuatro
	ld (0cfbdh),hl		;456d   ; los nombres de los cuatro heroes
	ld hl,06b3eh		;4570   ; el de «vacio»
	ld (0cfbbh),hl		;4573   ; el nombre del otro
	call borra_los_dados		;4576   ; las seis fichas de los dados, a cero
	ld hl,0d670h		;4579   ; los colores que se estan viendo
	ld de,0d671h		;457c
	ld bc,0001fh		;457f
	ld (hl),000h		;4582
	ldir		;4584
	ld a,001h		;4586
	ld (0cf4dh),a		;4588   ; 1: hay colores que pasar al VDP
	ret			;458b
echa_los_dados:		; A = cuantos
	ld (0462fh),a		;458c   ; cuantos dados
	ld hl,0d200h		;458f   ; fuera los que hubiera
	ld de,00010h		;4592   ; de 16 en 16 bytes
	ld (04632h),hl		;4595   ; la ficha del dado
	ld b,006h		;4598
L_459A:
	ld (hl),000h		;459a   ; sin dado
	add hl,de			;459c
	djnz L_459A		;459d
	ld hl,0d200h		;459f   ; las fichas de los dados o de las estrellas
	exx			;45a2
	ld hl,04634h		;45a3   ; como sale cada dado: columna, linea, suelo y velocidades
	ld b,a			;45a6
pon_un_dado:
	ld a,(hl)			;45a7   ; la forma de tirarlo de este dado
	ld (06a66h),a		;45a8   ; su columna
	inc hl			;45ab
	ld a,(hl)			;45ac
	ld (06a68h),a		;45ad   ; su linea
	inc hl			;45b0
	ld a,(hl)			;45b1   ; linea y columna de salida
	ld (06a6dh),a		;45b2   ; su suelo
	inc hl			;45b5
	ld e,(hl)			;45b6
	inc hl			;45b7
	ld d,(hl)			;45b8
	ld (06a69h),de		;45b9   ; velocidad de lado
	inc hl			;45bd
	ld e,(hl)			;45be
	inc hl			;45bf
	ld d,(hl)			;45c0
	ld (06a6bh),de		;45c1   ; velocidad de arriba abajo
	inc hl			;45c5
	exx			;45c6
	ld hl,06a63h		;45c7   ; la ficha de un dado, al salir
	ld de,(04632h)		;45ca   ; la ficha del dado
	ld bc,00010h		;45ce
	ldir		;45d1   ; 16 bytes
	ld hl,(04632h)		;45d3   ; la ficha del dado
	ld de,00010h		;45d6
	add hl,de			;45d9
	ld (04632h),hl		;45da   ; la ficha del dado
	exx			;45dd
	djnz pon_un_dado		;45de
	exx			;45e0
	ld a,(0cf53h)		;45e1   ; mezcla el azar con los cuadros que han pasado
	ld hl,0cfach		;45e4   ; la semilla del azar
	add a,(hl)			;45e7
	inc hl			;45e8
	ld c,(hl)			;45e9
	ld (hl),a			;45ea
	dec hl			;45eb
	ld (hl),c			;45ec
	ld a,01bh		;45ed   ; ruido del dado
	jp 0c872h		;45ef   ; toca lo que diga A y, si es musica, la apunta
espera_los_dados:		; Hasta que se paren todos
	call espera_un_cuadro		;45f2
	call mueve_los_dados		;45f5
	ld hl,0d200h		;45f8   ; las fichas de los dados o de las estrellas
	ld de,00010h		;45fb
	ld bc,(l462eh)		;45fe
L_4602:
	ld a,(hl)			;4602   ; 2: parado
	cp 002h		;4603
	jr nz,espera_los_dados		;4605
	add hl,de			;4607   ; el dado siguiente
	djnz L_4602		;4608
	ret			;460a
suma_los_dados:
	ld hl,0d200h		;460b   ; las fichas de los dados o de las estrellas
	ld de,0000fh		;460e
	ld bc,(l462eh)		;4611
	ld c,000h		;4615
L_4617:
	ld a,(hl)			;4617
	cp 002h		;4618
	jr nz,L_462A		;461a
	inc hl			;461c
	ld a,(hl)			;461d   ; la cara, de 0 a 11
	cp 006h		;461e
	jr c,L_4624		;4620   ; las caras de 6 a 11 son las mismas con el dado girado
	sub 006h		;4622
L_4624:
	inc a			;4624   ; cada una vale uno mas
	add a,c			;4625
	ld c,a			;4626
	add hl,de			;4627
	djnz L_4617		;4628
L_462A:
	ld a,c			;462a
	ld (04630h),a		;462b   ; lo que ha salido, o los pasos que quedan
L_462E:
	ret			;462e

; ----------------------------------------------------------------------
; DATOS cuantos_dados: Cuantos dados
;   0x462f..0x4630  (1 bytes)
DATA_cuantos_dados:
	defb 000h	; 462f

; ----------------------------------------------------------------------
; DATOS lo_que_ha_salido_o_los_pasos: Lo que ha salido, o los pasos que quedan
;   0x4630..0x4631  (1 bytes)
DATA_lo_que_ha_salido_o_los_pasos:
	defb 000h	; 4630

; ----------------------------------------------------------------------
; DATOS los_pasos_que_quedaban: Los pasos que quedaban
;   0x4631..0x4632  (1 bytes)
DATA_los_pasos_que_quedaban:
	defb 000h	; 4631

; ----------------------------------------------------------------------
; DATOS la_ficha_del_dado: La ficha del dado
;   0x4632..0x4634  (2 bytes)
DATA_la_ficha_del_dado:
	defb 000h,000h	; 4632

; ----------------------------------------------------------------------
; DATOS como_sale_cada_dado_columna_linea_suel: Como sale cada dado: columna,
;   linea, suelo y velocidades
;   0x4634..0x465e  (42 bytes)
DATA_como_sale_cada_dado_columna_linea_suel:
	defb 0f8h,090h,070h,080h,0feh,000h,0fch,0f8h,094h,064h,058h,0feh,0a0h,0fbh,0f8h,092h	; 4634  ..p......dX.....
	defb 06ch,0a8h,0feh,0e0h,0fbh,0f8h,08eh,078h,030h,0feh,040h,0fch,0f8h,090h,074h,0d0h	; 4644  l......x0.@...t.
	defb 0feh,020h,0fch,0f8h,094h,068h,008h,0feh,0c0h,0fbh	; 4654  . ...h....

; ======================================================================
; CODIGO 0x465e..0x4717  (185 bytes)
; ======================================================================


pinta_una_cara:		; La cara de un general son cuatro piezas: pelo, cejas y ojos, nariz y boca
	ld bc,00618h		;465e   ; veinticuatro puntos de ancho, seis por fila
	ld l,000h		;4661
	call donde_esta_la_pieza		;4663   ; de la pieza a su columna y su linea en la lamina
	ld (04728h),a		;4666   ; su linea
	call por_24		;4669
	ld (04726h),a		;466c   ; la orden de la primera pieza de la cara
	exx			;466f   ; el pelo o el gorro
	ld hl,04726h		;4670   ; la orden de la primera pieza de la cara
	call 0c806h		;4673   ; da al VDP la orden de 15 bytes de HL
	exx			;4676
	inc de			;4677
	ld bc,00608h		;4678
	ld l,030h		;467b
	call donde_esta_la_pieza		;467d   ; de la pieza a su columna y su linea en la lamina
	ld (04737h),a		;4680   ; su linea
	call por_16		;4683
	add a,030h		;4686
	ld (04735h),a		;4688   ; las piezas de los ojos
	exx			;468b
	ld hl,04735h		;468c   ; la segunda pieza
	call 0c806h		;468f   ; da al VDP la orden de 15 bytes de HL
	exx			;4692
	inc de			;4693
	ld bc,00904h		;4694
	ld l,048h		;4697
	call donde_esta_la_pieza		;4699   ; de la pieza a su columna y su linea en la lamina
	ld (04746h),a		;469c   ; su linea
	call por_16		;469f   ; la nariz
	ld (04744h),a		;46a2   ; la tercera
	exx			;46a5
	ld hl,04744h		;46a6   ; la tercera
	call 0c806h		;46a9   ; da al VDP la orden de 15 bytes de HL
	exx			;46ac
	inc de			;46ad
	ld bc,0060ah		;46ae
	ld l,050h		;46b1
	call donde_esta_la_pieza		;46b3   ; de la pieza a su columna y su linea en la lamina
	ld (04755h),a		;46b6   ; su linea
	call por_24		;46b9
	ld (04753h),a		;46bc   ; la cuarta
	exx			;46bf   ; la boca y la barba
	ld hl,04753h		;46c0   ; la cuarta
	call 0c806h		;46c3   ; da al VDP la orden de 15 bytes de HL
	exx			;46c6
	ret			;46c7
donde_esta_la_pieza:		; De la pieza a su columna y su linea en la lamina
	ld a,(de)			;46c8
	cp b			;46c9   ; cabe en esta fila
	jr c,L_46DB		;46ca
	sub b			;46cc   ; una fila menos
	ld h,a			;46cd
	ld a,l			;46ce   ; y una fila mas abajo en la lamina
	add a,c			;46cf
	ld l,a			;46d0
	ld a,h			;46d1
	cp b			;46d2
	jr c,L_46DB		;46d3
	sub b			;46d5   ; otra vez, por si era la tercera fila
	ld h,a			;46d6
	ld a,l			;46d7
	add a,c			;46d8
	ld l,a			;46d9
	ld a,h			;46da
L_46DB:
	ld b,a			;46db
	ld a,l			;46dc
	ret			;46dd
por_24:
	ld a,b			;46de   ; por ocho
	add a,a			;46df
	add a,a			;46e0
	add a,a			;46e1
	ld c,a			;46e2
	add a,a			;46e3   ; y por tres
	add a,c			;46e4
	ret			;46e5
por_16:
	ld a,b			;46e6   ; por dos, cuatro veces
	add a,a			;46e7
	add a,a			;46e8
	add a,a			;46e9
	add a,a			;46ea
	ret			;46eb
cuatro_caras:		; Pinta en los marcos la cara B del que juega y la C. No la llama nadie
	ld b,a			;46ec
	ld c,000h		;46ed
	rlca			;46ef
	ld c,a			;46f0
	rlca			;46f1
	add a,c			;46f2
	add a,b			;46f3
	ld (04719h),a		;46f4   ; la columna de la cara
	xor a			;46f7
	ld (04717h),a		;46f8   ; la orden que cambia una cara
	ld (0471dh),a		;46fb   ; la mitad que toca
	ld hl,04717h		;46fe   ; la orden que cambia una cara
	call 0c806h		;4701   ; da al VDP la orden de 15 bytes de HL
	ld a,070h		;4704
	ld (04717h),a		;4706   ; la orden que cambia una cara
	ld a,038h		;4709
	ld (0471dh),a		;470b   ; la mitad que toca
	ld hl,04717h		;470e   ; la orden que cambia una cara
	call 0c806h		;4711   ; da al VDP la orden de 15 bytes de HL
	jp 0c85ah		;4714   ; pasa el dibujo que hay preparado a la ventana grande

; ----------------------------------------------------------------------
; DATOS la_orden_que_cambia_una_cara: La orden que cambia una cara
;   0x4717..0x4719  (2 bytes)
DATA_la_orden_que_cambia_una_cara:
	defb 000h,000h	; 4717

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_cara: La columna de la cara
;   0x4719..0x471d  (4 bytes)
DATA_la_columna_de_la_cara:
	defb 000h,001h,090h,000h	; 4719

; ----------------------------------------------------------------------
; DATOS la_mitad_que_toca: La mitad que toca
;   0x471d..0x4726  (9 bytes)
DATA_la_mitad_que_toca:
	defb 000h,002h,070h,000h,038h,000h,000h,000h,0d0h	; 471d  ..p.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_la_primera_pieza_de: La orden de la primera pieza de la
;   cara
;   0x4726..0x4728  (2 bytes)
DATA_la_orden_de_la_primera_pieza_de:
	defb 000h,000h	; 4726

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x4728..0x4735  (13 bytes)
DATA_su_linea:
	defb 000h,002h,054h,000h,020h,000h,018h,000h,016h,000h,000h,000h,0d0h	; 4728  ..T. ........

; ----------------------------------------------------------------------
; DATOS la_segunda_pieza: La segunda pieza
;   0x4735..0x4737  (2 bytes)
DATA_la_segunda_pieza:
	defb 000h,000h	; 4735

; ----------------------------------------------------------------------
; DATOS su_linea_4737: Su linea
;   0x4737..0x4744  (13 bytes)
DATA_su_linea_4737:
	defb 000h,002h,058h,000h,02ch,000h,010h,000h,006h,000h,000h,000h,0d0h	; 4737  ..X.,........

; ----------------------------------------------------------------------
; DATOS la_tercera: La tercera
;   0x4744..0x4746  (2 bytes)
DATA_la_tercera:
	defb 000h,000h	; 4744

; ----------------------------------------------------------------------
; DATOS su_linea_4746: Su linea
;   0x4746..0x4753  (13 bytes)
DATA_su_linea_4746:
	defb 000h,002h,058h,000h,032h,000h,010h,000h,004h,000h,000h,000h,098h	; 4746  ..X.2........

; ----------------------------------------------------------------------
; DATOS la_cuarta: La cuarta
;   0x4753..0x4755  (2 bytes)
DATA_la_cuarta:
	defb 000h,000h	; 4753

; ----------------------------------------------------------------------
; DATOS su_linea_4755: Su linea
;   0x4755..0x4762  (13 bytes)
DATA_su_linea_4755:
	defb 000h,002h,054h,000h,036h,000h,018h,000h,00ah,000h,000h,000h,0d0h	; 4755  ..T.6........

; ======================================================================
; CODIGO 0x4762..0x47c3  (97 bytes)
; ======================================================================


pon_el_dia:
	ld hl,(0d106h)		;4762   ; que dia es
	ld de,0b008h		;4765
	jp pon_cuatro_cifras		;4768
numero_corto:		; L, en letras, en 47C3
	ld h,000h		;476b
numero:		; HL en cinco letras, sin ceros delante
	ld bc,047c7h		;476d   ; la ultima cifra
	exx			;4770
	ld b,005h		;4771
L_4773:
	exx			;4773
	ld de,0000ah		;4774
	call 0c845h		;4777   ; HL entre DE: cociente en HL, resto en DE
	ld a,e			;477a   ; la cifra
	add a,030h		;477b
	ld (bc),a			;477d
	dec bc			;477e
	exx			;477f
	djnz L_4773		;4780
	exx			;4782
	ld hl,047c3h		;4783   ; las cinco cifras
	ld bc,00400h		;4786
L_4789:
	ld a,(hl)			;4789   ; los ceros de delante
	cp 030h		;478a
	ret nz			;478c
	ld (hl),020h		;478d   ; en blanco
	inc hl			;478f
	djnz L_4789		;4790
	ret			;4792
pon_cuatro_cifras:
	call numero_y_sigue		;4793
	ld hl,047c4h		;4796   ; las cuatro ultimas cifras
	jp 0c854h		;4799   ; escribe el texto de HL en la columna E y la linea D
pon_tres_cifras:
	ld h,000h		;479c
	call numero_y_sigue		;479e
	ld hl,047c5h		;47a1   ; las tres ultimas cifras
	jp 0c854h		;47a4   ; escribe el texto de HL en la columna E y la linea D
pon_dos_cifras:
	ld h,000h		;47a7
	call numero_y_sigue		;47a9
	ld hl,047c6h		;47ac   ; las dos ultimas cifras
	jp 0c854h		;47af   ; escribe el texto de HL en la columna E y la linea D
pon_una_cifra:
	ld h,000h		;47b2
	call numero_y_sigue		;47b4
	ld hl,047c7h		;47b7   ; la ultima cifra
	jp 0c854h		;47ba   ; escribe el texto de HL en la columna E y la linea D
numero_y_sigue:
	push de			;47bd
	call numero		;47be   ; HL en cinco letras, sin ceros delante
	pop de			;47c1
	ret			;47c2

; ----------------------------------------------------------------------
; DATOS las_cinco_cifras: Las cinco cifras
;   0x47c3..0x47c4  (1 bytes)
DATA_las_cinco_cifras:
	defb 000h	; 47c3

; ----------------------------------------------------------------------
; DATOS las_cuatro_ultimas_cifras: Las cuatro ultimas cifras
;   0x47c4..0x47c5  (1 bytes)
DATA_las_cuatro_ultimas_cifras:
	defb 000h	; 47c4

; ----------------------------------------------------------------------
; DATOS las_tres_ultimas_cifras: Las tres ultimas cifras
;   0x47c5..0x47c6  (1 bytes)
DATA_las_tres_ultimas_cifras:
	defb 000h	; 47c5

; ----------------------------------------------------------------------
; DATOS las_dos_ultimas_cifras: Las dos ultimas cifras
;   0x47c6..0x47c7  (1 bytes)
DATA_las_dos_ultimas_cifras:
	defb 000h	; 47c6

; ----------------------------------------------------------------------
; DATOS la_ultima_cifra: La ultima cifra
;   0x47c7..0x47c9  (2 bytes)
DATA_la_ultima_cifra:
	defb 000h,0ffh	; 47c7

; ======================================================================
; CODIGO 0x47c9..0x48d5  (268 bytes)
; ======================================================================


pinta_su_ficha:		; Copia la ficha de HL en D0C0 y pinta el lado izquierdo
	ld de,0d0c0h		;47c9   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;47cc
	ldir		;47cf   ; la columna de cada cosa del marco
	ld a,008h		;47d1
	ld (048e8h),a		;47d3   ; la columna de la cara
	ld (048f7h),a		;47d6   ; su columna
	add a,020h		;47d9
	ld (04906h),a		;47db   ; su columna
	ld bc,(0d0c1h)		;47de   ; que heroe es
	xor a			;47e2
	call pinta_la_cara		;47e3
	ld a,(0d0c1h)		;47e6   ; que heroe es
	call pinta_su_nombre		;47e9
	ld b,0c0h		;47ec
	ld a,(0d0e2h)		;47ee   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 2,a		;47f1   ; bit 2: solo la primera historia lo usa
	jr z,L_47F7		;47f3
	ld b,0d0h		;47f5
L_47F7:
	ld a,b			;47f7
	ld (0491fh),a		;47f8   ; si se pinta o se borra
	ld hl,04911h		;47fb   ; la orden que pinta lo que lleva
	call 0c806h		;47fe   ; da al VDP la orden de 15 bytes de HL
pinta_los_numeros:
	call pon_los_hombres_abajo		;4801
	call pon_los_hombres		;4804
	call pon_los_mp		;4807
	call pon_el_dinero		;480a
	call pon_el_ataque		;480d
	jp pinta_los_objetos		;4810   ; los ocho huecos, en dos filas de cuatro
pinta_su_nombre:
	ld l,038h		;4813
	call 0c84bh		;4815   ; A por L, en DE
	ld a,e			;4818
	add a,010h		;4819
	ld (048f5h),a		;481b   ; su linea
	add a,010h		;481e
	ld (04904h),a		;4820   ; su linea
	ld hl,048f3h		;4823   ; la orden de medio nombre
	call 0c806h		;4826   ; da al VDP la orden de 15 bytes de HL
	ld hl,04902h		;4829   ; la orden del otro medio nombre
	jp 0c806h		;482c   ; da al VDP la orden de 15 bytes de HL
pon_los_hombres_abajo:
	ld l,030h		;482f
	ld a,(0d0f1h)		;4831   ; a quien le toca, de 1 a 4
	dec a			;4834
	call 0c84bh		;4835   ; A por L, en DE
	ld a,e			;4838
	add a,050h		;4839
	ld e,a			;483b
	ld d,0b0h		;483c
	ld hl,(0d0dch)		;483e   ; los hombres que puede llevar
	jp pon_tres_cifras		;4841
pon_los_hombres:
	ld hl,(0d0c2h)		;4844   ; sus hombres
	ld de,05828h		;4847
	jp pon_tres_cifras		;484a
pon_los_mp:
	ld hl,(0d0c3h)		;484d   ; sus MP
	ld de,06028h		;4850
	jp pon_tres_cifras		;4853
pon_el_dinero:
	ld hl,(0d0cah)		;4856   ; su dinero
	ld de,06820h		;4859
	jp pon_cuatro_cifras		;485c
pon_el_ataque:
	ld hl,(0d0deh)		;485f   ; los dados de su ataque
	ld de,07020h		;4862
	call pon_una_cifra		;4865
	ld hl,(0d0dfh)		;4868   ; los puntos fijos de su ataque
	ld de,07038h		;486b
	call pon_una_cifra		;486e
pon_la_df:
	ld hl,(0d0c5h)		;4871   ; su DF
	ld de,07820h		;4874
	jp pon_dos_cifras		;4877
pinta_la_cara:		; C = el heroe; A = que gesto: 0 serio, 1 y 2 en combate, 3 vencido
	ld l,038h		;487a
	call 0c84bh		;487c   ; A por L, en DE
	ld a,e			;487f
	ld (048e4h),a		;4880   ; la orden que pinta la cara
	ld a,c			;4883
	ld l,038h		;4884
	call 0c84bh		;4886   ; A por L, en DE
	ld a,e			;4889
	ld (048e6h),a		;488a   ; el gesto de la cara
	ld hl,048e4h		;488d   ; la orden que pinta la cara
	jp 0c806h		;4890   ; da al VDP la orden de 15 bytes de HL
pinta_los_objetos:		; Los ocho huecos, en dos filas de cuatro
	ld a,008h		;4893
	ld (048d9h),a		;4895   ; la columna del objeto
	ld a,088h		;4898
	ld (048dbh),a		;489a   ; la linea del objeto
	ld iy,0d0d1h		;489d   ; del primero, el arma
	ld b,008h		;48a1
	ld c,004h		;48a3
L_48A5:
	push bc			;48a5
	ld a,(iy+000h)		;48a6
	rlca			;48a9   ; por ocho: su columna en la lamina
	rlca			;48aa
	rlca			;48ab   ; el dibujo mide 8 puntos
	ld (048d5h),a		;48ac   ; la orden que pinta un objeto
	ld hl,048d5h		;48af   ; la orden que pinta un objeto
	call 0c806h		;48b2   ; da al VDP la orden de 15 bytes de HL
	inc iy		;48b5
	pop bc			;48b7
	dec c			;48b8
	jr z,segunda_fila		;48b9
	ld a,(048d9h)		;48bb   ; 16 puntos a la derecha
	add a,010h		;48be
	ld (048d9h),a		;48c0   ; la columna del objeto
	djnz L_48A5		;48c3
	ret			;48c5
segunda_fila:
	ld c,004h		;48c6
	ld a,008h		;48c8
	ld (048d9h),a		;48ca   ; la columna del objeto
	ld a,098h		;48cd
	ld (048dbh),a		;48cf   ; la linea del objeto
	djnz L_48A5		;48d2
	ret			;48d4

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_objeto: La orden que pinta un objeto
;   0x48d5..0x48d9  (4 bytes)
DATA_la_orden_que_pinta_un_objeto:
	defb 000h,000h,0f0h,000h	; 48d5

; ----------------------------------------------------------------------
; DATOS la_columna_del_objeto: La columna del objeto
;   0x48d9..0x48db  (2 bytes)
DATA_la_columna_del_objeto:
	defb 000h,000h	; 48d9

; ----------------------------------------------------------------------
; DATOS la_linea_del_objeto: La linea del objeto
;   0x48db..0x48e4  (9 bytes)
DATA_la_linea_del_objeto:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 48db  .........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_cara: La orden que pinta la cara
;   0x48e4..0x48e6  (2 bytes)
DATA_la_orden_que_pinta_la_cara:
	defb 000h,000h	; 48e4

; ----------------------------------------------------------------------
; DATOS el_gesto_de_la_cara: El gesto de la cara
;   0x48e6..0x48e8  (2 bytes)
DATA_el_gesto_de_la_cara:
	defb 000h,003h	; 48e6

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_cara_48E8: La columna de la cara
;   0x48e8..0x48f3  (11 bytes)
DATA_la_columna_de_la_cara_48E8:
	defb 008h,000h,008h,000h,038h,000h,038h,000h,000h,000h,0d0h	; 48e8  ....8.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_medio_nombre: La orden de medio nombre
;   0x48f3..0x48f5  (2 bytes)
DATA_la_orden_de_medio_nombre:
	defb 0e0h,000h	; 48f3

; ----------------------------------------------------------------------
; DATOS su_linea_48F5: Su linea
;   0x48f5..0x48f7  (2 bytes)
DATA_su_linea_48F5:
	defb 000h,003h	; 48f5

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x48f7..0x4902  (11 bytes)
DATA_su_columna:
	defb 008h,000h,040h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 48f7  ..@. ......

; ----------------------------------------------------------------------
; DATOS la_orden_del_otro_medio_nombre: La orden del otro medio nombre
;   0x4902..0x4904  (2 bytes)
DATA_la_orden_del_otro_medio_nombre:
	defb 0e0h,000h	; 4902

; ----------------------------------------------------------------------
; DATOS su_linea_4904: Su linea
;   0x4904..0x4906  (2 bytes)
DATA_su_linea_4904:
	defb 000h,003h	; 4904

; ----------------------------------------------------------------------
; DATOS su_columna_4906: Su columna
;   0x4906..0x4911  (11 bytes)
DATA_su_columna_4906:
	defb 028h,000h,040h,000h,018h,000h,010h,000h,000h,000h,0d0h	; 4906  (.@........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_lo_que_lleva: La orden que pinta lo que lleva
;   0x4911..0x491f  (14 bytes)
DATA_la_orden_que_pinta_lo_que_lleva:
	defb 070h,000h,0f0h,000h,008h,000h,050h,000h,008h,000h,008h,000h,000h,000h	; 4911  p.....P.......

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra: Si se pinta o se borra
;   0x491f..0x4920  (1 bytes)
DATA_si_se_pinta_o_se_borra:
	defb 0d0h	; 491f

; ======================================================================
; CODIGO 0x4920..0x4b69  (585 bytes)
; ======================================================================


anda:		; Casilla a casilla, mientras queden pasos
	call que_salidas_hay		;4920   ; cuantas salidas tiene la casilla
	ld a,002h		;4923
	cp e			;4925
	jp c,en_un_cruce		;4926   ; mas de dos: es un cruce
L_4929:
	ld bc,(04b69h)		;4929   ; de donde venia
	ld a,(0d0dbh)		;492d   ; hacia donde va
	bit 0,a		;4930
	jr nz,sigue_hacia_arriba		;4932
	bit 1,a		;4934
	jr nz,sigue_hacia_abajo		;4936
	bit 2,a		;4938
	jr nz,sigue_hacia_la_izquierda		;493a
	bit 3,a		;493c
	jr nz,sigue_hacia_la_derecha		;493e
siguiente_paso:
	ld hl,(0cf5dh)		;4940   ; el centro de la ventana
	ld (0d0d9h),hl		;4943   ; en que casilla esta
	ld hl,04630h		;4946   ; un paso menos
	dec (hl)			;4949
	ld l,(hl)			;494a
	ld de,08048h		;494b
	call pon_dos_cifras		;494e
	call pierde_por_enfermo		;4951   ; si esta enfermo, pierde un hombre
	call mira_quien_hay		;4954   ; si hay un jefe o alguien parado, se queda
L_4957:
	ld a,(04630h)		;4957   ; lo que ha salido, o los pasos que quedan
	or a			;495a
	ret z			;495b
	jp anda		;495c   ; casilla a casilla, mientras queden pasos
sigue_hacia_arriba:		; Si se puede; si no, gira
	bit 0,b		;495f
	jr z,gira_desde_arriba		;4961
	ld de,0ffe0h		;4963   ; una fila mas arriba
	ld a,011h		;4966
	jp da_un_paso		;4968
gira_desde_arriba:
	bit 3,b		;496b
	jr nz,sigue_hacia_la_derecha		;496d
	jr sigue_hacia_la_izquierda		;496f
sigue_hacia_abajo:
	bit 1,b		;4971
	jp z,gira_desde_arriba		;4973
	ld de,00020h		;4976
	ld a,022h		;4979
	jp da_un_paso		;497b
sigue_hacia_la_izquierda:
	bit 2,b		;497e
	jp z,gira_desde_la_izquierda		;4980
	ld de,0ffffh		;4983   ; las subranuras
	ld a,044h		;4986
	jp da_un_paso		;4988
gira_desde_la_izquierda:
	bit 0,b		;498b
	jr nz,sigue_hacia_arriba		;498d
	jr sigue_hacia_abajo		;498f
sigue_hacia_la_derecha:
	bit 3,b		;4991
	jp z,gira_desde_la_izquierda		;4993
	ld de,00001h		;4996
	ld a,088h		;4999
	jp da_un_paso		;499b
da_un_paso:
	ld (0d0dbh),a		;499e   ; hacia donde va
	ld hl,(0d0d9h)		;49a1   ; en que casilla esta
	add hl,de			;49a4
	call 0c83fh		;49a5   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;49a8   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;49ab   ; la ficha del que juega: su turno, de 1 a 4
	ld (04cd1h),a		;49ae   ; a quien no hay que pintar
	call pinta_a_los_demas		;49b1   ; A cada uno, si cae dentro de la ventana
	ld hl,06acbh		;49b4   ; los dos dibujos del muneco se turnan
	ld a,(hl)			;49b7
	xor 010h		;49b8
	ld (hl),a			;49ba
	ld bc,(0d0c0h)		;49bb   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;49bf
	ld a,(0cf55h)		;49c2   ; 1: sin animaciones (F2)
	or a			;49c5
	jr nz,L_49CD		;49c6
	ld a,0feh		;49c8   ; a menos que haya prisa
	call 0c839h		;49ca   ; espera: A vale 256 menos los cuadros
L_49CD:
	ld hl,06adah		;49cd   ; la orden que ensena la ventana
	call 0c806h		;49d0   ; da al VDP la orden de 15 bytes de HL
	ld a,012h		;49d3   ; ruido del paso
	call 0c872h		;49d5   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d6c8h)		;49d8   ; la casilla en la que esta: el centro de la ventana
	cp 002h		;49db   ; 02: una ciudad
	jp nz,siguiente_paso		;49dd
	ld b,001h		;49e0   ; el ordenador entra
	ld hl,(0d0d9h)		;49e2   ; en que casilla esta
	ld de,(0d0e8h)		;49e5   ; la ultima ciudad en la que ha estado
	xor a			;49e9   ; pero no en la que acaba de estar
	sbc hl,de		;49ea
	jr nz,L_49FD		;49ec
	ld b,002h		;49ee
	ld hl,(0d0cah)		;49f0   ; su dinero
	ld de,000c8h		;49f3   ; ni con menos de 200 monedas
	xor a			;49f6
	sbc hl,de		;49f7
	jr c,L_49FD		;49f9
	ld b,001h		;49fb
L_49FD:
	ld a,b			;49fd
	ld (053bdh),a		;49fe   ; lo que contestara el ordenador
	ld a,022h		;4a01   ; texto 22: ¿Entras en la aldea?
	call dice		;4a03   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4a06   ; dijo que no
	or a			;4a09
	jp nz,siguiente_paso		;4a0a
	ld hl,0d0e2h		;4a0d   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4a10   ; aviso 5: suceso ya visto
	ld hl,04630h		;4a12   ; se le acaba el turno
	ld (hl),000h		;4a15
	call 00f87h		;4a17   ; calla
	ld a,(053aah)		;4a1a   ; si no hay dibujos encima, ya esta en la memoria
	cp 0ffh		;4a1d
	jr nz,carga_la_ciudad		;4a1f
	ld a,(053adh)		;4a21   ; los generales se cargan donde la ciudad
	cp 001h		;4a24
	jr nz,entra_en_la_ciudad		;4a26
carga_la_ciudad:
	ld hl,00140h		;4a28   ; los cuatro que atienden y los monos
	ld b,016h		;4a2b   ; 22 sectores
	call 0c80ch		;4a2d   ; B sectores desde el HL, a 8000
	ld hl,08000h		;4a30   ; la lista de los nombres de los generales
	ld de,08000h		;4a33
	call 0c821h		;4a36   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,00156h		;4a39   ; los voluntarios y los tres arboles
	ld b,010h		;4a3c   ; 16 sectores
	call 0c80ch		;4a3e   ; B sectores desde el HL, a 8000
	ld hl,08000h		;4a41   ; la lista de los nombres de los generales
	ld de,0b800h		;4a44
	call 0c821h		;4a47   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,00166h		;4a4a   ; el programa
	ld b,00dh		;4a4d   ; 13 sectores
	call 0c80ch		;4a4f   ; B sectores desde el HL, a 8000
	ld hl,0ffffh		;4a52   ; lo que habia en la ventana ya no vale
	ld (053aah),hl		;4a55   ; que lamina hay cargada
	ld (053abh),hl		;4a58   ; que dibujo de la lamina
entra_en_la_ciudad:
	call 08000h		;4a5b   ; la ciudad
	xor a			;4a5e   ; los textos comunes
	call pon_los_textos		;4a5f
	ld hl,04c96h		;4a62
	ld (0cfa9h),hl		;4a65   ; que hace el ordenador ante un si o no
	ld hl,(0cf5dh)		;4a68   ; el centro de la ventana
	ld (0d0d9h),hl		;4a6b   ; en que casilla esta
	jp L_4465		;4a6e
pinta_su_muneco:		; B = el heroe
	ld a,0c0h		;4a71
	ld (06acfh),a		;4a73   ; la columna donde va
	ld a,030h		;4a76
	ld (06ad1h),a		;4a78   ; la linea donde va
	ld a,b			;4a7b
	rlca			;4a7c
	rlca			;4a7d   ; por 56: es lo que mide cada heroe en la lamina
	rlca			;4a7e
	ld c,a			;4a7f
	rlca			;4a80
	ld b,a			;4a81
	rlca			;4a82
	add a,b			;4a83
	add a,c			;4a84
	ld (06acdh),a		;4a85   ; que heroe
	ld hl,06acbh		;4a88   ; la orden que pinta el muneco
	jp 0c806h		;4a8b   ; da al VDP la orden de 15 bytes de HL
pinta_a_los_demas:		; A cada uno, si cae dentro de la ventana
	ld iy,0d000h		;4a8e   ; las fichas de los cuatro
	xor a			;4a92
	ld (067dah),a		;4a93   ; cuantos lleva
L_4A96:
	ld a,(0450ch)		;4a96   ; 1: se esta mirando el mapa
	or a			;4a99
	jr nz,L_4AA4		;4a9a
	ld a,(04cd1h)		;4a9c   ; a quien no hay que pintar
	cp (iy+000h)		;4a9f   ; su turno
	jr z,L_4ADC		;4aa2
L_4AA4:
	ld e,(iy+019h)		;4aa4   ; en que casilla esta
	ld d,(iy+01ah)		;4aa7   ; su casilla, el byte alto
	ld hl,(0cf5dh)		;4aaa   ; la esquina de la ventana
	ld bc,0ff9dh		;4aad
	add hl,bc			;4ab0
	ld (0cf5bh),hl		;4ab1   ; la esquina de la ventana
	ld b,007h		;4ab4
L_4AB6:
	push bc			;4ab6
	ld hl,(0cf5bh)		;4ab7   ; la fila de arriba
	xor a			;4aba
	sbc hl,de		;4abb
	jr z,L_4AC1		;4abd
	jr nc,L_4ACF		;4abf
L_4AC1:
	ld bc,00007h		;4ac1   ; siete casillas a la derecha
	ld hl,(0cf5bh)		;4ac4   ; la esquina de la ventana
	add hl,bc			;4ac7
	xor a			;4ac8
	sbc hl,de		;4ac9
	jr z,L_4ACF		;4acb
	jr nc,pinta_al_otro		;4acd
L_4ACF:
	ld hl,(0cf5bh)		;4acf   ; una fila mas abajo
	ld bc,00020h		;4ad2
	add hl,bc			;4ad5
	ld (0cf5bh),hl		;4ad6   ; la esquina de la ventana
	pop bc			;4ad9
	djnz L_4AB6		;4ada
L_4ADC:
	ld de,00030h		;4adc
	add iy,de		;4adf
	ld hl,067dah		;4ae1   ; cuantos lleva
	ld a,(hl)			;4ae4
	cp 003h		;4ae5
	ret z			;4ae7
	inc (hl)			;4ae8
	jp L_4A96		;4ae9
pinta_al_otro:
	ex de,hl			;4aec
	ld de,(0cf5bh)		;4aed   ; la esquina de la ventana
	xor a			;4af1
	sbc hl,de		;4af2
	ld a,l			;4af4
	add a,a			;4af5   ; por 16: la columna en la pantalla
	add a,a			;4af6
	add a,a			;4af7
	add a,a			;4af8
	add a,090h		;4af9
	ld (06aedh),a		;4afb   ; la columna donde va
	pop bc			;4afe
	ld a,007h		;4aff
	sub b			;4b01
	add a,a			;4b02   ; por 16: la linea
	add a,a			;4b03
	add a,a			;4b04
	add a,a			;4b05
	ld (06aefh),a		;4b06   ; la linea donde va
	ld a,(iy+001h)		;4b09   ; que heroe es
	rlca			;4b0c
	rlca			;4b0d
	rlca			;4b0e   ; que heroe es
	ld c,a			;4b0f
	rlca			;4b10
	ld b,a			;4b11
	rlca			;4b12
	add a,b			;4b13
	add a,c			;4b14
	ld (06aebh),a		;4b15   ; que heroe
	ld hl,06ae9h		;4b18   ; la orden que pinta el muneco de otro
	call 0c806h		;4b1b   ; da al VDP la orden de 15 bytes de HL
	jr L_4ADC		;4b1e
que_salidas_hay:		; B: un bit por lado; E: cuantas. Se anda por las baldosas menores de 0A
	ld a,(0d6c8h)		;4b20   ; el centro
	cp 003h		;4b23   ; 03: la puerta de una muralla
	jr z,cruza_la_puerta		;4b25
	ld e,000h		;4b27
	ld b,000h		;4b29
	ld a,(0d6c1h)		;4b2b   ; la de arriba
	ld c,001h		;4b2e
	call mira_un_lado		;4b30
	ld a,(0d6cfh)		;4b33   ; la de abajo
	ld c,002h		;4b36
	call mira_un_lado		;4b38
	ld a,(0d6c7h)		;4b3b   ; la de la izquierda
	ld c,004h		;4b3e
	call mira_un_lado		;4b40
	ld a,(0d6c9h)		;4b43   ; la de la derecha
	ld c,008h		;4b46
	call mira_un_lado		;4b48
	ld c,e			;4b4b
	ld (04b69h),bc		;4b4c   ; los lados que tiene abiertos la casilla
	ld a,b			;4b50
	ret			;4b51
mira_un_lado:
	cp 00ah		;4b52   ; 0A o mas no se pisa
	ret nc			;4b54
	ld a,b			;4b55   ; su bit
	or c			;4b56
	ld b,a			;4b57
	inc e			;4b58   ; y una salida mas
	ret			;4b59
cruza_la_puerta:		; La puerta de una muralla: aparece al otro lado
	ld hl,0011ah		;4b5a   ; columna 26, fila 8
	ld (0d0d9h),hl		;4b5d   ; en que casilla esta
	ld hl,00302h		;4b60
	ld (04b69h),hl		;4b63   ; los lados que tiene abiertos la casilla
	ld e,l			;4b66
	ld a,h			;4b67
	ret			;4b68

; ----------------------------------------------------------------------
; DATOS los_lados_que_tiene_abiertos_la_casill: Los lados que tiene abiertos
;   la casilla
;   0x4b69..0x4b6b  (2 bytes)
DATA_los_lados_que_tiene_abiertos_la_casill:
	defb 000h,000h	; 4b69

; ======================================================================
; CODIGO 0x4b6b..0x4cd1  (358 bytes)
; ======================================================================


en_un_cruce:
	call cruce_obligado		;4b6b   ; hay cruces en los que no se elige
	ld a,021h		;4b6e   ; texto 21: El camino se bifurca. Tira el dado.
	call dice		;4b70   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86ch		;4b73   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_4B7D		;4b76
	call 0c86fh		;4b78   ; los 30 cuadros que el ordenador espera antes de contestar
	jr L_4B87		;4b7b
L_4B7D:
	call espera_un_cuadro		;4b7d
	ld a,(0cf49h)		;4b80   ; lo que se acaba de apretar
	bit 4,a		;4b83   ; la barra
	jr z,L_4B7D		;4b85
L_4B87:
	ld hl,0cf94h		;4b87   ; la orden que borra el cuadro de texto
	call 0c806h		;4b8a   ; da al VDP la orden de 15 bytes de HL
	ld a,(04630h)		;4b8d   ; lo que ha salido, o los pasos que quedan
	ld (04631h),a		;4b90   ; los pasos que quedaban
	ld a,001h		;4b93   ; 1 dado
	call echa_los_dados		;4b95
	call espera_los_dados		;4b98   ; hasta que se paren todos
	ld hl,04ce9h		;4b9b   ; y otros que piden sacar un numero
	ld b,006h		;4b9e
	call busca_la_casilla		;4ba0   ; en una lista de tres bytes
	push af			;4ba3
	call suma_los_dados		;4ba4
	pop bc			;4ba7
	cp b			;4ba8   ; no ha llegado
	jr c,L_4BCA		;4ba9
	ld a,(0d0dbh)		;4bab   ; hacia donde va
	and 00fh		;4bae
	srl a		;4bb0
	ld e,a			;4bb2
	ld d,000h		;4bb3
	ld hl,04cd2h		;4bb5   ; por donde se sigue si se ha sacado
	add hl,de			;4bb8
	ld a,(hl)			;4bb9
	ld bc,(04b69h)		;4bba   ; los lados que tiene abiertos la casilla
	and b			;4bbe
	ld b,a			;4bbf
	ld a,(0d0dbh)		;4bc0   ; hacia donde va
	and 00fh		;4bc3
	cpl			;4bc5   ; si no, se quita ese lado
	and b			;4bc6
	ld (0d0dbh),a		;4bc7   ; hacia donde va
L_4BCA:
	call espera_un_poco		;4bca
	call borra_los_dados		;4bcd   ; las seis fichas de los dados, a cero
	ld a,(04631h)		;4bd0   ; los pasos que quedaban
	ld (04630h),a		;4bd3   ; lo que ha salido, o los pasos que quedan
	ld bc,(04b69h)		;4bd6   ; los lados que tiene abiertos la casilla
	jp L_4929		;4bda
cruce_obligado:
	ld hl,04cd7h		;4bdd   ; los cruces en los que no se elige
	ld b,006h		;4be0
	call busca_la_casilla		;4be2   ; en una lista de tres bytes
	ret c			;4be5
	ld (0d0dbh),a		;4be6   ; hacia donde va
	pop hl			;4be9
	jp L_4929		;4bea
busca_la_casilla:		; En una lista de tres bytes: casilla y numero
	ld de,(0d0d9h)		;4bed   ; en que casilla esta
mira_una_casilla:
	ld a,e			;4bf1   ; la columna y la fila bajas
	cp (hl)			;4bf2
	jr nz,la_siguiente_casilla		;4bf3
	inc hl			;4bf5
	ld a,d			;4bf6   ; y el byte alto
	cp (hl)			;4bf7
	jr z,es_esa_casilla		;4bf8
L_4BFA:
	inc hl			;4bfa
	inc hl			;4bfb
	djnz mira_una_casilla		;4bfc
	scf			;4bfe   ; no esta: con acarreo
	ret			;4bff
la_siguiente_casilla:
	inc hl			;4c00
	jr L_4BFA		;4c01
es_esa_casilla:
	inc hl			;4c03
	xor a			;4c04
	ld a,(hl)			;4c05   ; su numero
	ret			;4c06
mira_quien_hay:		; Un jefe, o un jugador retenido
	ld a,(0d6c8h)		;4c07   ; la casilla en la que esta
	cp 007h		;4c0a   ; 07 a 09: puertas y pasos
	jr c,L_4C12		;4c0c
	cp 00ah		;4c0e
	jr c,hay_un_jefe		;4c10
L_4C12:
	ld iy,0d000h		;4c12   ; las fichas de los cuatro
	ld b,004h		;4c16
L_4C18:
	ld a,(0d0c0h)		;4c18   ; la ficha del que juega: su turno, de 1 a 4
	cp (iy+000h)		;4c1b   ; su turno
	jr z,L_4C4B		;4c1e
	bit 0,(iy+022h)		;4c20   ; si ese esta retenido
	jr z,L_4C4B		;4c24
	ld hl,(0d0d9h)		;4c26   ; en que casilla esta
	ld e,(iy+019h)		;4c29   ; en que casilla esta
	ld d,(iy+01ah)		;4c2c   ; su casilla, el byte alto
	xor a			;4c2f
	sbc hl,de		;4c30
	jr nz,L_4C4B		;4c32
	pop hl			;4c34   ; no se sigue andando
	pop hl			;4c35
	xor a			;4c36
	ld (04630h),a		;4c37   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4c3a   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4c3d   ; aviso 5: suceso ya visto
	ld l,(iy+023h)		;4c3f   ; lo mismo que le pasa a el
	ld h,(iy+024h)		;4c42   ; la rutina, el byte alto
	call 0c869h		;4c45   ; para llamar a la rutina que diga HL
	jp L_4120		;4c48
L_4C4B:
	ld de,00030h		;4c4b
	add iy,de		;4c4e
	djnz L_4C18		;4c50
	ret			;4c52
hay_un_jefe:
	ld hl,05465h		;4c53   ; las casillas de los jefes
	call busca_el_suceso		;4c56   ; en la lista
	ret c			;4c59
	ld hl,0d0e2h		;4c5a   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4c5d   ; aviso 5: suceso ya visto
	ex de,hl			;4c5f
	xor a			;4c60
	ld (0656bh),a		;4c61   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call 0c869h		;4c64   ; para llamar a la rutina que diga HL
	call 0c80fh		;4c67   ; limpia el cuadro de texto
	xor a			;4c6a
	ld (04630h),a		;4c6b   ; lo que ha salido, o los pasos que quedan
	ret			;4c6e
pierde_por_enfermo:
	ld a,(0d0e2h)		;4c6f   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,a		;4c72   ; bit 1: enfermo
	ret z			;4c74
	ld hl,0d0c2h		;4c75   ; sus hombres
	dec (hl)			;4c78
	call pon_los_hombres		;4c79
	ld a,(0d0c2h)		;4c7c   ; sus hombres
	or a			;4c7f
	ret nz			;4c80
	xor a			;4c81   ; sin hombres se acaba
	ld (04630h),a		;4c82   ; lo que ha salido, o los pasos que quedan
	ld a,008h		;4c85   ; musica de un golpe malo
	call 0c872h		;4c87   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;4c8a   ; vuelve a la ultima ciudad con todos los hombres y MP, y sigue
	ld hl,0d0e2h		;4c8d   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4c90   ; aviso 5: suceso ya visto
	pop hl			;4c92
	jp L_4957		;4c93
contesta_el_ordenador:		; Lo que hace ante un si o no
	call 0c86fh		;4c96   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(053bdh)		;4c99   ; bit 0: que diga que si
	bit 0,a		;4c9c
	jr nz,dice_que_si		;4c9e
	bit 1,a		;4ca0   ; bit 1: que diga que no
	jr nz,dice_que_no		;4ca2
	call 0c84eh		;4ca4   ; un numero al azar de 0 a 255, en A
	and 07fh		;4ca7   ; si no hay orden, a cara o cruz
	cp 03fh		;4ca9
	jr c,dice_que_no		;4cab
dice_que_si:
	jp 0c863h		;4cad   ; da por contestado el si o no
dice_que_no:
	ld hl,0cfb1h		;4cb0   ; la respuesta: 0 si, 1 no
	ld (hl),001h		;4cb3
	ld a,013h		;4cb5   ; ruido de mover la flecha
	call 0c872h		;4cb7   ; toca lo que diga A y, si es musica, la apunta
	ld bc,02024h		;4cba
	ld hl,0cfb2h		;4cbd   ; la flecha del SI
	ld (hl),b			;4cc0
	ld a,c			;4cc1
	ld (0cfb5h),a		;4cc2   ; la flecha del NO
	ld de,09848h		;4cc5
	call 0c854h		;4cc8   ; escribe el texto de HL en la columna E y la linea D
	call 0c86fh		;4ccb   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c863h		;4cce   ; da por contestado el si o no

; ----------------------------------------------------------------------
; DATOS a_quien_no_hay_que_pintar: A quien no hay que pintar
;   0x4cd1..0x4cd2  (1 bytes)
DATA_a_quien_no_hay_que_pintar:
	defb 000h	; 4cd1

; ----------------------------------------------------------------------
; DATOS de_los_bits_de_la_direccion_al: De los bits de la direccion al otro
;   lado del cruce
;   0x4cd2..0x4cd7  (5 bytes)
DATA_de_los_bits_de_la_direccion_al:
	defb 00dh,00eh,007h,000h,00bh	; 4cd2

; ----------------------------------------------------------------------
; DATOS los_cruces_en_los_que_no_se: Los cruces en los que no se elige
;   0x4cd7..0x4ce9  (18 bytes)
DATA_los_cruces_en_los_que_no_se:
	defb 0adh,001h,001h,031h,003h,001h,038h,003h,004h,0d3h,005h,004h,0d4h,006h,008h,003h	; 4cd7  ...1..8.........
	defb 007h,001h	; 4ce7

; ----------------------------------------------------------------------
; DATOS los_cruces_que_piden_un_numero: Los cruces que piden un numero
;   0x4ce9..0x4cfb  (18 bytes)
DATA_los_cruces_que_piden_un_numero:
	defb 04fh,007h,004h,0aeh,006h,006h,03ch,006h,003h,0c5h,003h,005h,0d0h,003h,004h,00dh	; 4ce9  O.....<.........
	defb 002h,004h	; 4cf9

; ======================================================================
; CODIGO 0x4cfb..0x53aa  (1711 bytes)
; ======================================================================


mira_la_casilla:		; Al pararse
	xor a			;4cfb
	ld (053bdh),a		;4cfc   ; lo que contestara el ordenador
	ld hl,053edh		;4cff   ; que pasa en cada casilla
	call busca_el_suceso		;4d02   ; en la lista
	ret c			;4d05
	ld hl,0d0e2h		;4d06   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4d09   ; aviso 5: suceso ya visto
	ex de,hl			;4d0b
	jp (hl)			;4d0c   ; salta ahi
busca_el_suceso:		; En la lista: cuantas casillas, la rutina y las casillas
	ld de,(0d0d9h)		;4d0d   ; en que casilla esta
mira_una_rutina:
	ld a,(hl)			;4d11   ; 0: no hay mas
	or a			;4d12
	jr z,no_hay_suceso		;4d13
	inc hl			;4d15
	ld c,(hl)			;4d16   ; la rutina
	inc hl			;4d17
	ld b,(hl)			;4d18
	inc hl			;4d19
	push bc			;4d1a   ; cuantas casillas lleva
	ld b,a			;4d1b
compara_la_casilla:
	ld a,e			;4d1c
	cp (hl)			;4d1d   ; el byte bajo
	jr nz,otra_casilla		;4d1e
	inc hl			;4d20
	ld a,d			;4d21   ; y el alto
	cp (hl)			;4d22
	jr z,es_esta		;4d23
	inc hl			;4d25
	inc c			;4d26
	djnz compara_la_casilla		;4d27
	pop bc			;4d29
	jr mira_una_rutina		;4d2a
otra_casilla:
	inc hl			;4d2c
	inc hl			;4d2d
	inc c			;4d2e
	djnz compara_la_casilla		;4d2f   ; cuantas quedan
	pop bc			;4d31
	jr mira_una_rutina		;4d32
no_hay_suceso:
	ld a,(0d0e2h)		;4d34   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 5,a		;4d37   ; aviso 5: suceso ya visto
	jr nz,L_4D3F		;4d39
	bit 3,a		;4d3b   ; bit 3: alguien le ha preparado una emboscada
	jr nz,L_4D41		;4d3d
L_4D3F:
	scf			;4d3f
	ret			;4d40
L_4D41:
	ld a,(04630h)		;4d41   ; lo que ha salido, o los pasos que quedan
	or a			;4d44
	jr nz,L_4D3F		;4d45
	ld de,suceso_emboscada		;4d47
	xor a			;4d4a
	ret			;4d4b
es_esta:
	dec hl			;4d4c
	ld (053beh),hl		;4d4d   ; para poder borrarla despues
	pop de			;4d50
	xor a			;4d51
	ret			;4d52
suceso_ciruelas:		; Un bosque de ciruelos: verdes, les dan dolor de barriga y se pierde un turno; maduras, curan a todos; o no pasa nada
	ld a,003h		;4d53   ; el dibujo: escena 3, el tercero
	ld bc,00002h		;4d55   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4d58
	call 0c85ah		;4d5b   ; pasa el dibujo que hay preparado a la ventana grande
	xor a			;4d5e   ; texto 00: Más adelante hay un bosque de ciruelos. «¡Oh! ¡Vamos a poder comer...
	call dice		;4d5f   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4d62   ; el ordenador solo hace una pausa
	ld a,(0d0e2h)		;4d65   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 4,a		;4d68   ; bit 4: el que tiene el libro de medicina. Nadie lo pone nunca
	jr nz,ciruelas_maduras		;4d6a
	call 0c84eh		;4d6c   ; un numero al azar de 0 a 255, en A
	and 003h		;4d6f   ; al azar, de 0 a 3
	jr z,L_4D7B		;4d71
	cp 001h		;4d73
	jr z,ciruelas_verdes		;4d75
	cp 002h		;4d77
	jr z,ciruelas_maduras		;4d79
L_4D7B:
	ld a,003h		;4d7b   ; 0 y 3: los hombres comen y siguen
	call dice		;4d7d   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;4d80   ; el ordenador solo hace una pausa
ciruelas_verdes:
	call dice		;4d83   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;4d86   ; musica de un golpe malo
	call 0c872h		;4d88   ; toca lo que diga A y, si es musica, la apunta
	ld a,001h		;4d8b   ; pierde un turno
	ld (0d0e0h),a		;4d8d   ; turnos que descansa, y lo que gana
	jp espera_la_barra		;4d90   ; el ordenador solo hace una pausa
ciruelas_maduras:
	ld a,002h		;4d93   ; texto 02: «¡Bien! Dad ciruelas a los heridos.» Los soldados comen las ciruelas y...
	call dice		;4d95   ; escribe en el cuadro el texto A de la lista de A800
	ld a,007h		;4d98   ; musica de alegria
	call 0c872h		;4d9a   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0dch)		;4d9d   ; todos los hombres
	ld (0d0c2h),a		;4da0   ; sus hombres
	jp espera_la_barra		;4da3   ; el ordenador solo hace una pausa
suceso_rio:		; Hay que sacar un 1 o un 6
	xor a			;4da6   ; la lamina 0
	ld bc,00000h		;4da7   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4daa
	call 0c85ah		;4dad   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;4db0   ; texto 04: El dios del río está de mal humor: baja revuelto y no parece que se...
	call dice		;4db2   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4db5   ; el ordenador solo hace una pausa
	ld a,001h		;4db8   ; un dado
	call echa_los_dados		;4dba
	call espera_los_dados		;4dbd   ; hasta que se paren todos
	call 0c80fh		;4dc0   ; limpia el cuadro de texto
	call suma_los_dados		;4dc3
	cp 001h		;4dc6
	jr z,cruza_el_rio		;4dc8
	cp 006h		;4dca
	jr z,cruza_el_rio		;4dcc
	xor a			;4dce
	ld (04630h),a		;4dcf   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4dd2   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 0,(hl)		;4dd5   ; bit 0: se queda aqui
	ld hl,suceso_rio		;4dd7   ; en el proximo turno, lo mismo
	ld (0d0e3h),hl		;4dda   ; la rutina que lo retiene
	ld a,008h		;4ddd   ; musica de un golpe malo
	call 0c872h		;4ddf   ; toca lo que diga A y, si es musica, la apunta
	ld a,006h		;4de2   ; texto 06: «¡Nada! La oración no llega.» [héroe] tendrá que quedarse aquí un tiempo.
	call dice_y_espera		;4de4
	jp borra_los_dados		;4de7   ; las seis fichas de los dados, a cero
cruza_el_rio:
	ld hl,053ffh		;4dea   ; las once casillas de rio: la que se cruza deja de serlo
	ld b,00bh		;4ded
	call borra_de_la_lista		;4def
	call suelta_a_los_retenidos		;4df2   ; y suelta a los que esten esperando en ella
	ld a,002h		;4df5
	ld (04630h),a		;4df7   ; y anda dos pasos
	ld a,005h		;4dfa   ; texto 05: «¡Bien! El río se ha calmado.» [héroe] construye balsas y cruza.
	call dice_y_espera		;4dfc
	jp borra_los_dados		;4dff   ; las seis fichas de los dados, a cero
suceso_enfermedad:		; Un hombre menos por casilla, hasta curarse
	xor a			;4e02   ; la lamina 0
	ld bc,00001h		;4e03   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;4e06
	call 0c85ah		;4e09   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,0d0e2h		;4e0c   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 1,(hl)		;4e0f   ; bit 1: enfermo
	ld a,008h		;4e11   ; musica de un golpe malo
	call 0c872h		;4e13   ; toca lo que diga A y, si es musica, la apunta
	ld a,007h		;4e16   ; texto 07: Uno cayó enfermo, y el mal se extiende entre los soldados en un abrir y...
	jp dice_y_espera		;4e18
suceso_langostas:		; Se quedan en la mitad
	ld a,002h		;4e1b   ; la lamina 2
	ld bc,00000h		;4e1d   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4e20
	call 0c85ah		;4e23   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,008h		;4e26   ; musica de un golpe malo
	call 0c872h		;4e28   ; toca lo que diga A y, si es musica, la apunta
	ld a,008h		;4e2b   ; texto 08: «¡Mirad eso!» Una nube de langostas que tapa el cielo se come todo lo...
	call dice		;4e2d   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0c2h)		;4e30   ; sus hombres
	srl a		;4e33   ; la mitad de los hombres
	ld (0d0c2h),a		;4e35   ; sus hombres
	call pon_los_hombres		;4e38
	call espera_la_barra		;4e3b   ; el ordenador solo hace una pausa
	jp mira_si_queda_alguien		;4e3e
suceso_edicto:		; Un mensajero del emperador: un punto de fama
	ld a,002h		;4e41   ; la lamina 2
	ld bc,00002h		;4e43   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4e46
	call 0c85ah		;4e49   ; pasa el dibujo que hay preparado a la ventana grande
	ld e,009h		;4e4c   ; +9: la fama
	call suma_una_cualidad		;4e4e
	ld a,009h		;4e51   ; texto 09: «¿Ese que pasa es el ejército del general [héroe]?» «Así es, como...
	call dice_y_espera		;4e53
	jp borra_el_suceso		;4e56   ; cada casilla vale una vez
suceso_tigre:		; Si acepta y lo vence, un punto de fuerza; si dice que no, pierde uno de virtud
	call 00f87h		;4e59   ; calla
	ld a,004h		;4e5c   ; la lamina 4
	ld bc,00000h		;4e5e   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4e61
	call 0c85ah		;4e64   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;4e67   ; musica de los encargos
	call 0c872h		;4e69   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0c2h)		;4e6c   ; el ordenador acepta con 25 hombres o mas
	cp 019h		;4e6f
	jr c,L_4E78		;4e71
	ld a,001h		;4e73
	ld (053bdh),a		;4e75   ; lo que contestara el ordenador
L_4E78:
	ld a,00ah		;4e78   ; texto 0A: Al pasar por una aldea, los aldeanos acuden con una petición. «Os lo...
	call dice		;4e7a   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4e7d   ; la respuesta: 0 si, 1 no
	or a			;4e80
	jr z,lucha_con_el_tigre		;4e81
	ld e,006h		;4e83   ; +6: la virtud
	call resta_una_cualidad		;4e85   ; no baja de 0
	ld a,00eh		;4e88   ; texto 0E: «Somos un ejército de voluntarios que quiere devolver la paz al mundo...
	call dice_y_espera		;4e8a
	jp vuelve_la_musica_del_mapa		;4e8d
lucha_con_el_tigre:
	ld a,00bh		;4e90   ; texto 0B: «Dejadlo de nuestra cuenta: ante mi ejército, un tigre no es nada que...
	call dice_y_espera		;4e92
	ld a,01dh		;4e95   ; el tigre
	call combate		;4e97
	ld a,(0656bh)		;4e9a   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;4e9d   ; bit 2: ha perdido
	jr nz,L_4EB1		;4e9f
	ld e,008h		;4ea1   ; +8: la fuerza
	call suma_una_cualidad		;4ea3
	ld a,00ch		;4ea6   ; texto 0C: Tras un duro combate, [héroe] y los suyos matan al tigre. La fuerza de...
	call dice_y_espera		;4ea8
	call vuelve_la_musica_del_mapa		;4eab
	jp borra_el_suceso		;4eae   ; cada casilla vale una vez
L_4EB1:
	ld a,00dh		;4eb1   ; texto 0D: «¡No hay quien pueda con ese monstruo!» Los soldados huyen a cuál más...
	call dice_y_espera		;4eb3
	jp vuelve_la_musica_del_mapa		;4eb6
suceso_dique:		; 500 monedas por un punto de inteligencia; si dice que no, uno menos de fama
	call 00f87h		;4eb9   ; calla
	ld a,004h		;4ebc   ; la lamina 4
	ld bc,00000h		;4ebe   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4ec1
	call 0c85ah		;4ec4   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;4ec7   ; musica de los encargos
	call 0c872h		;4ec9   ; toca lo que diga A y, si es musica, la apunta
	call 0c86ch		;4ecc   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_4EE1		;4ecf
	ld hl,(0d0cah)		;4ed1   ; su dinero
	ld de,002bch		;4ed4   ; el ordenador, con 700 monedas
	xor a			;4ed7
	sbc hl,de		;4ed8
	jr c,L_4EE1		;4eda
	ld a,001h		;4edc
	ld (053bdh),a		;4ede   ; lo que contestara el ordenador
L_4EE1:
	ld a,00fh		;4ee1   ; texto 0F: A la orilla del gran río se acercan unos aldeanos. «¡E-esperad, por...
	call dice		;4ee3   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4ee6   ; la respuesta: 0 si, 1 no
	or a			;4ee9
	jr nz,no_hay_dique		;4eea
	ld hl,(0d0cah)		;4eec   ; su dinero
	ld de,001f4h		;4eef   ; las 500 que cuesta
	xor a			;4ef2
	sbc hl,de		;4ef3
	jr c,no_hay_dique		;4ef5
	ld (0d0cah),hl		;4ef7   ; su dinero
	ld a,010h		;4efa   ; texto 10: «Entendido. No puedo quedarme mirando las penas del pueblo. Os haré el...
	call dice		;4efc   ; escribe en el cuadro el texto A de la lista de A800
	ld e,007h		;4eff   ; +7: la inteligencia
	call suma_una_cualidad		;4f01
	call pon_el_dinero		;4f04
	call borra_el_suceso		;4f07   ; cada casilla vale una vez
	call espera_la_barra		;4f0a   ; el ordenador solo hace una pausa
	jp vuelve_la_musica_del_mapa		;4f0d
no_hay_dique:
	ld e,009h		;4f10   ; +9: la fama
	call resta_una_cualidad		;4f12   ; no baja de 0
	ld a,011h		;4f15   ; texto 11: «Hum... Me gustaría echaros una mano, pero tenemos prisa. Pedídselo...
	call dice_y_espera		;4f17
	jp vuelve_la_musica_del_mapa		;4f1a
suceso_ermitano:		; Dos turnos con el por un punto de virtud; si dice que no, uno menos de inteligencia
	ld a,003h		;4f1d   ; la lamina 3
	ld bc,00001h		;4f1f   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;4f22
	call 0c85ah		;4f25   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,012h		;4f28   ; texto 12: Entre la niebla de las montañas aparece, no se sabe de dónde, un...
	call dice		;4f2a   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4f2d   ; la respuesta: 0 si, 1 no
	or a			;4f30
	jr nz,lo_echa		;4f31
	ld a,012h		;4f33   ; dos turnos, y un punto
	ld (0d0e0h),a		;4f35   ; turnos que descansa, y lo que gana
	ld a,006h		;4f38   ; en la cualidad 6: la virtud
	ld (0d0e1h),a		;4f3a   ; que cualidad gana
	ld a,013h		;4f3d   ; texto 13: «Tenéis razón: quien quiere estar por encima de los hombres necesita la...
	call dice_y_espera		;4f3f
	jp borra_el_suceso		;4f42   ; cada casilla vale una vez
lo_echa:
	ld e,007h		;4f45
	call resta_una_cualidad		;4f47   ; no baja de 0
	ld a,014h		;4f4a   ; texto 14: «¡Déjate de bromas! ¿Quién va a ser discípulo de un hechicero? No me...
	jp dice_y_espera		;4f4c
suceso_nieve:		; Hay que sacar un 6
	ld a,001h		;4f4f   ; la lamina 1
	ld bc,00000h		;4f51   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4f54
	call 0c85ah		;4f57   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,015h		;4f5a   ; texto 15: Una ventisca cierra el paso a [héroe]. «¡Maldita sea! Así no hay manera...
	call dice		;4f5c   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4f5f   ; el ordenador solo hace una pausa
	ld a,001h		;4f62   ; 1 dado
	call echa_los_dados		;4f64
	call espera_los_dados		;4f67   ; hasta que se paren todos
	call 0c80fh		;4f6a   ; limpia el cuadro de texto
	call suma_los_dados		;4f6d   ; con otro numero, se queda
	cp 006h		;4f70
	jr z,L_4F90		;4f72
	xor a			;4f74
	ld (04630h),a		;4f75   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4f78   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 0,(hl)		;4f7b   ; aviso 0: retenido
	ld hl,suceso_nieve		;4f7d
	ld (0d0e3h),hl		;4f80   ; la rutina que lo retiene
	ld a,008h		;4f83   ; musica de un golpe malo
	call 0c872h		;4f85   ; toca lo que diga A y, si es musica, la apunta
	ld a,017h		;4f88   ; texto 17: «¡Hum! La ventisca va a más.» [héroe] tendrá que esperar aquí a que amaine.
	call dice_y_espera		;4f8a
	jp borra_los_dados		;4f8d   ; las seis fichas de los dados, a cero
L_4F90:
	ld hl,05460h		;4f90   ; las casillas de nieve
	ld b,002h		;4f93
	call borra_de_la_lista		;4f95
	call suelta_a_los_retenidos		;4f98   ; A los que esten en esta misma casilla
	ld a,001h		;4f9b
	ld (04630h),a		;4f9d   ; lo que ha salido, o los pasos que quedan
	ld a,016h		;4fa0   ; texto 16: «¡Oh! Ya nieva menos. ¡Todos deprisa, a cruzar la montaña!» [héroe]...
	call dice_y_espera		;4fa2
	jp borra_los_dados		;4fa5   ; las seis fichas de los dados, a cero
suceso_libro:		; Hua Tuo le da su libro de medicina. Solo lo dice: no le da nada
	ld a,002h		;4fa8   ; la lamina 2
	ld bc,00001h		;4faa   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;4fad
	call 0c85ah		;4fb0   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,018h		;4fb3   ; texto 18: «Vaya, ¿no es [héroe] quien pasa por ahí?» «¡Oh! ¿No sois el maestro...
	call dice_y_espera		;4fb5
	jp borra_el_suceso		;4fb8   ; cada casilla vale una vez
suceso_emboscada:		; La que prepara otro jugador con el libro de Sun Wu
	ld hl,0d0e2h		;4fbb   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 3,(hl)		;4fbe   ; ya no hay emboscada
	xor a			;4fc0   ; la lamina 0
	ld bc,00002h		;4fc1   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4fc4
	call 0c85ah		;4fc7   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,(0d0e5h)		;4fca   ; los hombres que cuesta
	call numero_corto		;4fcd
	ld a,008h		;4fd0   ; musica de un golpe malo
	call 0c872h		;4fd2   ; toca lo que diga A y, si es musica, la apunta
	ld a,01ah		;4fd5   ; texto 1A: «¡Aaaah!» «¡E-e-es una emboscada! ¡Todos a luchar!» En el ataque por...
	call dice		;4fd7   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0c2h)		;4fda   ; sus hombres
	ld hl,(0d0e5h)		;4fdd   ; los hombres que le costara la emboscada
	sub l			;4fe0
	jr nc,L_4FE4		;4fe1
	xor a			;4fe3   ; no baja de cero
L_4FE4:
	ld (0d0c2h),a		;4fe4   ; sus hombres
	xor a			;4fe7
	ld (0d0e5h),a		;4fe8   ; los hombres que le costara la emboscada
	call pon_los_hombres		;4feb
	call espera_la_barra		;4fee   ; el ordenador solo hace una pausa
mira_si_queda_alguien:
	ld a,(0d0c2h)		;4ff1   ; sus hombres
	or a			;4ff4
	ret nz			;4ff5
	xor a			;4ff6   ; los textos comunes
	call pon_los_textos		;4ff7
	ld a,008h		;4ffa   ; musica de un golpe malo
	call 0c872h		;4ffc   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;4fff   ; vuelve a la ultima ciudad
	jp 0c80fh		;5002   ; limpia el cuadro de texto
jefe_cheng_yuanzhi:		; El castillo de Qingzhou, cercado por los Turbantes Amarillos
	ld a,008h		;5005   ; la lamina 8
	ld bc,00100h		;5007   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;500a
	call 0c85ah		;500d   ; pasa el dibujo que hay preparado a la ventana grande
	xor a			;5010   ; texto 00: El ejército de [héroe] llega a la vista del castillo de Qingzhou, a...
	call dice_y_espera		;5011
	ld a,015h		;5014   ; contra Cheng Yuanzhi
	call combate		;5016
	ld a,(0656bh)		;5019   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;501c   ; ha perdido
	ret nz			;501e
	call borra_el_suceso		;501f   ; cada casilla vale una vez
	ret			;5022
jefe_zhang_bao:		; El desfiladero de Tiemen, y Zhang Bao
	ld a,008h		;5023   ; la lamina 8
	ld bc,00101h		;5025   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5028
	call 0c85ah		;502b   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,001h		;502e   ; texto 01: «¡Ja, ja, ja! ¿Vienes a que te demos otra paliza? ¡La magia de Zhang...
	call dice_y_espera		;5030
	ld a,001h		;5033   ; bit 0: contra un jefe no se huye
	ld (0656bh),a		;5035   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,016h		;5038   ; contra Zhang Bao
	call combate		;503a
	ld a,(0656bh)		;503d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5040   ; ha perdido
	ret nz			;5042
	ld a,001h		;5043   ; los textos de la historia
	call pon_los_textos		;5045
	ld a,002h		;5048   ; texto 02: «¡Lo conseguimos! ¡[héroe] ha acabado con Zhang Bao, el General de la...
premio_del_jefe:
	call dice_y_espera		;504a
	ld a,003h		;504d   ; un punto en cada una de las cuatro cualidades
	call dice_y_espera		;504f
	ld hl,0d0c6h		;5052   ; +6, +7, +8 y +9
	ld b,004h		;5055
	call sube_las_cuatro		;5057   ; hasta 15
	call borra_el_suceso		;505a   ; cada casilla vale una vez
	ret			;505d
jefe_hua_xiong:		; El paso de Sishui
	ld a,008h		;505e   ; la lamina 8
	ld bc,00102h		;5060   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;5063
	call 0c85ah		;5066   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;5069   ; texto 04: [héroe] y los suyos llegan al paso de Sishui. «¡Rebeldes que os alzáis...
	call dice_y_espera		;506b
	ld a,001h		;506e
	ld (0656bh),a		;5070   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,017h		;5073   ; contra Hua Xiong
	call combate		;5075
	ld a,(0656bh)		;5078   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;507b   ; ha perdido
	ret nz			;507d
	ld a,001h		;507e   ; los textos de la historia
	call pon_los_textos		;5080
	ld a,005h		;5083
	jp premio_del_jefe		;5085
jefe_lu_bu:		; El paso de Hulao
	ld a,00ah		;5088   ; la lamina 10
	ld bc,00100h		;508a   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;508d
	call 0c85ah		;5090   ; pasa el dibujo que hay preparado a la ventana grande
	call 00f87h		;5093   ; calla
	ld a,00eh		;5096   ; musica de los encargos
	call 0c872h		;5098   ; toca lo que diga A y, si es musica, la apunta
	ld a,006h		;509b   ; texto 06: [héroe] llega al paso de Hulao, donde está el temible Lü Bu. «¡Lü Bu!...
	call dice_y_espera		;509d
	ld hl,0d0e2h		;50a0   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 2,(hl)		;50a3   ; bit 2: lleva a Diaochan
	jr z,pelea_con_lu_bu		;50a5
	res 2,(hl)		;50a7   ; aviso 2: lo que lleva para mas adelante
	ld a,007h		;50a9   ; texto 07: «(¡Eso es! Que nos ayude Diaochan, la que me confió Wang Yun.)» «¡Eh...
	call dice_y_espera		;50ab
lu_bu_se_une:		; Con Diaochan no hay combate: Lu Bu se casa con ella y entra a servirle
	ld a,00ah		;50ae   ; la lamina 10
	ld bc,00101h		;50b0   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;50b3
	call 0c85ah		;50b6   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,008h		;50b9   ; texto 08: «¿Cómo podré agradecéroslo, señor [héroe]? Darme por esposa a una mujer...
	call dice		;50bb   ; escribe en el cuadro el texto A de la lista de A800
	call carga_los_generales		;50be
	ld a,05ch		;50c1   ; 5C: Lu Bu, el 93 de la lista
	ld (06483h),a		;50c3   ; que general es
	call lee_al_general		;50c6   ; su nombre, lo que suma y lo que pide
	call entra_a_servir		;50c9
	jp L_5179		;50cc
pelea_con_lu_bu:
	ld a,009h		;50cf   ; texto 09: «No queda otro remedio. ¡Lü Bu, resolvamos esto aquí!» «Je, je, muy...
	call dice_y_espera		;50d1
	ld a,001h		;50d4
	ld (0656bh),a		;50d6   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,018h		;50d9   ; contra Lü Bu
	call combate		;50db
	ld a,(0656bh)		;50de   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;50e1   ; ha perdido
	ret nz			;50e3
	ld a,001h		;50e4   ; los textos de la historia
	call pon_los_textos		;50e6
	ld a,00ah		;50e9
	jp premio_del_jefe		;50eb
jefe_li_ru:		; Luoyang, vacia y ardiendo
	ld a,00ah		;50ee   ; la lamina 10
	ld bc,00102h		;50f0   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;50f3
	call 0c85ah		;50f6   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00bh		;50f9   ; texto 0B: Vencido Lü Bu, el ejército de [héroe] llega por fin a Luoyang. Pero en...
	call dice		;50fb   ; escribe en el cuadro el texto A de la lista de A800
	ld a,00bh		;50fe   ; la lamina 11
	ld bc,00100h		;5100   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;5103
	call 0c85ah		;5106   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;5109   ; musica de combate
	call 0c872h		;510b   ; toca lo que diga A y, si es musica, la apunta
	ld a,00ch		;510e   ; texto 0C: «Je, je, je, habéis caído en la trampa. El señor Dong Zhuo ya no está...
	call dice		;5110   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;5113
	ld (0656bh),a		;5115   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,019h		;5118   ; contra Li Ru
	call combate		;511a
	ld a,(0656bh)		;511d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5120   ; ha perdido
	ret nz			;5122
	ld a,001h		;5123   ; los textos de la historia
	call pon_los_textos		;5125
	call 00f87h		;5128   ; calla
	ld a,003h		;512b   ; musica del mapa
	call 0c872h		;512d   ; toca lo que diga A y, si es musica, la apunta
	ld a,00dh		;5130
	jp premio_del_jefe		;5132
suceso_wang_yun:		; La casa de Wang Yun: da a Diaochan a quien tenga un 6 en alguna cualidad
	ld hl,0d0c6h		;5135   ; su virtud
	ld b,004h		;5138   ; mira las cuatro cualidades
L_513A:
	ld a,(hl)			;513a
	cp 006h		;513b   ; seis puntos
	jr z,diaochan		;513d
	inc hl			;513f
	djnz L_513A		;5140
	ld a,001h		;5142   ; los textos de la historia
	call pon_los_textos		;5144
	ld a,018h		;5147   ; texto 18: «Aquí no parece que viva nadie.»
	jp dice_y_espera		;5149
diaochan:
	ld a,00bh		;514c   ; la lamina 11
	ld bc,00101h		;514e   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5151
	call 0c85ah		;5154   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;5157   ; texto 0E: «¿Hum? ¿No es esta la casa de Wang Yun?» «¡Vaya! ¿No sois el señor...
	call dice_y_espera		;5159
	ld a,00bh		;515c   ; la lamina 11
	ld bc,00102h		;515e   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;5161
	call 0c85ah		;5164   ; pasa el dibujo que hay preparado a la ventana grande
	call 00f87h		;5167   ; calla
	ld a,00eh		;516a   ; musica de los encargos
	call 0c872h		;516c   ; toca lo que diga A y, si es musica, la apunta
	ld hl,0d0e2h		;516f   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 2,(hl)		;5172   ; bit 2: ahora la lleva
	ld a,00fh		;5174   ; texto 0F: «¿Qué os pasa, Wang Yun? No tenéis buena cara.» «Se me nota, ¿verdad?...
	call dice_y_espera		;5176
L_5179:
	call borra_el_suceso		;5179   ; cada casilla vale una vez
	call 00f87h		;517c   ; calla
	ld a,003h		;517f   ; musica del mapa
	jp 0c872h		;5181   ; toca lo que diga A y, si es musica, la apunta
jefe_dong_zhuo:		; Chang'an: tres combates seguidos
	ld a,00ch		;5184   ; la lamina 12
	ld bc,00100h		;5186   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;5189
	call 0c85ah		;518c   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,010h		;518f   ; texto 10: [héroe] llega por fin a Chang'an, donde le espera Dong Zhuo. «¡Aquí...
	call dice		;5191   ; escribe en el cuadro el texto A de la lista de A800
	ld a,00ch		;5194   ; la lamina 12
	ld bc,00101h		;5196   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5199
	call 0c85ah		;519c   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,005h		;519f   ; musica de jefe
	call 0c872h		;51a1   ; toca lo que diga A y, si es musica, la apunta
	ld a,011h		;51a4   ; texto 11: «¡Ja, ja, ja, ja! Os esperaba. ¡Novatos! ¿Creíais que Dong Zhuo os iba...
	call dice		;51a6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,00ch		;51a9   ; la lamina 12
	ld bc,00102h		;51ab   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;51ae
	call 0c85ah		;51b1   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,012h		;51b4   ; texto 12: Dong Zhuo levanta la mano derecha y las tropas de Li Jue y Guo Si...
	call dice		;51b6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,01ah		;51b9   ; Li Jue
	call combate_de_jefe		;51bb
	ld a,(0656bh)		;51be   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;51c1   ; ha perdido
	ret nz			;51c3
	call espera_un_poco		;51c4
	ld a,01bh		;51c7   ; Guo Si
	call combate_de_jefe		;51c9
	ld a,(0656bh)		;51cc   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;51cf   ; ha perdido
	ret nz			;51d1
	call espera_un_poco		;51d2
	ld a,01ch		;51d5   ; Dong Zhuo
	ld hl,0656bh		;51d7   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld (hl),041h		;51da   ; bit 6: el ultimo combate, con otra musica
	call combate		;51dc
	ld a,(0656bh)		;51df   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;51e2   ; ha perdido
	ret nz			;51e4
	ld a,001h		;51e5   ; los textos de la historia
	call pon_los_textos		;51e7
	call 00f87h		;51ea   ; calla
	ld a,003h		;51ed   ; musica del mapa
	call 0c872h		;51ef   ; toca lo que diga A y, si es musica, la apunta
	ld a,013h		;51f2   ; texto 13: «¡Hasta aquí has llegado, Dong Zhuo! ¡Prepárate!» «¡E-espera...!...
	call dice		;51f4   ; escribe en el cuadro el texto A de la lista de A800
	ld a,0ffh		;51f7   ; FF: ha ganado la partida
	ld (0656bh),a		;51f9   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	jp espera_la_barra		;51fc   ; el ordenador solo hace una pausa
combate_de_jefe:
	ld hl,0656bh		;51ff   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld (hl),001h		;5202
	jp combate		;5204
sube_las_cuatro:		; Hasta 15
	ld a,(hl)			;5207   ; 15 es lo mas que hay
	cp 00fh		;5208
	jr z,L_520D		;520a
	inc (hl)			;520c
L_520D:
	inc hl			;520d
	djnz sube_las_cuatro		;520e
	ret			;5210
sube_una_cualquiera:		; Virtud, inteligencia o fuerza
	call 0c84eh		;5211   ; un numero al azar de 0 a 255, en A
L_5214:
	sub 003h		;5214   ; al azar, entre tres
	jr nc,L_5214		;5216
	add a,009h		;5218   ; +6, +7 o +8
	ld e,a			;521a
	ld d,000h		;521b
	ld hl,0d0c0h		;521d   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;5220
	ld a,(hl)			;5221
	cp 00fh		;5222   ; 15 es lo mas que hay
	ret z			;5224
	inc (hl)			;5225
	ret			;5226
cuantos_se_van:		; La decima parte de sus hombres, por 1, 2 o 3. Nadie llega: el campo de batalla no tiene casilla en esta historia
	ld h,00ah		;5227   ; entre 10
	call 0c842h		;5229   ; L entre H: queda el cociente en L y el resto en H
	push hl			;522c
	call 0c84eh		;522d   ; un numero al azar de 0 a 255, en A
	pop hl			;5230   ; al azar: 1, 2 o 3 veces
	and 003h		;5231
	jr z,L_5248		;5233
	cp 001h		;5235
	jr z,L_523F		;5237
	cp 002h		;5239
	jr z,L_5244		;523b
	jr L_5248		;523d
L_523F:
	ld a,l			;523f
	add a,l			;5240
	ld l,a			;5241
	jr L_5248		;5242
L_5244:
	ld a,l			;5244
	add a,l			;5245
	add a,l			;5246
	ld l,a			;5247
L_5248:
	push hl			;5248
	ld h,000h		;5249
	call numero		;524b   ; HL en cinco letras, sin ceros delante
	pop hl			;524e
	ret			;524f
pierde_unos_cuantos:		; Tampoco llega nadie
	ld hl,(0d0c2h)		;5250   ; sus hombres
	call cuantos_se_van		;5253   ; la decima parte de sus hombres, por 1, 2 o 3
	ld a,(0d0c2h)		;5256   ; sus hombres
	sub l			;5259
	ld (0d0c2h),a		;525a   ; sus hombres
	ret			;525d
dice_y_espera:
	call dice		;525e   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;5261   ; el ordenador solo hace una pausa
espera_la_barra:		; El ordenador solo hace una pausa
	call 0c86ch		;5264   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr c,L_5276		;5267
	call espera_un_cuadro		;5269
	ld a,(0cf49h)		;526c   ; lo que se acaba de apretar
	bit 4,a		;526f   ; la barra
	jr z,espera_la_barra		;5271
	jp 0c80fh		;5273   ; limpia el cuadro de texto
L_5276:
	call 0c86fh		;5276   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c80fh		;5279   ; limpia el cuadro de texto
suelta_a_los_retenidos:		; A los que esten en esta misma casilla
	ld iy,0d000h		;527c   ; las fichas de los cuatro
	ld b,004h		;5280
L_5282:
	bit 0,(iy+022h)		;5282   ; bit 0: retenido
	jr z,L_529A		;5286
	ld hl,(0d0d9h)		;5288   ; en que casilla esta
	ld e,(iy+019h)		;528b   ; esta en la misma casilla
	ld d,(iy+01ah)		;528e   ; su casilla, el byte alto
	xor a			;5291
	sbc hl,de		;5292
	jr nz,L_529A		;5294
	res 0,(iy+022h)		;5296   ; ya puede seguir
L_529A:
	ld de,00030h		;529a   ; 48 bytes por ficha
	add iy,de		;529d
	djnz L_5282		;529f
	ld hl,0d0e2h		;52a1   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 0,(hl)		;52a4   ; aviso 0: retenido
	ret			;52a6
borra_el_suceso:		; Cada casilla vale una vez
	ld hl,(053beh)		;52a7   ; la casilla del suceso en la lista
	ld (hl),000h		;52aa
	inc hl			;52ac
	ld (hl),000h		;52ad
	ret			;52af
borra_de_la_lista:
	ld e,(hl)			;52b0   ; la casilla de la lista
	inc hl			;52b1
	ld d,(hl)			;52b2
	inc hl			;52b3
	push hl			;52b4
	ld hl,(0d0d9h)		;52b5   ; en que casilla esta
	xor a			;52b8
	sbc hl,de		;52b9   ; es donde esta?
	jr z,borra_esa		;52bb
	pop hl			;52bd
	djnz borra_de_la_lista		;52be
	ret			;52c0
borra_esa:
	pop hl			;52c1
	dec hl			;52c2
	ld (hl),000h		;52c3   ; el byte alto, a cero
	dec hl			;52c5
	ld (hl),000h		;52c6   ; y el bajo
	ret			;52c8
pon_la_escena:		; A = que lamina; B = que textos; C = que dibujo, de 0 a 2
	ld hl,053aah		;52c9   ; que lamina hay cargada
	cp (hl)			;52cc   ; es la que esta puesta
	jr nz,carga_la_lamina		;52cd
	ld a,b			;52cf
	inc hl			;52d0
	inc hl			;52d1
	cp (hl)			;52d2
	jr z,coloca_el_dibujo		;52d3
	ld (053abh),bc		;52d5   ; que dibujo de la lamina
	jr y_sus_textos		;52d9
carga_la_lamina:
	ld (053aah),a		;52db   ; que lamina hay cargada
	ld (053abh),bc		;52de   ; que dibujo de la lamina
	ld l,a			;52e2
	ld h,000h		;52e3   ; tres bytes cada una: sector y cuantos
	ld e,a			;52e5
	ld d,000h		;52e6
	add hl,hl			;52e8
	add hl,de			;52e9
	ld de,053c0h		;52ea   ; los sectores de cada lamina
	add hl,de			;52ed
	ld e,(hl)			;52ee
	inc hl			;52ef
	ld d,(hl)			;52f0
	inc hl			;52f1
	ld b,(hl)			;52f2
	ex de,hl			;52f3
	call 0c80ch		;52f4   ; B sectores desde el HL, a 8000
	call 0c800h		;52f7   ; quita la interrupcion de cuadro en R#1
	ld hl,08000h		;52fa   ; la lista de los nombres de los generales
	ld de,08000h		;52fd
	call 0c821h		;5300   ; a la VRAM
	call 0c803h		;5303   ; la vuelve a poner
	call espera_un_cuadro		;5306
y_sus_textos:
	ld hl,00075h		;5309
	ld a,(053ach)		;530c   ; que textos hay cargados
	or a			;530f
	jr z,L_5315		;5310
	ld hl,000beh		;5312
L_5315:
	call lee_los_textos		;5315
	ld bc,(053abh)		;5318   ; que dibujo de la lamina
coloca_el_dibujo:
	ld a,c			;531c   ; bit 4: es un enemigo
	bit 4,a		;531d
	jr nz,coloca_al_enemigo		;531f
	ld l,038h		;5321   ; 56 lineas cada uno
	call 0c84bh		;5323   ; A por L, en DE
	ld a,e			;5326
	ld (053b0h),a		;5327   ; la linea del dibujo en la lamina
	xor a			;532a
	ld (053aeh),a		;532b   ; la orden que coloca un dibujo de 112 por 112
	ld (053b4h),a		;532e   ; la mitad de arriba o la de abajo
	ld hl,053aeh		;5331   ; la orden que coloca un dibujo de 112 por 112
	call 0c806h		;5334   ; la mitad de arriba
	ld a,070h		;5337
	ld (053aeh),a		;5339   ; la orden que coloca un dibujo de 112 por 112
	ld a,038h		;533c
	ld (053b4h),a		;533e   ; la mitad de arriba o la de abajo
	ld hl,053aeh		;5341   ; la orden que coloca un dibujo de 112 por 112
	jp 0c806h		;5344   ; y la de abajo
coloca_al_enemigo:
	ld b,000h		;5347
	bit 2,a		;5349   ; bit 2: la segunda fila
	jr z,L_534F		;534b
	ld b,058h		;534d
L_534F:
	ld a,b			;534f
	ld (06abeh),a		;5350   ; su linea
	ld a,c			;5353   ; 88 lineas cada fila
	and 003h		;5354
	ld l,038h		;5356
	call 0c84bh		;5358   ; 56 puntos cada uno
	ld a,e			;535b
	ld (06abch),a		;535c   ; la columna del enemigo en la lamina
	ld hl,06abch		;535f   ; la columna del enemigo en la lamina
	jp 0c806h		;5362   ; da al VDP la orden de 15 bytes de HL
vuelve_la_musica_del_mapa:
	call 00f87h		;5365   ; calla
	ld a,003h		;5368   ; musica del mapa
	jp 00fc3h		;536a   ; toca lo que diga A
pon_los_textos:		; A = 0, los comunes; 1, los de la historia. Si no estan ya
	ld hl,053ach		;536d   ; que textos hay cargados
	cp (hl)			;5370
	ret z			;5371
	ld (hl),a			;5372
	ld hl,00075h		;5373
	or a			;5376
	jr z,lee_los_textos		;5377
	ld hl,000beh		;5379
lee_los_textos:
	ld (0cfaeh),hl		;537c   ; el sector que se lee
	call 0c860h		;537f   ; vuelve a poner la BIOS
L_5382:
	ld hl,(0cfaeh)		;5382   ; el sector que se lee
	ld de,0a800h		;5385   ; a A800
	ld b,00ah		;5388   ; 10 sectores
	xor a			;538a
	call 0c103h		;538b   ; lee B sectores desde el HL en DE
	jr c,L_5382		;538e
	jp 0c85dh		;5390   ; pone la RAM donde esta la BIOS
suma_una_cualidad:		; E = cual. Hasta 15
	ld d,000h		;5393   ; la ficha
	ld hl,0d0c0h		;5395   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;5398   ; el sitio de la cualidad
	ld a,(hl)			;5399
	cp 00fh		;539a
	ret z			;539c
	inc (hl)			;539d
	ret			;539e
resta_una_cualidad:		; No baja de 0
	ld d,000h		;539f
	ld hl,0d0c0h		;53a1   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;53a4
	ld a,(hl)			;53a5
	or a			;53a6
	ret z			;53a7
	dec (hl)			;53a8
	ret			;53a9

; ----------------------------------------------------------------------
; DATOS que_lamina_hay_cargada: Que lamina hay cargada
;   0x53aa..0x53ab  (1 bytes)
DATA_que_lamina_hay_cargada:
	defb 0ffh	; 53aa

; ----------------------------------------------------------------------
; DATOS que_dibujo_de_la_lamina: Que dibujo de la lamina
;   0x53ab..0x53ac  (1 bytes)
DATA_que_dibujo_de_la_lamina:
	defb 000h	; 53ab

; ----------------------------------------------------------------------
; DATOS que_textos_hay_cargados: Que textos hay cargados
;   0x53ac..0x53ad  (1 bytes)
DATA_que_textos_hay_cargados:
	defb 0ffh	; 53ac

; ----------------------------------------------------------------------
; DATOS 1_en_8000_estan_los_generales_y: 1: en 8000 estan los generales y no
;   la ciudad
;   0x53ad..0x53ae  (1 bytes)
DATA_53AD:
	defb 001h	; 53ad

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_un_dibujo_de: La orden que coloca un dibujo de 112
;   por 112
;   0x53ae..0x53b0  (2 bytes)
DATA_la_orden_que_coloca_un_dibujo_de:
	defb 000h,000h	; 53ae

; ----------------------------------------------------------------------
; DATOS la_linea_del_dibujo_en_la_lamina: La linea del dibujo en la lamina
;   0x53b0..0x53b4  (4 bytes)
DATA_la_linea_del_dibujo_en_la_lamina:
	defb 000h,001h,090h,000h	; 53b0

; ----------------------------------------------------------------------
; DATOS la_mitad_de_arriba_o_la_de: La mitad de arriba o la de abajo
;   0x53b4..0x53bd  (9 bytes)
DATA_la_mitad_de_arriba_o_la_de:
	defb 000h,002h,070h,000h,038h,000h,000h,000h,0d0h	; 53b4  ..p.8....

; ----------------------------------------------------------------------
; DATOS lo_que_contestara_el_ordenador: Lo que contestara el ordenador
;   0x53bd..0x53be  (1 bytes)
DATA_lo_que_contestara_el_ordenador:
	defb 000h	; 53bd

; ----------------------------------------------------------------------
; DATOS la_casilla_del_suceso_en_la_lista: La casilla del suceso en la lista
;   0x53be..0x53c0  (2 bytes)
DATA_la_casilla_del_suceso_en_la_lista:
	defb 000h,000h	; 53be

; ----------------------------------------------------------------------
; DATOS los_sectores_de_cada_lamina: Los sectores de cada lamina
;   0x53c0..0x53ed  (45 bytes)
DATA_los_sectores_de_cada_lamina:
	defb 080h,000h,01dh,09dh,000h,01dh,0c8h,000h,01ah,073h,001h,020h,093h,001h,00ah,09dh	; 53c0  .........s. ....
	defb 001h,01fh,0bdh,001h,015h,0d2h,001h,011h,0e3h,001h,01dh,000h,002h,01fh,01fh,002h	; 53d0  ................
	defb 01dh,03ch,002h,019h,055h,002h,01ah,06fh,002h,012h,081h,002h,013h	; 53e0  .<..U..o.....

; ----------------------------------------------------------------------
; DATOS que_pasa_en_cada_casilla: Que pasa en cada casilla
;   0x53ed..0x53ff  (18 bytes)
DATA_que_pasa_en_cada_casilla:
	defb 006h,053h,04dh,071h,006h,00eh,005h,083h,003h,034h,003h,092h,001h,00dh,001h,00bh	; 53ed  .SMq.....4......
	defb 0a6h,04dh	; 53fd

; ----------------------------------------------------------------------
; DATOS las_casillas_de_rio: Las casillas de rio
;   0x53ff..0x5460  (97 bytes)
DATA_las_casillas_de_rio:
	defb 0bch,006h,036h,006h,0b9h,005h,0cdh,005h,012h,004h,03bh,003h,0d5h,002h,0d8h,001h	; 53ff  ..6.......;.....
	defb 095h,001h,0c8h,000h,004h,001h,003h,002h,04eh,067h,005h,0d1h,004h,046h,002h,003h	; 540f  ........Ng...F..
	defb 01bh,04eh,06ch,003h,005h,003h,08eh,001h,006h,041h,04eh,0f8h,005h,0a6h,006h,005h	; 541f  .Nl......AN.....
	defb 004h,017h,004h,0c4h,001h,0d2h,000h,004h,059h,04eh,01bh,007h,0cfh,005h,03ah,005h	; 542f  ........YN....:.
	defb 0c7h,001h,006h,0b9h,04eh,07ch,006h,0cbh,005h,014h,004h,039h,003h,0d7h,002h,0d6h	; 543f  ....N|.....9....
	defb 001h,005h,01dh,04fh,099h,007h,08bh,006h,0c3h,003h,07bh,002h,0bah,000h,002h,04fh	; 544f  ...O......{....O
	defb 04fh	; 545f

; ----------------------------------------------------------------------
; DATOS las_casillas_de_nieve: Las casillas de nieve
;   0x5460..0x5465  (5 bytes)
DATA_las_casillas_de_nieve:
	defb 074h,004h,0a5h,002h,000h	; 5460

; ----------------------------------------------------------------------
; DATOS las_casillas_de_los_jefes: Las casillas de los jefes
;   0x5465..0x5492  (45 bytes)
DATA_las_casillas_de_los_jefes:
	defb 001h,005h,050h,007h,007h,001h,023h,050h,0d0h,006h,001h,05eh,050h,0aah,003h,001h	; 5465  ..P...#P...^P...
	defb 088h,050h,08dh,002h,001h,0eeh,050h,07ah,001h,001h,035h,051h,0bch,005h,001h,084h	; 5475  .P....Pz..5Q....
	defb 051h,0c4h,000h,000h,044h,041h,054h,041h,020h,045h,04eh,044h,021h	; 5485  Q...DATA END!

; ======================================================================
; CODIGO 0x5492..0x5c1a  (1928 bytes)
; ======================================================================


combate:		; A = contra quien
	dec a			;5492
	ld (065a5h),a		;5493   ; que enemigo es
	ld e,a			;5496   ; donde esta su dibujo
	ld hl,06631h		;5497   ; el dibujo de cada enemigo: lamina y sitio
	call byte_de_la_tabla		;549a
	or a			;549d
	jr z,L_54B2		;549e
	ld e,a			;54a0   ; los cuatro bits de abajo: el sitio
	and 00fh		;54a1
	set 4,a		;54a3   ; bit 4: es un enemigo
	ld c,a			;54a5
	ld a,e			;54a6   ; los de arriba: la lamina
	and 0f0h		;54a7
	rrca			;54a9
	rrca			;54aa
	rrca			;54ab
	rrca			;54ac
	ld b,000h		;54ad
	call pon_la_escena		;54af
L_54B2:
	xor a			;54b2   ; los textos comunes
	call pon_los_textos		;54b3
	call trae_al_enemigo		;54b6   ; sus numeros
	ld a,(0d0c5h)		;54b9   ; su DF
	ld (0656eh),a		;54bc   ; la DF de ahora: una tactica la sube solo para este combate
	call 00f87h		;54bf   ; calla
	ld a,006h		;54c2   ; musica del ultimo combate
	ld hl,0656bh		;54c4   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 6,(hl)		;54c7   ; el ultimo combate
	jr nz,L_54D3		;54c9
	ld a,004h		;54cb   ; musica de combate
	bit 0,(hl)		;54cd   ; contra un jefe
	jr z,L_54D3		;54cf
	ld a,005h		;54d1   ; musica de jefe
L_54D3:
	call 0c872h		;54d3   ; toca lo que diga A y, si es musica, la apunta
	ld bc,(0d0c1h)		;54d6   ; que heroe es
	ld a,001h		;54da   ; cara de combate
	call pinta_la_cara		;54dc
	call 0c80fh		;54df   ; limpia el cuadro de texto
	ld hl,06625h		;54e2   ; «Aparece n1»
	call 0c851h		;54e5   ; escribe el texto de HL en el cuadro
	call 0c86fh		;54e8   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;54eb   ; limpia el cuadro de texto
	ld a,001h		;54ee
	ld (0656dh),a		;54f0   ; a quien le toca pegar: 0 el jugador
	ld hl,0656bh		;54f3   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 7,(hl)		;54f6   ; dentro de un combate
siguiente_golpe:
	ld hl,0656bh		;54f8   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	res 1,(hl)		;54fb   ; vuelve a contar la DF del enemigo
	ld a,(0656dh)		;54fd   ; a quien le toca pegar: 0 el jugador
	xor 001h		;5500   ; uno cada vez
	ld (0656dh),a		;5502   ; a quien le toca pegar: 0 el jugador
	jp nz,golpe_del_enemigo		;5505
tu_golpe:
	ld a,024h		;5508   ; texto 24: Luchar / Táctica / Objeto / Huir
	call dice		;550a   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,065dch		;550d   ; donde va la flecha de cada orden
	ld a,020h		;5510
	call abre_el_menu		;5512
elige_la_orden:
	call 0c86ch		;5515   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_5524		;5518
	call piensa_en_el_combate		;551a   ; que piense el ordenador
	ld a,014h		;551d   ; ruido de aceptar
	call 0c872h		;551f   ; toca lo que diga A y, si es musica, la apunta
	jr ha_elegido		;5522
L_5524:
	call mueve_y_mira		;5524
	ld a,(065d6h)		;5527   ; 1: se ha dejado el menu
	or a			;552a
	jr nz,elige_la_orden		;552b
ha_elegido:
	call 0c80fh		;552d   ; limpia el cuadro de texto
	ld a,(065d5h)		;5530   ; la opcion senalada
	ld de,0656fh		;5533   ; que hace cada orden del combate
las_ordenes_del_combate:
	call 0c866h		;5536   ; HL = la entrada A de la lista de direcciones DE
	jp (hl)			;5539   ; salta ahi
orden_luchar:
	ld a,026h		;553a   ; texto 26: ¡[héroe] ataca!
	call dice		;553c   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;553f   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,(0d0deh)		;5542   ; los dados del ataque
	ld de,(0d0dfh)		;5545   ; los puntos fijos de su ataque
	call escribe_los_dados		;5549   ; «nD+n =»
	ld a,(0d0dfh)		;554c   ; los puntos fijos de su ataque
	ld (065b6h),a		;554f   ; los puntos fijos
	ld a,(0d0deh)		;5552   ; los dados de su ataque
golpe_al_enemigo:
	call echa_y_suma		;5555   ; los dados, mas los puntos fijos
	ld a,(06621h)		;5558   ; su DF
	ld hl,0656bh		;555b   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 1,(hl)		;555e   ; bit 1: las tacticas no miran la DF
	jr z,L_5563		;5560
	xor a			;5562   ; sin DF
L_5563:
	ld l,a			;5563
	ld (065a6h),a		;5564   ; la DF que queda por quitar
	call numero_corto		;5567
	ld a,027h		;556a   ; texto 27: DF de [rival] = [n]
	ld de,09048h		;556c
	call dice_en		;556f
quita_lo_que_toque:
	call 0c86fh		;5572   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;5575   ; las seis fichas de los dados, a cero
	xor a			;5578
	ld (065a7h),a		;5579   ; los hombres que ha quitado
	call quita_de_uno_en_uno		;557c   ; primero la DF y luego los hombres
	call 0c80fh		;557f   ; limpia el cuadro de texto
cuantos:		; le quedan al enemigo
	ld a,(0661eh)		;5582   ; los hombres del enemigo
	or a			;5585
	jr z,has_ganado		;5586
	jp siguiente_golpe		;5588
has_ganado:
	ld hl,0656bh		;558b   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 1,(hl)		;558e   ; sin contar la DF
	ld hl,(06622h)		;5590   ; el dinero que da
	call numero		;5593   ; el dinero, sin ceros delante
	ld hl,047c4h		;5596   ; las cuatro ultimas cifras
	ld (0cfbfh),hl		;5599   ; las cifras del numero
	ld a,02ch		;559c   ; texto 2C: ¡[rival] ha caído! Consigues [n] monedas
	call dice		;559e   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;55a1   ; calla
	ld a,018h		;55a4   ; musica de victoria
	call 0c872h		;55a6   ; toca lo que diga A y, si es musica, la apunta
	ld bc,(0d0c1h)		;55a9   ; que heroe es
	ld a,002h		;55ad   ; cara contenta
	call pinta_la_cara		;55af   ; cara contenta
	ld hl,0d0ebh		;55b2   ; los combates que lleva ganados
	inc (hl)			;55b5
	ld a,(hl)			;55b6
	cp 003h		;55b7   ; cada tres, un punto mas en una cualidad
	jr nz,L_55C0		;55b9
	ld (hl),000h		;55bb
	call sube_una_cualquiera		;55bd   ; virtud, inteligencia o fuerza
L_55C0:
	ld hl,047c6h		;55c0   ; las dos ultimas cifras
	ld (0cfbfh),hl		;55c3   ; las cifras del numero
	ld hl,(06622h)		;55c6   ; el dinero que da
	ld de,(0d0cah)		;55c9   ; su dinero
	add hl,de			;55cd
	ex de,hl			;55ce   ; nunca mas de 9999
	ld hl,02706h		;55cf
	xor a			;55d2
	sbc hl,de		;55d3
	jr nc,L_55DA		;55d5
	ld de,02706h		;55d7
L_55DA:
	ld (0d0cah),de		;55da   ; su dinero
	call pon_el_dinero		;55de
cierra_el_combate:
	ld hl,065c6h		;55e1   ; la orden que borra la ventana de la derecha
	call 0c806h		;55e4   ; da al VDP la orden de 15 bytes de HL
	call espera_un_poco		;55e7
	call 0c86fh		;55ea   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(0656eh)		;55ed   ; la DF, como estaba
	ld (0d0c5h),a		;55f0   ; su DF
	call pon_la_df		;55f3
	xor a			;55f6
	ld (04630h),a		;55f7   ; lo que ha salido, o los pasos que quedan
	jp 0c80fh		;55fa   ; limpia el cuadro de texto
echa_y_suma:		; Los dados, mas los puntos fijos
	call echa_los_dados		;55fd
	call espera_los_dados		;5600   ; hasta que se paren todos
	call suma_los_dados		;5603
	ld hl,065b6h		;5606   ; lo que se suma aparte
	add a,(hl)			;5609
	ld (04630h),a		;560a   ; lo que ha salido, o los pasos que quedan
	ld l,a			;560d
	call numero_corto		;560e
	ld hl,047c6h		;5611   ; las dos ultimas cifras
	ld de,08870h		;5614
	jp 0c854h		;5617   ; escribe el texto de HL en la columna E y la linea D
quita_de_uno_en_uno:		; Primero la DF y luego los hombres
	call 0c86ch		;561a   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_5625		;561d
	ld a,(0cf55h)		;561f   ; 1: sin animaciones (F2)
	or a			;5622
	jr nz,L_562F		;5623
L_5625:
	ld a,0fdh		;5625   ; tres cuadros por punto
	call 0c839h		;5627   ; espera: A vale 256 menos los cuadros
	ld a,011h		;562a   ; un ruido por punto
	call 0c872h		;562c   ; toca lo que diga A y, si es musica, la apunta
L_562F:
	ld hl,04630h		;562f   ; lo que ha salido, o los pasos que quedan
	ld a,(hl)			;5632
	or a			;5633
	jr z,dice_lo_que_quito		;5634
	dec (hl)			;5636   ; un punto menos de golpe
	ld l,(hl)			;5637
	ld de,08870h		;5638
	call pon_dos_cifras		;563b
	ld hl,065a6h		;563e   ; la DF que queda por quitar
	ld a,(hl)			;5641
	or a			;5642
	jr z,quita_un_hombre		;5643
	dec (hl)			;5645   ; la DF para uno
	ld l,(hl)			;5646
	ld de,(0cfabh)		;5647   ; la columna donde se ha escrito el numero
	ld d,090h		;564b
	call pon_dos_cifras		;564d
	jr quita_de_uno_en_uno		;5650
quita_un_hombre:
	ld hl,0661eh		;5652   ; los hombres del enemigo
	ld de,070e0h		;5655
	ld a,(0656dh)		;5658   ; a quien le toca
	or a			;565b
	jr z,L_5664		;565c
al_jugador:
	ld hl,0d0c2h		;565e   ; sus hombres
	ld de,05828h		;5661
L_5664:
	ld a,(hl)			;5664
	or a			;5665
	jr z,dice_lo_que_quito		;5666
cuenta_los_que_caen:
	dec (hl)			;5668
	ld l,(hl)			;5669
	call pon_tres_cifras		;566a
	ld hl,065a7h		;566d   ; los hombres que ha quitado
	inc (hl)			;5670
	jr quita_de_uno_en_uno		;5671
dice_lo_que_quito:
	ld hl,(065a7h)		;5673   ; los hombres que ha quitado
	ld a,l			;5676
	or a			;5677
	jr z,no_le_dio		;5678
	call numero_corto		;567a
	ld b,029h		;567d
	ld a,(0656dh)		;567f   ; a quien le toca pegar: 0 el jugador
	or a			;5682
	jr z,L_5687		;5683
	ld b,02ah		;5685
L_5687:
	ld a,b			;5687
	ld de,09848h		;5688
	call dice_en		;568b
	jp 0c86fh		;568e   ; los 30 cuadros que el ordenador espera antes de contestar
no_le_dio:
	ld b,02bh		;5691
	jr L_5687		;5693
orden_tacticas:
	call 0c80fh		;5695   ; limpia el cuadro de texto
	ld a,(0656bh)		;5698   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;569b
	jp z,tacticas_del_mapa		;569c   ; dentro del combate hay siete
	ld a,025h		;569f   ; texto 25: Viento Divino / Fuego / Dragón de Agua / Minas / Rito de las Siete...
	call dice		;56a1   ; escribe en el cuadro el texto A de la lista de A800
	ld a,0ffh		;56a4   ; ninguna elegida todavia
	ld (06577h),a		;56a6   ; la tactica elegida
	ld de,098d0h		;56a9
	ld hl,065ach		;56ac   ; «MP:»
	call 0c854h		;56af   ; escribe el texto de HL en la columna E y la linea D
	ld a,006h		;56b2   ; con seis filas
	ld (065e7h),a		;56b4   ; cuantas tacticas
	ld hl,065e6h		;56b7   ; menu de las tacticas
	ld a,020h		;56ba
	call abre_el_menu		;56bc
	call 0c86ch		;56bf   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp nc,elige_tactica		;56c2   ; el ordenador elige la suya
	jp elige_su_tactica		;56c5
tacticas_del_mapa:		; Fuera del combate solo hay dos
	ld hl,06589h		;56c8   ; las dos tacticas del mapa
	call 0c851h		;56cb   ; escribe el texto de HL en el cuadro
	ld de,098d0h		;56ce
	ld hl,065ach		;56d1   ; «MP:»
	call 0c854h		;56d4   ; escribe el texto de HL en la columna E y la linea D
	ld l,00fh		;56d7   ; la primera cuesta 15
	ld de,098e8h		;56d9
	call pon_dos_cifras		;56dc
	ld a,001h		;56df
	ld (065e7h),a		;56e1   ; cuantas tacticas
	ld hl,065e6h		;56e4   ; menu de las tacticas
	ld a,020h		;56e7
	call abre_el_menu		;56e9
	call 0c86ch		;56ec   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_tactica_del_mapa		;56ef
	call 0c86fh		;56f1   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(0656ch)		;56f4   ; lo que quiere hacer el ordenador
	bit 0,a		;56f7   ; con pocos hombres, la que cura
	jr z,la_da_por_buena		;56f9
	ld a,001h		;56fb
	call pon_la_flecha_en		;56fd
	call 0c86fh		;5700   ; los 30 cuadros que el ordenador espera antes de contestar
la_da_por_buena:
	ld a,014h		;5703   ; ruido de aceptar
	call 0c872h		;5705   ; toca lo que diga A y, si es musica, la apunta
	jr gasta_los_mp		;5708
elige_tactica_del_mapa:
	call espera_un_cuadro		;570a
	call mueve_la_flecha		;570d
	call pon_el_precio		;5710
	ld a,(0cf49h)		;5713   ; lo que se acaba de apretar
	bit 5,a		;5716   ; SHIFT: fuera
	jp nz,deja_el_menu_de_ordenes		;5718
	bit 4,a		;571b   ; la barra
	jr nz,gasta_los_mp		;571d
	jr elige_tactica_del_mapa		;571f
gasta_los_mp:
	ld de,(065d5h)		;5721   ; la opcion senalada
	ld hl,06587h		;5725   ; los MP de las dos tacticas del mapa
	call byte_de_la_tabla		;5728   ; lo que cuesta
	ld c,a			;572b
	ld a,(0d0c3h)		;572c   ; sus MP
	sub c			;572f
	jr nc,L_5739		;5730
	ld a,015h		;5732   ; no llega
	call 0c872h		;5734   ; toca lo que diga A y, si es musica, la apunta
	jr elige_tactica_del_mapa		;5737
L_5739:
	ld (0d0c3h),a		;5739   ; sus MP
	ld a,014h		;573c   ; ruido de aceptar
	call 0c872h		;573e   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_mp		;5741
los:		; nombres de las dos
	ld hl,0659eh		;5744   ; «Tactica del Atajo»
	ld a,(065d5h)		;5747   ; la opcion senalada
	or a			;574a
	jr z,L_5750		;574b
	ld hl,06595h		;574d   ; «Tactica de los Siete Astros»
L_5750:
	ld (0cfa7h),hl		;5750   ; el nombre de la tactica
	call 0c80fh		;5753   ; limpia el cuadro de texto
	ld a,02dh		;5756   ; texto 2D: ¡¡[táctica]!!
	call dice		;5758   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;575b   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(065d5h)		;575e   ; la opcion senalada
	or a			;5761
	jp nz,cura_50		;5762
atajo:		; La primera del mapa: un dado que vale el doble
	call 0c80fh		;5765   ; limpia el cuadro de texto
	ld a,001h		;5768   ; 1 dado
	call echa_los_dados		;576a
	call espera_los_dados		;576d   ; hasta que se paren todos
	call suma_los_dados		;5770
	ld a,(04630h)		;5773   ; lo que salga, por dos
	add a,a			;5776
	ld (04630h),a		;5777   ; lo que ha salido, o los pasos que quedan
	jp anda_lo_que_salga		;577a
elige_tactica:
	call espera_un_cuadro		;577d
	call mueve_la_flecha		;5780
	call pon_el_precio		;5783
	ld a,(0cf49h)		;5786   ; lo que se acaba de apretar
	bit 4,a		;5789   ; la barra
	jr nz,lanza_la_tactica		;578b
	bit 5,a		;578d   ; SHIFT
	jr nz,deja_las_tacticas		;578f
	jr elige_tactica		;5791
deja_las_tacticas:
	ld a,015h		;5793   ; ruido de no
	call 0c872h		;5795   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;5798   ; limpia el cuadro de texto
	jp tu_golpe		;579b
lanza_la_tactica:
	ld de,(06577h)		;579e   ; la tactica elegida
	ld hl,06578h		;57a2   ; los MP que cuesta cada tactica
	call byte_de_la_tabla		;57a5   ; lo que cuesta cada una
	ld e,a			;57a8
	ld a,(0d0c3h)		;57a9   ; sus MP
	sub e			;57ac
	jr nc,L_57B6		;57ad
	ld a,015h		;57af   ; no le llega
	call 0c872h		;57b1   ; toca lo que diga A y, si es musica, la apunta
	jr elige_tactica		;57b4
L_57B6:
	ld (0d0c3h),a		;57b6   ; sus MP
	ld a,014h		;57b9   ; ruido de aceptar
	call 0c872h		;57bb   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_mp		;57be
	call 0c80fh		;57c1   ; limpia el cuadro de texto
	ld de,(0a802h)		;57c4   ; la lista de las tacticas
	ld a,(06577h)		;57c8   ; la tactica elegida
	call 0c866h		;57cb   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfa7h),hl		;57ce   ; el nombre de la tactica
	ld a,02dh		;57d1   ; texto 2D: ¡¡[táctica]!!
	call dice		;57d3   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(06577h)		;57d6   ; la tactica elegida
	cp 004h		;57d9   ; la quinta cura
	jp z,cura_50		;57db
	cp 006h		;57de   ; la septima sube la DF
	jp z,sube_la_df		;57e0   ; solo hasta que acabe el combate
	ld de,(06577h)		;57e3   ; la tactica elegida
	ld hl,0657fh		;57e7   ; cuantos dados tira cada una
	call byte_de_la_tabla		;57ea
	push af			;57ed
	ld l,a			;57ee
	ld e,000h		;57ef
	call escribe_los_dados		;57f1   ; «nD+n =»
	xor a			;57f4
	ld (065b6h),a		;57f5   ; los puntos fijos
	ld hl,0656bh		;57f8   ; bit 1: no cuenta la DF
	set 1,(hl)		;57fb   ; sin contar la DF
	pop af			;57fd
	jp golpe_al_enemigo		;57fe
cura_50:
	ld b,032h		;5801   ; cincuenta hombres
	call suma_hombres		;5803
	jr c,no_hace_falta		;5806
	ld (0d0c2h),a		;5808   ; sus hombres
	ld l,b			;580b
	call numero_corto		;580c
dice_cuantos_se_curan:
	ld a,02eh		;580f   ; texto 2E: ¡Se recuperan [n] soldados!
	ld de,08848h		;5811
	call dice_en		;5814
	call pon_los_hombres		;5817
acaba_la_orden:
	call 0c86fh		;581a   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;581d   ; limpia el cuadro de texto
	call borra_los_dados		;5820   ; las seis fichas de los dados, a cero
	call espera_un_cuadro		;5823
	ld a,(0656bh)		;5826   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5829   ; bit 7: dentro de un combate
	jp nz,siguiente_golpe		;582b
	ld hl,065c6h		;582e   ; la orden que borra la ventana de la derecha
	call 0c806h		;5831   ; da al VDP la orden de 15 bytes de HL
	jp acaba_el_turno		;5834
no_hace_falta:
	ld a,033h		;5837   ; texto 33: Pero no pasa nada.
	ld de,08848h		;5839
	call dice_en		;583c
	ld a,(0656bh)		;583f   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5842   ; dentro de un combate
	jr nz,acaba_la_orden		;5844
	call 0c86fh		;5846   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5849   ; limpia el cuadro de texto
	jp pide_el_dado		;584c
suma_hombres:		; B = cuantos. Con acarreo si ya estaban todos
	ld a,(0d0c2h)		;584f   ; sus hombres
	ld hl,0d0dch		;5852   ; los que caben
	cp (hl)			;5855
	jr z,L_5867		;5856
	add a,b			;5858
	jr c,L_585E		;5859
	cp (hl)			;585b
	jr c,L_5864		;585c
L_585E:
	sub b			;585e   ; no mas de los que caben
	ld b,a			;585f
	ld a,(hl)			;5860
	sub b			;5861   ; los que faltaban
	ld b,a			;5862
	ld a,(hl)			;5863
L_5864:
	scf			;5864
	ccf			;5865
	ret			;5866
L_5867:
	scf			;5867
	ret			;5868
sube_la_df:		; Solo hasta que acabe el combate
	ld hl,0d0c5h		;5869   ; su DF
	ld a,(hl)			;586c
	cp 0ffh		;586d
	jr z,acaba_la_orden		;586f
	inc (hl)			;5871
	call pon_la_df		;5872
	jr acaba_la_orden		;5875
pon_el_precio:
	ld hl,06577h		;5877   ; la tactica elegida
	ld a,(0656bh)		;587a   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;587d
	jr nz,L_5883		;587e
	ld hl,06586h		;5880   ; las dos del mapa
L_5883:
	ld a,(065d5h)		;5883   ; la opcion senalada
	cp (hl)			;5886
	ret z			;5887
	ld (hl),a			;5888
	ld e,a			;5889
	inc hl			;588a
	call byte_de_la_tabla		;588b
	ld l,a			;588e
	ld de,098e8h		;588f
	jp pon_dos_cifras		;5892
orden_huir:
	ld a,030h		;5895   ; texto 30: ¡[héroe] huye!
	call dice		;5897   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;589a   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(0656bh)		;589d   ; contra un jefe no se puede
	bit 0,a		;58a0   ; contra un jefe
	jr nz,no_se_puede_huir		;58a2
	call 0c84eh		;58a4   ; un numero al azar de 0 a 255, en A
	and 0ffh		;58a7
	srl a		;58a9   ; al azar, de 0 a 127
	ld hl,(0661fh)		;58ab   ; su ataque: dados y puntos
	cp l			;58ae   ; tiene que ser mas que el ataque del enemigo
	jp nc,pierde_una_cualidad		;58af   ; al huir y al caer
no_se_puede_huir:
	ld a,031h		;58b2   ; texto 31: ¡Pero [rival] le corta el paso!
	ld de,08848h		;58b4
	call dice_en		;58b7
	jp acaba_la_orden		;58ba
pierde_una_cualidad:		; Al huir y al caer: una de las tres, un punto menos
	ld hl,0656bh		;58bd   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 2,(hl)		;58c0   ; ha perdido
	call 0c84eh		;58c2   ; un numero al azar de 0 a 255, en A
L_58C5:
	sub 003h		;58c5   ; virtud, inteligencia o fuerza
	jr nc,L_58C5		;58c7
	add a,009h		;58c9
	ld e,a			;58cb
	ld d,000h		;58cc
	ld hl,0d0c0h		;58ce   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;58d1
	ld a,(hl)			;58d2
	or a			;58d3
	jr z,L_58D7		;58d4
	dec (hl)			;58d6
L_58D7:
	jp cierra_el_combate		;58d7
mueve_y_mira:
	call espera_un_cuadro		;58da
	call mueve_la_flecha		;58dd
	ld a,(0cf49h)		;58e0   ; la barra
	bit 4,a		;58e3   ; la barra
	jr nz,elige_esta		;58e5
	bit 5,a		;58e7   ; SHIFT
	jr nz,deja_el_menu		;58e9
	jr mueve_y_mira		;58eb
deja_el_menu:
	ld a,001h		;58ed
	ld (065d6h),a		;58ef   ; 1: se ha dejado el menu
	ld a,015h		;58f2   ; ruido de no
	jp 0c872h		;58f4   ; toca lo que diga A y, si es musica, la apunta
elige_esta:
	xor a			;58f7
	ld (065d6h),a		;58f8   ; 1: se ha dejado el menu
	ld a,014h		;58fb   ; ruido de aceptar
	jp 0c872h		;58fd   ; toca lo que diga A y, si es musica, la apunta
mueve_la_flecha:
	ld a,(0cf49h)		;5900   ; lo que se acaba de apretar
	bit 0,a		;5903   ; arriba
	jr nz,L_5914		;5905
	bit 1,a		;5907   ; abajo
	jr nz,L_591E		;5909
	bit 2,a		;590b   ; izquierda: la opcion de antes
	jr nz,L_592C		;590d
	bit 3,a		;590f   ; derecha: la siguiente
	jr nz,L_5934		;5911
	ret			;5913
L_5914:
	ld a,(065d5h)		;5914   ; la fila de arriba
	ld hl,(065d8h)		;5917   ; las opciones del menu
	sub (hl)			;591a
	jr nc,pon_la_flecha_en		;591b
	ret			;591d
L_591E:
	ld a,(065d5h)		;591e   ; la fila de abajo
	ld hl,(065d8h)		;5921   ; las opciones del menu
	add a,(hl)			;5924
	inc hl			;5925
	cp (hl)			;5926
	jr c,pon_la_flecha_en		;5927
	ld a,(hl)			;5929   ; no pasa de la ultima
	jr pon_la_flecha_en		;592a
L_592C:
	ld a,(065d5h)		;592c   ; la opcion senalada
	sub 001h		;592f
	jr nc,pon_la_flecha_en		;5931
	ret			;5933
L_5934:
	ld a,(065d5h)		;5934   ; la opcion senalada
	add a,001h		;5937
	ld hl,(065d8h)		;5939   ; las opciones del menu
	inc hl			;593c
	cp (hl)			;593d
	jr c,pon_la_flecha_en		;593e
	ld a,(hl)			;5940
pon_la_flecha_en:		; A = la opcion
	ld hl,065d5h		;5941   ; la opcion senalada
	cp (hl)			;5944
	jr z,L_594D		;5945
	ld (hl),a			;5947
	ld a,013h		;5948   ; ruido de mover la flecha
	call 0c872h		;594a   ; toca lo que diga A y, si es musica, la apunta
L_594D:
	call borra_la_flecha		;594d
	ld a,(065d5h)		;5950   ; la opcion senalada
	ld de,(065dah)		;5953   ; donde va la flecha en cada opcion
	call 0c866h		;5957   ; HL = la entrada A de la lista de direcciones DE
	ld a,l			;595a
	ld (065bbh),a		;595b   ; la columna de la flecha
	ld a,h			;595e
	ld (065bdh),a		;595f   ; la linea de la flecha
	ld a,0d0h		;5962
	jr pinta_la_flecha		;5964
borra_la_flecha:
	ld a,0c0h		;5966
pinta_la_flecha:
	ld (065c5h),a		;5968   ; si se pinta o se borra
	ld hl,065b7h		;596b   ; la orden que pinta la flecha
	jp 0c806h		;596e   ; da al VDP la orden de 15 bytes de HL
abre_el_menu:		; HL = de cuanto en cuanto salta, cuantas opciones y donde va la flecha en cada una
	ld (065b7h),a		;5971   ; la orden que pinta la flecha
	ld (065d8h),hl		;5974   ; las opciones del menu
	inc hl			;5977
	inc hl			;5978
	ld (065dah),hl		;5979   ; donde va la flecha en cada opcion
	ld a,(hl)			;597c
	ld (065bbh),a		;597d   ; la columna de la flecha
	inc hl			;5980
	ld a,(hl)			;5981
	ld (065bdh),a		;5982   ; la linea de la flecha
	ld hl,00000h		;5985
	ld (065d5h),hl		;5988   ; la opcion senalada
	ret			;598b
trae_al_enemigo:
	ld a,(065a5h)		;598c   ; que enemigo es
	ld de,(0a806h)		;598f   ; su nombre
	call 0c866h		;5993   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;5996   ; el nombre del otro
	ld a,(065a5h)		;5999   ; que enemigo es
	ld l,007h		;599c   ; siete bytes cada uno
	call 0c84bh		;599e   ; A por L, en DE
	ld hl,(0a808h)		;59a1   ; los numeros de los enemigos
	add hl,de			;59a4
	ld de,0661eh		;59a5   ; los hombres del enemigo
	ld bc,00007h		;59a8
	ldir		;59ab   ; 7 bytes
	ld de,068c0h		;59ad
	ld hl,(0cfbbh)		;59b0   ; el nombre del otro
	call 0c854h		;59b3   ; escribe el texto de HL en la columna E y la linea D
	ld de,070c0h		;59b6
	ld hl,065a8h		;59b9   ; su nombre, a la derecha
	call 0c854h		;59bc   ; escribe el texto de HL en la columna E y la linea D
	ld de,070e0h		;59bf
	ld hl,(0661eh)		;59c2   ; los hombres del enemigo
	jp pon_tres_cifras		;59c5
escribe_los_dados:		; «nD+n =»
	push de			;59c8
	call numero_corto		;59c9
	ld a,(047c7h)		;59cc   ; la ultima cifra
	ld (065b0h),a		;59cf   ; «nD+n =»
	pop hl			;59d2
	call numero_corto		;59d3
	ld a,(047c7h)		;59d6   ; la ultima cifra
	ld (065b3h),a		;59d9   ; los puntos fijos, en letras
	ld hl,065b0h		;59dc   ; «nD+n =»
	ld de,08848h		;59df
	jp 0c854h		;59e2   ; escribe el texto de HL en la columna E y la linea D
piensa_en_el_combate:
	call 0c86fh		;59e5   ; los 30 cuadros que el ordenador espera antes de contestar
	xor a			;59e8
	ld (0656ch),a		;59e9   ; lo que quiere hacer el ordenador
	ld a,(0d0deh)		;59ec   ; los dados de su ataque
	ld l,003h		;59ef   ; el minimo que quita: un dado por tres
	call 0c84bh		;59f1   ; A por L, en DE
	ld a,(0d0dfh)		;59f4   ; los puntos fijos de su ataque
	add a,e			;59f7
	ld e,a			;59f8
	ld a,(0661eh)		;59f9   ; si con eso cae, que pegue
	cp e			;59fc
	ret z			;59fd
	ret c			;59fe
	ld hl,(0d0dch)		;59ff   ; los hombres que puede llevar
	srl l		;5a02
	srl l		;5a04   ; la cuarta parte de sus hombres
	ld a,(0d0c2h)		;5a06   ; sus hombres
	cp l			;5a09
	jr c,se_cura_en_el_combate		;5a0a
	jr z,se_cura_en_el_combate		;5a0c
	srl e		;5a0e
	ld a,(06621h)		;5a10   ; su DF
	cp e			;5a13
	jr c,L_5A20		;5a14
	call 0c84eh		;5a16   ; un numero al azar de 0 a 255, en A
	and 07fh		;5a19   ; a veces, una tactica
	cp 03fh		;5a1b
	ret nc			;5a1d
	jr L_5A2A		;5a1e
L_5A20:
	call 0c84eh		;5a20   ; un numero al azar de 0 a 255, en A
	and 07fh		;5a23
	cp 018h		;5a25
	ret nc			;5a27
	jr L_5A2A		;5a28
L_5A2A:
	ld a,(0d0c3h)		;5a2a   ; sus MP
	cp 008h		;5a2d
	ret c			;5a2f
	ld a,001h		;5a30
	jp elige_por_el		;5a32
se_cura_en_el_combate:
	ld hl,0656ch		;5a35   ; lo que quiere hacer el ordenador
	set 0,(hl)		;5a38   ; que se cure con un objeto
	ld hl,0d0d2h		;5a3a   ; sus siete objetos
	ld b,007h		;5a3d
	ld c,001h		;5a3f
L_5A41:
	ld a,(hl)			;5a41   ; un hechizo o una pildora
	or a			;5a42
	jr z,L_5A49		;5a43
	cp 004h		;5a45
	jr c,abre_los_objetos		;5a47
L_5A49:
	inc hl			;5a49   ; el hueco siguiente
	inc c			;5a4a
	djnz L_5A41		;5a4b
	ld a,(0d0c3h)		;5a4d   ; sus MP
	cp 028h		;5a50   ; 40 MP para la que cura; pero solo la usa si tiene 40 justos
	jr z,abre_las_tacticas		;5a52
	ld a,(0656bh)		;5a54   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 0,a		;5a57   ; contra un jefe
	jr z,huye		;5a59
	ld a,(0d0c3h)		;5a5b   ; sus MP
	cp 008h		;5a5e
	ret c			;5a60
	call 0c84eh		;5a61   ; un numero al azar de 0 a 255, en A
	and 07fh		;5a64
	cp 018h		;5a66
	ret nc			;5a68
	xor a			;5a69
	ld (0656ch),a		;5a6a   ; lo que quiere hacer el ordenador
	ld a,001h		;5a6d
	jr elige_por_el		;5a6f
abre_los_objetos:
	ld a,002h		;5a71
	jr elige_por_el		;5a73
abre_las_tacticas:
	ld a,001h		;5a75
	jr elige_por_el		;5a77
huye:
	call 0c84eh		;5a79   ; un numero al azar de 0 a 255, en A
	and 07fh		;5a7c   ; la mitad de las veces, se queda
	cp 03fh		;5a7e
	ret c			;5a80
	ld a,003h		;5a81
	jr elige_por_el		;5a83
elige_por_el:
	call pon_la_flecha_en		;5a85
	jp 0c86fh		;5a88   ; los 30 cuadros que el ordenador espera antes de contestar
elige_su_tactica:
	call pon_el_precio		;5a8b
	call 0c86fh		;5a8e   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(0656ch)		;5a91   ; lo que quiere hacer el ordenador
	bit 0,a		;5a94   ; que se cure con un objeto
	jr nz,la_que_cura		;5a96
L_5A98:
	call 0c84eh		;5a98   ; una de las siete, al azar, menos la que cura
	and 007h		;5a9b
	cp 004h		;5a9d
	jr z,L_5A98		;5a9f
	cp 007h		;5aa1
	jr nz,L_5AA6		;5aa3
	xor a			;5aa5
L_5AA6:
	ld e,a			;5aa6
	ld c,a			;5aa7
	ld hl,06578h		;5aa8   ; los MP que cuesta cada tactica
	call byte_de_la_tabla		;5aab
	ld e,a			;5aae   ; lo que cuesta
	ld a,(0d0c3h)		;5aaf   ; sus MP
	sub e			;5ab2   ; si no le llega, otra
	jr c,L_5A98		;5ab3
esta_misma:
	ld a,c			;5ab5
L_5AB6:
	call pon_la_flecha_en		;5ab6
	call pon_el_precio		;5ab9
	call 0c86fh		;5abc   ; los 30 cuadros que el ordenador espera antes de contestar
	jp lanza_la_tactica		;5abf
la_que_cura:
	ld a,004h		;5ac2
	jr L_5AB6		;5ac4
encuentro:		; Al acabar el turno: una de cada ocho veces, un enemigo
	call 0c84eh		;5ac6   ; un numero al azar de 0 a 255, en A
	cp 020h		;5ac9   ; 32 de 256
	jp nc,quizas_un_general		;5acb
L_5ACE:
	call 0c84eh		;5ace   ; cual de los cinco de la zona
	and 03fh		;5ad1
L_5AD3:
	sub 005h		;5ad3
	jr nc,L_5AD3		;5ad5
	add a,005h		;5ad7
	inc a			;5ad9
	cp 006h		;5ada
	jr nc,L_5ACE		;5adc
	ld c,a			;5ade
	ld b,003h		;5adf
	ld de,00600h		;5ae1   ; cuatro zonas, segun la fila
L_5AE4:
	ld hl,(0d0d9h)		;5ae4   ; en que casilla esta
	xor a			;5ae7
	sbc hl,de		;5ae8
	jr nc,sale_un_enemigo		;5aea
	ex de,hl			;5aec
	ld de,0fe00h		;5aed
	add hl,de			;5af0
	ex de,hl			;5af1
	ld a,c			;5af2   ; 16 filas mas arriba
	add a,005h		;5af3
	ld c,a			;5af5   ; los cinco de la siguiente
	djnz L_5AE4		;5af6
sale_un_enemigo:
	ld a,c			;5af8
	call combate		;5af9
	ret			;5afc
quizas_un_general:
	call 0c84eh		;5afd   ; un numero al azar de 0 a 255, en A
	cp 024h		;5b00   ; 36 de 256
	ret nc			;5b02
	ld bc,00300h		;5b03
	ld de,00600h		;5b06   ; empieza por la zona de abajo
L_5B09:
	ld hl,(0d0d9h)		;5b09   ; en que casilla esta
	xor a			;5b0c
	sbc hl,de		;5b0d
	jr nc,sale_un_general		;5b0f
	ex de,hl			;5b11
	ld de,0fe00h		;5b12
	add hl,de			;5b15
	ex de,hl			;5b16
	inc c			;5b17   ; en la zona del norte llega a 3, y la lista solo tiene tres entradas, de la 0 a la 2
	djnz L_5B09		;5b18
sale_un_general:
	ld a,c			;5b1a
	ld de,05c1ah		;5b1b   ; los que pueden salir en la zona; con el 3 lee dos bytes que no son una direccion, y saca los generales del programa de sonido
	call 0c866h		;5b1e   ; HL = la entrada A de la lista de direcciones DE
	push hl			;5b21
	call 0c84eh		;5b22   ; un numero al azar de 0 a 255, en A
	pop hl			;5b25
	ld c,(hl)			;5b26
	inc hl			;5b27
L_5B28:
	sub c			;5b28   ; uno al azar
	jr nc,L_5B28		;5b29
	add a,c			;5b2b
	ld e,a			;5b2c
	call byte_de_la_tabla		;5b2d
	cp 05dh		;5b30   ; los dos ultimos, Lu Bu y Jiang Wei, no salen asi
	jr c,L_5B36		;5b32
	ld a,001h		;5b34
L_5B36:
	ld hl,0d0f2h		;5b36   ; los que ya estan con alguien
	ld bc,00014h		;5b39
	cpir		;5b3c
	ret z			;5b3e
	ld hl,0d00ch		;5b3f   ; ni los que lleve cualquiera de los cuatro
	ld b,004h		;5b42
mira_los_cinco_de_uno:
	push hl			;5b44
	push bc			;5b45
	ld bc,00005h		;5b46
	cpir		;5b49   ; los cinco de este jugador
	pop bc			;5b4b
	pop hl			;5b4c
	ret z			;5b4d   ; ya lo tiene alguien
	ld de,00030h		;5b4e
	add hl,de			;5b51   ; la ficha siguiente
	djnz mira_los_cinco_de_uno		;5b52
se_presenta:
	dec a			;5b54
	ld (06483h),a		;5b55   ; que general es
	ld a,003h		;5b58   ; la lamina 3
	ld bc,00000h		;5b5a   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;5b5d
	call 0c85ah		;5b60   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c86ch		;5b63   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_5B76		;5b66
	ld a,(0d0e6h)		;5b68   ; cuantos generales tiene
	cp 005h		;5b6b   ; si ya lleva cinco, el ordenador lo deja
	jr nz,L_5B71		;5b6d
	jr L_5B76		;5b6f
L_5B71:
	ld a,001h		;5b71   ; si no, dice que si
	ld (053bdh),a		;5b73   ; lo que contestara el ordenador
L_5B76:
	ld a,01ch		;5b76   ; texto 1C: Tienes delante a alguien que parece un guerrero sin señor. ¿Le saludas?
	call dice		;5b78   ; escribe en el cuadro el texto A de la lista de A800
	call 0c80fh		;5b7b   ; limpia el cuadro de texto
	ld a,(0cfb1h)		;5b7e   ; la respuesta: 0 si, 1 no
	or a			;5b81
	ret nz			;5b82
	call carga_los_generales		;5b83   ; los generales, a 8000
	call lee_al_general		;5b86   ; su nombre, lo que suma y lo que pide
	ld a,01dh		;5b89   ; texto 1D: «¿No sois el señor [héroe]? Me llamo [rival] y vivo por aquí. No...
	call dice		;5b8b   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;5b8e   ; el ordenador solo hace una pausa
	ld de,0d0c6h		;5b91   ; su virtud
	ld hl,0643eh		;5b94   ; los generales de la lista
	ld b,004h		;5b97
mira_lo_que_pide:
	ld a,(hl)			;5b99   ; 0: eso le da igual
	or a			;5b9a
	jr z,L_5BA1		;5b9b
	ld a,(de)			;5b9d
	cp (hl)			;5b9e   ; con cumplir una basta
	jr nc,acepta		;5b9f   ; lo que tiene ese heroe
L_5BA1:
	inc hl			;5ba1
	inc de			;5ba2
	djnz mira_lo_que_pide		;5ba3
	ld a,01fh		;5ba5   ; «debo servir a otro»
	call dice		;5ba7   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;5baa   ; el ordenador solo hace una pausa
acepta:
	ld a,01eh		;5bad   ; texto 1E: «¡Que me toméis a mí, tan torpe como soy...! Yo, [rival], daré la vida...
	call dice		;5baf   ; escribe en el cuadro el texto A de la lista de A800
entra_a_servir:
	ld hl,06483h		;5bb2   ; que general es
	inc (hl)			;5bb5
	ld a,(0d0e6h)		;5bb6   ; cuantos generales tiene
	cp 005h		;5bb9
	jr z,echa_a_uno		;5bbb   ; con cinco hay que echar a uno
	call suma_al_general		;5bbd   ; sus hombres, AT, DF y MP, a los del heroe
	ld hl,0d0e6h		;5bc0   ; cuantos generales tiene
	inc (hl)			;5bc3
	jp espera_la_barra		;5bc4   ; el ordenador solo hace una pausa
echa_a_uno:
	xor a			;5bc7   ; los textos comunes
	call pon_los_textos		;5bc8
	ld a,001h		;5bcb   ; ventana de los generales
	ld (0656bh),a		;5bcd   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call a_quien_echa		;5bd0
	xor a			;5bd3
	ld (0656bh),a		;5bd4   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ret			;5bd7
lee_al_general:		; Su nombre, lo que suma y lo que pide
	ld a,(06483h)		;5bd8   ; que general es
	ld de,(08000h)		;5bdb   ; la lista de los nombres de los generales
	call 0c866h		;5bdf   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;5be2   ; el nombre del otro
	ld (06484h),hl		;5be5   ; su nombre
	ld a,(06483h)		;5be8   ; que general es
	ld l,008h		;5beb   ; ocho bytes cada uno
	call 0c84bh		;5bed   ; A por L, en DE
	ld hl,(08002h)		;5bf0   ; los numeros de los generales
	add hl,de			;5bf3
	ld (06470h),hl		;5bf4   ; los numeros del general
	ld de,00004h		;5bf7   ; los cuatro ultimos: lo que pide
	add hl,de			;5bfa
	ld de,0643eh		;5bfb   ; los generales de la lista
	ld bc,00004h		;5bfe
	ldir		;5c01   ; 4 bytes
	ld hl,(0643fh)		;5c03   ; dos de lo que pide el general
	ld a,l			;5c06
	ld h,l			;5c07
	ld h,a			;5c08
	ld (0643fh),hl		;5c09   ; el orden de los dos del medio va cambiado
	ret			;5c0c
carga_los_generales:
	ld a,001h		;5c0d
	ld (053adh),a		;5c0f   ; que la ciudad ya no esta en 8000
	ld hl,000bah		;5c12   ; sector 0BA
	ld b,004h		;5c15   ; 4 sectores
	jp 0c80ch		;5c17   ; B sectores desde el HL, a 8000

; ----------------------------------------------------------------------
; DATOS los_generales_de_cada_zona: Los generales de cada zona
;   0x5c1a..0x5c63  (73 bytes)
DATA_los_generales_de_cada_zona:
	defb 020h,05ch,036h,05ch,057h,05ch,014h,001h,002h,003h,004h,005h,006h,009h,00ah,00bh	; 5c1a   \6\W\..........
	defb 00dh,00fh,010h,011h,013h,014h,015h,019h,01ah,01bh,01ch,01dh,01fh,01fh,021h,023h	; 5c2a  ..............!#
	defb 024h,026h,027h,028h,02bh,02dh,02eh,02fh,031h,032h,033h,034h,035h,038h,039h,03ah	; 5c3a  $&'(+-./1234589:
	defb 03bh,03dh,03eh,03fh,040h,041h,044h,045h,047h,04bh,04dh,04eh,04fh,00ah,050h,051h	; 5c4a  ;=>?@ADEGKMNO.PQ
	defb 052h,053h,054h,055h,056h,057h,058h,059h,05ah	; 5c5a  RSTUVWXYZ

; ======================================================================
; CODIGO 0x5c63..0x5f09  (678 bytes)
; ======================================================================


menu_de_ordenes:		; SHIFT: tacticas, objetos, generales y mapa
	call 0c80fh		;5c63   ; limpia el cuadro de texto
	ld a,03dh		;5c66   ; texto 3D: Objeto / Táctica / Ver los vasallos / Ver el mapa
	call dice		;5c68   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,06614h		;5c6b   ; menu de ordenes
	ld a,020h		;5c6e
	call abre_el_menu		;5c70
	call 0c86ch		;5c73   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_en_el_menu		;5c76
	call 0c86fh		;5c78   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;5c7b   ; ruido de aceptar
	call 0c872h		;5c7d   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0656ch)		;5c80   ; lo que quiere hacer el ordenador
	bit 3,a		;5c83   ; que use la tactica que cura
	jp z,orden_objetos		;5c85
	ld a,001h		;5c88   ; la segunda opcion
	call pon_la_flecha_en		;5c8a
	call 0c86fh		;5c8d   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;5c90   ; ruido de aceptar
	call 0c872h		;5c92   ; toca lo que diga A y, si es musica, la apunta
	jp orden_tacticas		;5c95
elige_en_el_menu:
	call mueve_y_mira		;5c98
	ld a,(065d6h)		;5c9b   ; 1: se ha dejado el menu
	or a			;5c9e
	jr nz,deja_el_menu_de_ordenes		;5c9f
	ld a,(065d5h)		;5ca1   ; la opcion senalada
	or a			;5ca4
	jr z,orden_objetos		;5ca5
	cp 001h		;5ca7
	jp z,orden_tacticas		;5ca9
	cp 002h		;5cac
	jp z,orden_generales		;5cae
	jp mira_el_mapa		;5cb1   ; con las flechas se pasea por todo el mapa
deja_el_menu_de_ordenes:
	call 0c80fh		;5cb4   ; limpia el cuadro de texto
	ld a,015h		;5cb7   ; ruido de no
	call 0c872h		;5cb9   ; toca lo que diga A y, si es musica, la apunta
	jp pide_el_dado		;5cbc
orden_objetos:
	ld hl,065f6h		;5cbf   ; menu de los objetos
	ld a,028h		;5cc2
	call abre_el_menu		;5cc4
	call 0c80fh		;5cc7   ; limpia el cuadro de texto
	ld a,0d0h		;5cca
	call pinta_la_flecha		;5ccc
	ld hl,0ff00h		;5ccf
	ld (064a3h),hl		;5cd2   ; ninguno elegido
	call 0c86ch		;5cd5   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_objeto		;5cd8
	jp elige_por_el_el_objeto		;5cda
elige_objeto:
	call espera_un_cuadro		;5cdd
	call mueve_la_flecha		;5ce0
	call nombra_el_objeto		;5ce3
	ld a,(0cf49h)		;5ce6   ; lo que se acaba de apretar
	bit 4,a		;5ce9   ; la barra
	jr nz,usa_el_objeto		;5ceb
	bit 5,a		;5ced   ; SHIFT
	jp nz,deja_los_objetos		;5cef
	jr elige_objeto		;5cf2
usa_el_objeto:
	ld a,(064a3h)		;5cf4   ; que objeto es
	or a			;5cf7
	jr z,L_5D05		;5cf8
	ld hl,0656bh		;5cfa   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,(hl)		;5cfd   ; en combate solo valen los tres primeros
	jr z,L_5D0C		;5cff
	cp 004h		;5d01
	jr c,L_5D0C		;5d03
L_5D05:
	ld a,015h		;5d05   ; ruido de no
	call 0c872h		;5d07   ; toca lo que diga A y, si es musica, la apunta
	jr elige_objeto		;5d0a
L_5D0C:
	cp 004h		;5d0c   ; el cuarto es para guardarlo
	jr z,L_5D05		;5d0e
	cp 008h		;5d10   ; las armas tampoco se usan
	jr nc,L_5D05		;5d12
lo_usa:
	ld a,014h		;5d14   ; ruido de aceptar
	call 0c872h		;5d16   ; toca lo que diga A y, si es musica, la apunta
	call borra_la_flecha		;5d19
	ld hl,06486h		;5d1c   ; la orden que borra la descripcion
	call 0c806h		;5d1f   ; da al VDP la orden de 15 bytes de HL
	ld a,(064a3h)		;5d22   ; que objeto es
	dec a			;5d25
	ld de,(0a804h)		;5d26   ; su nombre
	call 0c866h		;5d2a   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfa5h),hl		;5d2d   ; el nombre del objeto
	ld a,034h		;5d30   ; texto 34: ¡[héroe] usa [objeto]!
	call dice		;5d32   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5d35   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(064a3h)		;5d38   ; que objeto es
	dec a			;5d3b
	ld de,06495h		;5d3c   ; que hace cada objeto
	call 0c866h		;5d3f   ; HL = la entrada A de la lista de direcciones DE
	jp (hl)			;5d42   ; salta ahi
deja_los_objetos:
	call borra_la_flecha		;5d43
L_5D46:
	ld a,015h		;5d46   ; ruido de no
	call 0c872h		;5d48   ; toca lo que diga A y, si es musica, la apunta
	ld hl,06486h		;5d4b   ; la orden que borra la descripcion
	call 0c806h		;5d4e   ; da al VDP la orden de 15 bytes de HL
	ld a,(0656bh)		;5d51   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5d54   ; dentro de un combate
	jp nz,tu_golpe		;5d56
	jp pide_el_dado		;5d59
pildora_de_oro:
	ld b,064h		;5d5c   ; cien hombres
	jr toma_la_pildora		;5d5e
pildora_de_plata:
	ld b,032h		;5d60   ; cincuenta
	jr toma_la_pildora		;5d62
pildora_roja:
	ld b,014h		;5d64   ; veinte
toma_la_pildora:
	call suma_hombres		;5d66
	jp c,no_hacia_falta		;5d69
	ld (0d0c2h),a		;5d6c   ; sus hombres
	ld l,b			;5d6f
	call numero_corto		;5d70
	ld hl,(0cfbfh)		;5d73   ; las cifras del numero
	dec hl			;5d76
	ld (0cfbfh),hl		;5d77   ; las cifras del numero
	ld a,02eh		;5d7a   ; texto 2E: ¡Se recuperan [n] soldados!
	ld de,08848h		;5d7c
	call dice_en		;5d7f
	call pon_los_hombres		;5d82
	ld hl,(0cfbfh)		;5d85   ; las cifras del numero
	inc hl			;5d88
	ld (0cfbfh),hl		;5d89   ; las cifras del numero
lo_gasta:
	call quita_el_objeto		;5d8c   ; los de detras se corren un sitio
	call pinta_los_objetos		;5d8f   ; los ocho huecos, en dos filas de cuatro
	jp acaba_la_orden		;5d92
no_hacia_falta:
	ld a,(064a3h)		;5d95   ; que objeto es
	cp 003h		;5d98   ; la roja no quita la enfermedad
	jp nc,no_hace_falta		;5d9a
	ld hl,0d0e2h		;5d9d   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,(hl)		;5da0   ; bit 1: enfermo
	jp z,no_hace_falta		;5da2
	res 1,(hl)		;5da5   ; curado
	ld hl,064a5h		;5da7   ; «La enfermedad se ha curado»
	ld de,08848h		;5daa
	call 0c854h		;5dad   ; escribe el texto de HL en la columna E y la linea D
	jr lo_gasta		;5db0
a_quien:		; La carta secreta y el libro de Sun Wu: contra que jugador
	ld a,(065d5h)		;5db2   ; la opcion senalada
	ld (065d7h),a		;5db5   ; que objeto era
	ld a,035h		;5db8   ; texto 35: Elige un general.
	ld de,08848h		;5dba
	call dice_en		;5dbd
	ld a,0c0h		;5dc0
	ld (048e8h),a		;5dc2   ; la columna de la cara
	ld (048f7h),a		;5dc5   ; su columna
	add a,020h		;5dc8
	ld (04906h),a		;5dca   ; su columna
	ld hl,0cf55h		;5dcd   ; 1: sin animaciones (F2)
	ld a,(hl)			;5dd0
	ld (hl),001h		;5dd1
	inc hl			;5dd3
	ld (hl),a			;5dd4
	jp empieza_por_otro		;5dd5
elige_a_quien:
	call espera_un_cuadro		;5dd8
	ld a,(0cf49h)		;5ddb   ; lo que se acaba de apretar
	bit 2,a		;5dde   ; izquierda
	jr nz,el_de_antes		;5de0
	bit 3,a		;5de2   ; derecha
	jr nz,el_siguiente		;5de4
	bit 4,a		;5de6   ; la barra
	jr nz,este_mismo		;5de8
	bit 5,a		;5dea   ; SHIFT
	jr nz,lo_deja		;5dec
	jr elige_a_quien		;5dee
lo_deja:
	ld hl,(0d0d9h)		;5df0   ; en que casilla esta
	call 0c83fh		;5df3   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;5df6   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;5df9   ; la ficha del que juega: su turno, de 1 a 4
	ld (04cd1h),a		;5dfc   ; a quien no hay que pintar
	ld bc,(0d0c0h)		;5dff   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;5e03
	call 0c85ah		;5e06   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c80fh		;5e09   ; limpia el cuadro de texto
	ld hl,065c6h		;5e0c   ; la orden que borra la ventana de la derecha
	call 0c806h		;5e0f   ; da al VDP la orden de 15 bytes de HL
	ld a,(0cf56h)		;5e12   ; como estaba la F2
	ld (0cf55h),a		;5e15   ; 1: sin animaciones (F2)
	jp L_5D46		;5e18
el_de_antes:
	ld hl,067d9h		;5e1b   ; cuantos quedan
	ld a,(hl)			;5e1e
	or a			;5e1f
	jr z,L_5E33		;5e20
	dec (hl)			;5e22   ; el de la izquierda
L_5E23:
	ld e,(hl)			;5e23
	ld hl,05f09h		;5e24   ; el orden de los cuatro
	call byte_de_la_tabla		;5e27
	ld b,(hl)			;5e2a
	ld a,(0d0c0h)		;5e2b   ; se salta a si mismo
	cp b			;5e2e
	jr z,el_de_antes		;5e2f
	jr ensena_al_elegido		;5e31   ; a si mismo no
L_5E33:
	ld (hl),003h		;5e33
	jr L_5E23		;5e35
el_siguiente:
	ld hl,067d9h		;5e37   ; cuantos quedan
	ld a,(hl)			;5e3a
	cp 003h		;5e3b
	jr z,L_5E50		;5e3d
	inc (hl)			;5e3f   ; el de la derecha
L_5E40:
	ld e,(hl)			;5e40
	ld hl,05f09h		;5e41   ; el orden de los cuatro
	call byte_de_la_tabla		;5e44
	ld b,(hl)			;5e47
	ld a,(0d0c0h)		;5e48   ; la ficha del que juega: su turno, de 1 a 4
	cp b			;5e4b
	jr z,el_siguiente		;5e4c
	jr ensena_al_elegido		;5e4e
L_5E50:
	ld (hl),000h		;5e50
	jr L_5E40		;5e52
este_mismo:
	ld a,(0cf56h)		;5e54   ; como estaba la F2
	ld (0cf55h),a		;5e57   ; 1: sin animaciones (F2)
	ld a,(064a3h)		;5e5a   ; que objeto es
	cp 005h		;5e5d   ; 5: la carta secreta
	jp z,roba_un_general		;5e5f   ; la carta secreta
	ld a,014h		;5e62   ; ruido de aceptar
	call 0c872h		;5e64   ; toca lo que diga A y, si es musica, la apunta
	push ix		;5e67
	ld a,001h		;5e69   ; un dado
	call echa_los_dados		;5e6b
	call espera_los_dados		;5e6e   ; hasta que se paren todos
	call suma_los_dados		;5e71
	ld l,005h		;5e74   ; por cinco
	call 0c84bh		;5e76   ; A por L, en DE
	pop ix		;5e79
	ld a,(ix+025h)		;5e7b   ; los hombres que le costara la emboscada
	add a,e			;5e7e   ; se suma a lo que ya le esperase
	jr nc,L_5E83		;5e7f
	ld a,0ffh		;5e81
L_5E83:
	ld (ix+025h),a		;5e83   ; bit 3: tiene una emboscada
	set 3,(ix+022h)		;5e86   ; aviso 3: le espera una emboscada
	ex de,hl			;5e8a
	call numero		;5e8b   ; HL en cinco letras, sin ceros delante
	ld de,09048h		;5e8e
	ld hl,047c6h		;5e91   ; las dos ultimas cifras
	call 0c854h		;5e94   ; escribe el texto de HL en la columna E y la linea D
	call quita_el_objeto		;5e97   ; los de detras se corren un sitio
	call pinta_los_objetos		;5e9a   ; los ocho huecos, en dos filas de cuatro
	jp acaba_la_orden		;5e9d
ensena_al_elegido:
	ld a,(067d9h)		;5ea0   ; cuantos quedan
	ld l,030h		;5ea3   ; su ficha
	call 0c84bh		;5ea5   ; A por L, en DE
	ld ix,0d000h		;5ea8   ; las fichas de los cuatro
	add ix,de		;5eac
L_5EAE:
	ld a,(ix+000h)		;5eae   ; su turno
	ld (04cd1h),a		;5eb1   ; a quien no hay que pintar
	ld l,(ix+019h)		;5eb4   ; en que casilla esta
	ld h,(ix+01ah)		;5eb7   ; donde esta
	call 0c83fh		;5eba   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;5ebd   ; pinta las 7 por 7 baldosas de D6B0
	call pinta_a_los_demas		;5ec0   ; A cada uno, si cae dentro de la ventana
	ld b,(ix+001h)		;5ec3   ; que heroe es
	call pinta_su_muneco		;5ec6
	call 0c85ah		;5ec9   ; pasa el dibujo que hay preparado a la ventana grande
	ld c,(ix+001h)		;5ecc   ; que heroe es
	xor a			;5ecf
	call pinta_la_cara		;5ed0
	ld a,(ix+001h)		;5ed3   ; que heroe es
	call pinta_su_nombre		;5ed6
	call 0c86ch		;5ed9   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp nc,elige_a_quien		;5edc
	ld a,(0656ch)		;5edf   ; lo que quiere hacer el ordenador
	bit 4,a		;5ee2   ; ya tiene a quien
	jp nz,este_mismo		;5ee4
	jp elige_a_quien_por_el		;5ee7   ; al que vaya mas adelantado
empieza_por_otro:
	ld ix,0d000h		;5eea   ; las fichas de los cuatro
	ld de,00030h		;5eee
	ld bc,00400h		;5ef1
	ld a,(0d0c1h)		;5ef4   ; que heroe es
L_5EF7:
	cp (ix+001h)		;5ef7   ; que heroe es
	jr nz,L_5F02		;5efa
	add ix,de		;5efc
	inc c			;5efe
	djnz L_5EF7		;5eff
	ret			;5f01
L_5F02:
	ld a,c			;5f02
	ld (067d9h),a		;5f03   ; cuantos quedan
	jp ensena_al_elegido		;5f06

; ----------------------------------------------------------------------
; DATOS el_orden_de_los_cuatro: El orden de los cuatro
;   0x5f09..0x5f0d  (4 bytes)
DATA_el_orden_de_los_cuatro:
	defb 000h,000h,000h,000h	; 5f09

; ======================================================================
; CODIGO 0x5f0d..0x643d  (1328 bytes)
; ======================================================================


caballo_veloz:
	call quita_el_objeto		;5f0d   ; los de detras se corren un sitio
	call pinta_los_objetos		;5f10   ; los ocho huecos, en dos filas de cuatro
	call 0c86fh		;5f13   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5f16   ; limpia el cuadro de texto
	ld a,002h		;5f19   ; dos dados
	call echa_los_dados		;5f1b
	jp L_4167		;5f1e
quita_el_objeto:		; Los de detras se corren un sitio
	ld hl,0d0c0h		;5f21   ; la ficha del que juega: su turno, de 1 a 4
	ld b,007h		;5f24
	ld a,(065d5h)		;5f26   ; la opcion senalada
	add a,011h		;5f29
	cp 018h		;5f2b
	jr nz,cierra_el_hueco		;5f2d
	ld hl,0d0d8h		;5f2f   ; el ultimo de sus objetos
	jr borra_el_ultimo		;5f32
cierra_el_hueco:
	ld e,a			;5f34
	ld d,000h		;5f35
	add hl,de			;5f37   ; el hueco
	ex de,hl			;5f38
	push de			;5f39
	pop hl			;5f3a
	inc hl			;5f3b   ; desde el de despues
	ld a,b			;5f3c
	ld bc,(065d5h)		;5f3d   ; la opcion senalada
	sub c			;5f41   ; cuantos hay detras
	ld c,a			;5f42
	ld b,000h		;5f43
	ldir		;5f45   ; todos un sitio
	dec hl			;5f47
borra_el_ultimo:
	ld (hl),000h		;5f48
	ret			;5f4a
nombra_el_objeto:
	ld a,(065d5h)		;5f4b   ; la opcion senalada
	ld hl,064a4h		;5f4e   ; cual se ha descrito
	cp (hl)			;5f51
	ret z			;5f52
	ld (hl),a			;5f53
	ld e,a			;5f54
	ld hl,0d0d1h		;5f55   ; su arma
	call byte_de_la_tabla		;5f58
	or a			;5f5b   ; 0: hueco vacio
	jr z,hueco_vacio		;5f5c
	ld (064a3h),a		;5f5e   ; que objeto es
	ld hl,06486h		;5f61   ; la orden que borra la descripcion
	call 0c806h		;5f64   ; da al VDP la orden de 15 bytes de HL
	ld a,(064a3h)		;5f67   ; que objeto es
	dec a			;5f6a
	ld de,(0a804h)		;5f6b   ; la lista de los objetos
	call 0c866h		;5f6f   ; HL = la entrada A de la lista de direcciones DE
	jp 0c851h		;5f72   ; escribe el texto de HL en el cuadro
hueco_vacio:
	ld (064a3h),a		;5f75   ; que objeto es
	ld hl,06486h		;5f78   ; la orden que borra la descripcion
	jp 0c806h		;5f7b   ; da al VDP la orden de 15 bytes de HL
elige_por_el_el_objeto:
	call nombra_el_objeto		;5f7e
	call 0c86fh		;5f81   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,0656ch		;5f84   ; lo que quiere hacer el ordenador
	ld a,(hl)			;5f87
	cp 003h		;5f88   ; 3: la carta secreta
	jr z,la_carta		;5f8a
	bit 0,(hl)		;5f8c   ; que se cure con un objeto
	jr z,el_que_toque		;5f8e
	ld hl,0d0d1h		;5f90   ; su arma
	ld bc,00800h		;5f93
	ld a,(0d0e2h)		;5f96   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,a		;5f99   ; aviso 1: enfermo
	jp nz,busca_para_la_enfermedad		;5f9b
busca_una_pildora:
	ld a,(hl)			;5f9e
	or a			;5f9f
	jr z,L_5FA6		;5fa0
	cp 004h		;5fa2
	jr c,ya_lo_tiene		;5fa4
L_5FA6:
	inc hl			;5fa6
	inc c			;5fa7
	djnz busca_una_pildora		;5fa8
ya_lo_tiene:
	ld a,c			;5faa
	call pon_la_flecha_en		;5fab
	call nombra_el_objeto		;5fae
	call 0c86fh		;5fb1   ; los 30 cuadros que el ordenador espera antes de contestar
	jp lo_usa		;5fb4
el_que_toque:
	ld a,006h		;5fb7
	bit 1,(hl)		;5fb9
	jr nz,L_5FBF		;5fbb
	ld a,007h		;5fbd
L_5FBF:
	ld hl,0d0d1h		;5fbf   ; su arma
	ld bc,00800h		;5fc2
busca_el_objeto:
	cp (hl)			;5fc5   ; es el que busca
	jr z,ya_lo_tiene		;5fc6
	inc hl			;5fc8   ; el hueco siguiente
	inc c			;5fc9
	djnz busca_el_objeto		;5fca
	jp ya_lo_tiene		;5fcc   ; no lo tiene: usa el que caiga
la_carta:
	ld hl,0d0d1h		;5fcf   ; su arma
	ld bc,00800h		;5fd2
	ld a,005h		;5fd5
	jr busca_el_objeto		;5fd7
busca_para_la_enfermedad:
	ld a,(hl)			;5fd9
	or a			;5fda
	jr z,L_5FE1		;5fdb
	cp 003h		;5fdd
	jr c,ya_lo_tiene		;5fdf
L_5FE1:
	inc hl			;5fe1
	inc c			;5fe2
	djnz busca_para_la_enfermedad		;5fe3
	ld hl,0d0d1h		;5fe5   ; su arma
	ld bc,00800h		;5fe8
	jr busca_una_pildora		;5feb
elige_a_quien_por_el:		; Al que vaya mas adelantado
	ld hl,0656ch		;5fed   ; lo que quiere hacer el ordenador
	set 4,(hl)		;5ff0   ; ya tiene a quien
	ld b,004h		;5ff2
	ld ix,0d000h		;5ff4   ; las fichas de los cuatro
	ld de,(0d0d9h)		;5ff8   ; en que casilla esta
	ld a,e			;5ffc
	and 0e0h		;5ffd
	ld e,a			;5fff
L_6000:
	ld a,(0d0c0h)		;6000   ; la ficha del que juega: su turno, de 1 a 4
	cp (ix+000h)		;6003   ; su turno
	jr z,L_6021		;6006
	ld a,(0656ch)		;6008   ; lo que quiere hacer el ordenador
	cp 003h		;600b
	jr nz,L_6015		;600d
	ld a,(ix+026h)		;600f   ; cuantos generales tiene
	or a			;6012
	jr z,L_6021		;6013
L_6015:
	ld l,(ix+019h)		;6015   ; lee dos veces el mismo byte: la fila sale mal
	ld h,(ix+019h)		;6018   ; en que casilla esta
	xor a			;601b
	sbc hl,de		;601c
	jp c,L_5EAE		;601e   ; si no va mas adelantado, el siguiente
L_6021:
	push de			;6021
	ld de,00030h		;6022   ; la ficha siguiente
	add ix,de		;6025
	pop de			;6027
	djnz L_6000		;6028
al_azar:
	call 0c84eh		;602a   ; un numero al azar de 0 a 255, en A
	and 003h		;602d   ; uno de los cuatro
	ld (067d9h),a		;602f   ; cuantos quedan
	ld l,030h		;6032
	call 0c84bh		;6034   ; A por L, en DE
	ld hl,0d000h		;6037   ; las fichas de los cuatro
	add hl,de			;603a
	ld a,(0d0c0h)		;603b   ; la ficha del que juega: su turno, de 1 a 4
	cp (hl)			;603e
	jr z,al_azar		;603f
	ld a,(0656ch)		;6041   ; lo que quiere hacer el ordenador
	cp 003h		;6044
	jp nz,ensena_al_elegido		;6046
	ld de,00026h		;6049
	add hl,de			;604c
	ld a,(hl)			;604d
	or a			;604e
	jr z,al_azar		;604f
	jp ensena_al_elegido		;6051
orden_generales:
	ld a,(0d0e6h)		;6054   ; cuantos generales tiene
	or a			;6057
	jp nz,ensena_los_generales		;6058
	call 0c80fh		;605b   ; limpia el cuadro de texto
	ld a,015h		;605e   ; ruido de no
	call 0c872h		;6060   ; toca lo que diga A y, si es musica, la apunta
	ld a,036h		;6063   ; texto 36: No tienes vasallos.
	call dice		;6065   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;6068   ; los 30 cuadros que el ordenador espera antes de contestar
	jp menu_de_ordenes		;606b   ; SHIFT
ensena_los_generales:
	call carga_los_generales		;606e
	ld a,008h		;6071   ; bit 3: solo mirar
	ld (0656bh),a		;6073   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call 0c803h		;6076   ; la vuelve a poner
	call ventana_de_generales		;6079
	call 0c80fh		;607c   ; limpia el cuadro de texto
	xor a			;607f
	ld (0656bh),a		;6080   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	jp L_4090		;6083
roba_un_general:		; La carta secreta
	ld a,(ix+026h)		;6086   ; cuantos generales tiene
	or a			;6089
	jr nz,escoge_general		;608a
no_tiene_ninguno:
	ld a,001h		;608c
	ld (0cf55h),a		;608e   ; 1: sin animaciones (F2)
	ld a,015h		;6091   ; ruido de no
	call 0c872h		;6093   ; toca lo que diga A y, si es musica, la apunta
	ld a,036h		;6096   ; texto 36: No tienes vasallos.
	ld de,09048h		;6098
	call dice_en		;609b
	call 0c86fh		;609e   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,090h		;60a1
	ld (0cf9ah),a		;60a3   ; la linea del cuadro
	ld a,010h		;60a6
	ld (0cf9eh),a		;60a8   ; el alto del cuadro
	call 0c80fh		;60ab   ; limpia el cuadro de texto
	ld a,080h		;60ae
	ld (0cf9ah),a		;60b0   ; la linea del cuadro
	ld a,020h		;60b3
	ld (0cf9eh),a		;60b5   ; el alto del cuadro
	jp elige_a_quien		;60b8
escoge_general:
	ld (0643dh),a		;60bb   ; cuantos generales hay en la lista
	push ix		;60be
	ld a,014h		;60c0   ; ruido de aceptar
	call 0c872h		;60c2   ; toca lo que diga A y, si es musica, la apunta
	pop ix		;60c5
	ld (0647ah),ix		;60c7   ; la ficha del otro
	ld de,0000ch		;60cb
	add ix,de		;60ce
	ld (0647ch),ix		;60d0   ; los generales del otro
	ld hl,(0647ch)		;60d4   ; los generales del otro
	ld de,0643eh		;60d7   ; los generales de la lista
	ld bc,00005h		;60da   ; sus cinco
	ldir		;60dd   ; 5 bytes
	call 0c857h		;60df   ; pasa la ventana de la derecha, columna a columna
	call 0c80fh		;60e2   ; limpia el cuadro de texto
	ld a,037h		;60e5   ; texto 37: ¿A quién te quieres llevar?
	call dice		;60e7   ; escribe en el cuadro el texto A de la lista de A800
	call carga_los_generales		;60ea
	call lista_de_generales		;60ed
	xor a			;60f0
	ld (06448h),a		;60f1   ; el general que se mira
	call ensena_al_general		;60f4   ; la cara y los numeros
	call elige_general		;60f7
	jr nc,lo_intenta		;60fa
	ld a,015h		;60fc   ; ruido de no
	call 0c872h		;60fe   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;6101   ; limpia el cuadro de texto
	ld a,001h		;6104
	ld (0cf55h),a		;6106   ; 1: sin animaciones (F2)
	call 0c857h		;6109   ; pasa la ventana de la derecha, columna a columna
	ld a,034h		;610c   ; texto 34: ¡[héroe] usa [objeto]!
	call dice		;610e   ; escribe en el cuadro el texto A de la lista de A800
	ld a,035h		;6111   ; texto 35: Elige un general.
	ld de,08848h		;6113
	call dice_en		;6116
	jp ensena_al_elegido		;6119
lo_intenta:
	ld hl,(0cfbbh)		;611c   ; el nombre del otro
	ld (06484h),hl		;611f   ; su nombre
	ld a,(065d5h)		;6122   ; la opcion senalada
	ld (06482h),a		;6125   ; en que sitio de la lista esta
	call cual_es_este		;6128
	inc a			;612b
	ld (06483h),a		;612c   ; que general es
	ld a,(065d7h)		;612f   ; el objeto que se usa
	ld (065d5h),a		;6132   ; la opcion senalada
	call quita_el_objeto		;6135   ; los de detras se corren un sitio
	call pinta_los_objetos		;6138   ; los ocho huecos, en dos filas de cuatro
	ld a,038h		;613b   ; texto 38: [héroe] envía a [rival]: [objeto].
	ld de,08848h		;613d
	call dice_en		;6140
	call 0c84eh		;6143   ; tres de cada ocho veces, acepta
	and 007h		;6146
	cp 003h		;6148
	jr c,se_viene		;614a
	ld a,039h		;614c   ; texto 39: [rival] no acepta cambiar de señor.
	call dice		;614e   ; escribe en el cuadro el texto A de la lista de A800
	jp acaba_la_orden		;6151
se_viene:
	call resta_al_general		;6154
	ld l,030h		;6157
	ld a,(ix+000h)		;6159   ; su turno
	dec a			;615c
	call 0c84bh		;615d   ; A por L, en DE
	ld a,e			;6160
	add a,050h		;6161
	ld e,a			;6163
	ld d,0b0h		;6164
	ld l,(ix+01ch)		;6166   ; los hombres que puede llevar
	call pon_tres_cifras		;6169
	ld a,03ah		;616c   ; texto 3A: [rival] entra al servicio de [héroe].
	call dice		;616e   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e6h		;6171   ; cuantos generales tiene
	ld a,(hl)			;6174
	cp 005h		;6175
	jr z,sin_sitio		;6177
	inc (hl)			;6179
L_617A:
	call suma_al_general		;617a   ; sus hombres, AT, DF y MP, a los del heroe
	call pinta_los_numeros		;617d
	ld a,(0656bh)		;6180   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;6183
	ret nz			;6184
	jp acaba_la_orden		;6185
sin_sitio:
	ld hl,(0647ah)		;6188   ; la ficha del otro
	ld (0647eh),hl		;618b   ; el otro, guardado
	ld hl,(0647ch)		;618e   ; los generales del otro
	ld (06480h),hl		;6191   ; sus generales, guardado
a_quien_echa:
	call 0c80fh		;6194   ; limpia el cuadro de texto
	ld a,03bh		;6197   ; texto 3B: [héroe] ya no puede tener más vasallos. ¿A quién despides?
	call dice		;6199   ; escribe en el cuadro el texto A de la lista de A800
ventana_de_generales:
	call 0c857h		;619c   ; pasa la ventana de la derecha, columna a columna
	ld ix,0d0c0h		;619f   ; la ficha del que juega: su turno, de 1 a 4
	ld a,(0d0e6h)		;61a3   ; cuantos generales tiene
	ld (0643dh),a		;61a6   ; cuantos generales hay en la lista
	ld hl,0d0cch		;61a9   ; sus cinco generales
	ld de,0643eh		;61ac   ; los generales de la lista
	ld bc,00005h		;61af
	ldir		;61b2   ; 5 bytes
	call lista_de_generales		;61b4
	xor a			;61b7
	ld (06448h),a		;61b8   ; el general que se mira
	call ensena_al_general		;61bb   ; la cara y los numeros
	call elige_general		;61be
	jr c,no_echa_a_nadie		;61c1
	ld a,(065d5h)		;61c3   ; la opcion senalada
	ld (06482h),a		;61c6   ; en que sitio de la lista esta
	ld hl,0d0c0h		;61c9   ; la ficha del que juega: su turno, de 1 a 4
	ld (0647ah),hl		;61cc   ; la ficha del otro
	ld hl,0d0cch		;61cf   ; sus cinco generales
	ld (0647ch),hl		;61d2   ; los generales del otro
	call resta_al_general		;61d5
	ld a,(06483h)		;61d8   ; que general es
	dec a			;61db
	ld l,008h		;61dc
	call 0c84bh		;61de   ; A por L, en DE
	ld hl,(08002h)		;61e1   ; los numeros de los generales
	add hl,de			;61e4
	ld (06470h),hl		;61e5   ; los numeros del general
	ld hl,0d0e6h		;61e8   ; cuantos generales tiene
	inc (hl)			;61eb
	jp L_617A		;61ec
no_echa_a_nadie:
	ld hl,0656bh		;61ef   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 3,(hl)		;61f2   ; solo mira a sus generales
	ret nz			;61f4
	call 0c80fh		;61f5   ; limpia el cuadro de texto
	ld hl,(06484h)		;61f8   ; su nombre
	ld (0cfbbh),hl		;61fb   ; el nombre del otro
	ld a,03ch		;61fe   ; texto 3C: ¿Dejas sin contratar a [rival]?
	call dice		;6200   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;6203   ; la respuesta: 0 si, 1 no
	or a			;6206
	jp z,L_620D		;6207
	jp a_quien_echa		;620a
L_620D:
	ld a,(0656bh)		;620d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;6210
	ret nz			;6211
	jp acaba_la_orden		;6212
elige_general:
	ld a,(0643dh)		;6215   ; cuantos generales hay en la lista
	dec a			;6218
	ld (06609h),a		;6219   ; cuantos generales
	ld hl,06608h		;621c   ; menu de los generales
	ld a,020h		;621f
	call abre_el_menu		;6221
	ld a,0d0h		;6224
	call pinta_la_flecha		;6226
	call 0c86ch		;6229   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr c,elige_el_peor		;622c
L_622E:
	call espera_un_cuadro		;622e
	call mueve_la_flecha		;6231
	call cambia_de_general		;6234
	ld a,(0cf49h)		;6237   ; lo que se acaba de apretar
	bit 4,a		;623a   ; la barra
	jr nz,L_6246		;623c
	bit 5,a		;623e   ; SHIFT
	jr nz,L_6244		;6240
	jr L_622E		;6242
L_6244:
	scf			;6244
	ret			;6245
L_6246:
	ld hl,0656bh		;6246   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 3,(hl)		;6249   ; solo mira a sus generales
	jr nz,L_622E		;624b
	xor a			;624d
	ret			;624e
cambia_de_general:
	ld a,(065d5h)		;624f   ; la opcion senalada
	ld hl,06448h		;6252   ; el general que se mira
	cp (hl)			;6255
	ret z			;6256
	ld (hl),a			;6257
	jp ensena_al_general		;6258   ; la cara y los numeros
elige_el_peor:		; El ordenador echa al del numero mas bajo
	call 0c86fh		;625b   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,0643eh		;625e   ; los generales de la lista
	ld bc,(l643ch)		;6261
	ld e,0ffh		;6265
	ld a,(hl)			;6267
	inc hl			;6268
L_6269:
	inc e			;6269
	cp (hl)			;626a
	jr c,L_626E		;626b
	ld a,(hl)			;626d
L_626E:
	inc hl			;626e   ; el mas bajo hasta ahora
	djnz L_6269		;626f
	ld a,e			;6271
	ld (065d5h),a		;6272   ; la opcion senalada
	call pon_la_flecha_en		;6275
	call cambia_de_general		;6278
	call 0c86fh		;627b   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;627e   ; ruido de aceptar
	call 0c872h		;6280   ; toca lo que diga A y, si es musica, la apunta
	xor a			;6283
	ret			;6284
suma_al_general:		; Sus hombres, AT, DF y MP, a los del heroe
	ld iy,(06470h)		;6285   ; los numeros del general
	ld b,004h		;6289
	ld hl,06472h		;628b   ; a que casillas de la ficha se suman
L_628E:
	ld e,(hl)			;628e   ; a que casilla de la ficha
	inc hl			;628f
	ld d,(hl)			;6290
	inc hl			;6291
	ld a,(de)			;6292   ; se suma
	add a,(iy+000h)		;6293
	ld (de),a			;6296
	inc iy		;6297
	djnz L_628E		;6299
	ld hl,(0d0c4h)		;629b   ; su ataque
	ld h,006h		;629e   ; el ataque, entre 6: los dados
	call 0c842h		;62a0   ; L entre H: queda el cociente en L y el resto en H
	ld a,l			;62a3
	or a			;62a4
	jr nz,L_62A8		;62a5
	inc a			;62a7
L_62A8:
	cp 007h		;62a8
	jr c,L_62AE		;62aa   ; no mas de 6 dados
	ld a,006h		;62ac
L_62AE:
	ld (0d0deh),a		;62ae   ; los dados de su ataque
	ld a,(0d0e7h)		;62b1   ; lo que sobra, mas lo del arma
	add a,h			;62b4
	cp 00ah		;62b5
	jr c,L_62BB		;62b7
	ld a,009h		;62b9   ; no mas de 9
L_62BB:
	ld (0d0dfh),a		;62bb   ; los puntos fijos de su ataque
	call pinta_los_numeros		;62be
	ld hl,0d0cch		;62c1   ; en su ficha, el primer sitio libre
	ld bc,00005h		;62c4
	xor a			;62c7
	cpir		;62c8
	ret nz			;62ca
	dec hl			;62cb
	ld a,(06483h)		;62cc   ; que general es
	ld (hl),a			;62cf
	ld hl,0d0f2h		;62d0   ; y en la lista de los que ya no salen
	ld bc,00014h		;62d3
	xor a			;62d6
	cpir		;62d7
	ret nz			;62d9
	dec hl			;62da
	ld a,(06483h)		;62db   ; que general es
	ld (hl),a			;62de
	ret			;62df
resta_al_general:
	ld hl,0643eh		;62e0   ; los generales de la lista
	ld de,(06482h)		;62e3   ; en que sitio de la lista esta
	call byte_de_la_tabla		;62e7
	ld hl,0d0f2h		;62ea   ; vuelve a poder salir
	ld bc,00014h		;62ed
	cpir		;62f0
	jr nz,L_62F7		;62f2
	dec hl			;62f4
	ld (hl),000h		;62f5
L_62F7:
	ld hl,0643eh		;62f7   ; los generales de la lista
	ld b,004h		;62fa
	ld a,(06482h)		;62fc   ; en que sitio de la lista esta
	ld (065d5h),a		;62ff   ; la opcion senalada
	cp 004h		;6302
	jr nz,L_630E		;6304
	ld hl,06442h		;6306   ; el ultimo general de la lista
	call borra_el_ultimo		;6309
	jr L_6311		;630c
L_630E:
	call cierra_el_hueco		;630e
L_6311:
	ld hl,0643eh		;6311   ; los generales de la lista
	ld de,(0647ch)		;6314   ; los generales del otro
	ld bc,00005h		;6318   ; lo que sumaba, fuera
	ldir		;631b   ; 5 bytes
	ld ix,(0647ah)		;631d   ; la ficha del otro
	dec (ix+026h)		;6321   ; un general menos
	ld hl,(06470h)		;6324   ; los numeros del general
	ld a,(ix+01ch)		;6327   ; los hombres que puede llevar
	sub (hl)			;632a
	inc hl			;632b
	ld (ix+01ch),a		;632c   ; los hombres que puede llevar
	ld a,(ix+004h)		;632f   ; su ataque
	sub (hl)			;6332
	inc hl			;6333
	ld (ix+004h),a		;6334   ; su ataque
	ld a,(ix+005h)		;6337   ; su DF
	sub (hl)			;633a
	inc hl			;633b
	ld (ix+005h),a		;633c   ; su DF
	ld a,(ix+01dh)		;633f   ; los MP que puede llevar
	sub (hl)			;6342
	ld (ix+01dh),a		;6343   ; los MP que puede llevar
	ld l,(ix+004h)		;6346   ; su ataque
	ld h,006h		;6349
	call 0c842h		;634b   ; L entre H: queda el cociente en L y el resto en H
	ld a,l			;634e
	or a			;634f
	jr nz,L_6353		;6350
	inc a			;6352
L_6353:
	ld (ix+01eh),a		;6353   ; los dados de su ataque
	ld a,h			;6356
	add a,(ix+027h)		;6357   ; lo que suma su arma
	cp 00ah		;635a
	jr c,L_6360		;635c
	ld a,009h		;635e
L_6360:
	ld (ix+01fh),a		;6360   ; los puntos fijos de su ataque
	ld a,(ix+01ch)		;6363   ; los hombres no pasan de los que caben
	cp (ix+002h)		;6366   ; sus hombres
	jr nc,L_636E		;6369
	ld (ix+002h),a		;636b   ; sus hombres
L_636E:
	ld a,(ix+01dh)		;636e   ; los MP que puede llevar
	cp (ix+003h)		;6371   ; sus MP
	ret nc			;6374
	ld (ix+003h),a		;6375   ; sus MP
	ret			;6378
lista_de_generales:
	ld bc,(l643ch)		;6379
	ld ix,0643eh		;637d   ; los generales de la lista
	ld a,031h		;6381
	ld (06443h),a		;6383   ; el numero que va delante del nombre
	ld a,050h		;6386
	ld (06449h),a		;6388   ; la linea del nombre
L_638B:
	push bc			;638b   ; su nombre, en la lista
	ld a,(ix+000h)		;638c   ; su turno
	dec a			;638f
	ld de,(08000h)		;6390   ; la lista de los nombres de los generales
	call 0c866h		;6394   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;6397   ; el nombre del otro
	ld hl,06443h		;639a   ; el numero que va delante del nombre
	ld de,(06448h)		;639d   ; el general que se mira
	ld e,058h		;63a1
	call 0c854h		;63a3   ; escribe el texto de HL en la columna E y la linea D
	ld hl,06449h		;63a6   ; ocho lineas mas abajo
	ld a,(hl)			;63a9
	add a,008h		;63aa
	ld (hl),a			;63ac   ; el numero siguiente
	ld hl,06443h		;63ad   ; el numero que va delante del nombre
	inc (hl)			;63b0
	inc ix		;63b1
	pop bc			;63b3
	djnz L_638B		;63b4
	ret			;63b6
ensena_al_general:		; La cara y los numeros
	ld hl,06462h		;63b7   ; «NAME»
	ld de,01050h		;63ba
	call 0c854h		;63bd   ; escribe el texto de HL en la columna E y la linea D
	call cual_es_este		;63c0
	ld de,(08000h)		;63c3   ; la lista de los nombres de los generales
	call 0c866h		;63c7   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;63ca   ; el nombre del otro
	ld de,01078h		;63cd
	call 0c854h		;63d0   ; escribe el texto de HL en la columna E y la linea D
	call cual_es_este		;63d3
	ld l,a			;63d6
	ld h,000h		;63d7
	add hl,hl			;63d9   ; cuatro piezas por cara
	add hl,hl			;63da
	ld de,(08004h)		;63db   ; las caras de los generales
	add hl,de			;63df
	ex de,hl			;63e0
	call pinta_una_cara		;63e1   ; la cara de un general son cuatro piezas
	call cual_es_este		;63e4
	ld l,008h		;63e7
	call 0c84bh		;63e9   ; A por L, en DE
	ld hl,(08002h)		;63ec   ; los numeros de los generales
	add hl,de			;63ef
	ld (06470h),hl		;63f0   ; los numeros del general
	ld iy,(06470h)		;63f3   ; los numeros del general
	ld l,(iy+000h)		;63f7
	ld de,0644dh		;63fa   ; sus hombres, en letras
	call dos_cifras		;63fd
	ld l,(iy+003h)		;6400
	ld de,06453h		;6403   ; sus MP, en letras
	call dos_cifras		;6406
	ld l,(iy+001h)		;6409
	ld de,06459h		;640c   ; su ataque, en letras
	call dos_cifras		;640f
	ld l,(iy+002h)		;6412
	ld de,0645fh		;6415   ; su DF, en letras
	call dos_cifras		;6418
	ld hl,0644ah		;641b   ; los cuatro numeros del general
	ld de,02078h		;641e
	jp 0c854h		;6421   ; escribe el texto de HL en la columna E y la linea D
dos_cifras:
	push de			;6424
	call numero_corto		;6425
	pop hl			;6428
	ld de,(047c6h)		;6429   ; las dos ultimas cifras
	ld (hl),e			;642d
	inc hl			;642e
	ld (hl),d			;642f
	ret			;6430
cual_es_este:
	ld de,(06448h)		;6431   ; el general que se mira
	ld hl,0643eh		;6435   ; los generales de la lista
	call byte_de_la_tabla		;6438
	dec a			;643b
L_643C:
	ret			;643c

; ----------------------------------------------------------------------
; DATOS cuantos_generales_hay_en_la_lista: Cuantos generales hay en la lista
;   0x643d..0x643e  (1 bytes)
DATA_cuantos_generales_hay_en_la_lista:
	defb 000h	; 643d

; ----------------------------------------------------------------------
; DATOS los_generales_de_la_lista: Los generales de la lista
;   0x643e..0x643f  (1 bytes)
DATA_los_generales_de_la_lista:
	defb 000h	; 643e

; ----------------------------------------------------------------------
; DATOS dos_de_lo_que_pide_el_general: Dos de lo que pide el general
;   0x643f..0x6442  (3 bytes)
DATA_dos_de_lo_que_pide_el_general:
	defb 000h,000h,000h	; 643f

; ----------------------------------------------------------------------
; DATOS el_ultimo_general_de_la_lista: El ultimo general de la lista
;   0x6442..0x6443  (1 bytes)
DATA_el_ultimo_general_de_la_lista:
	defb 000h	; 6442

; ----------------------------------------------------------------------
; DATOS el_numero_que_va_delante_del_nombre: El numero que va delante del
;   nombre
;   0x6443..0x6448  (5 bytes)
DATA_el_numero_que_va_delante_del_nombre:
	defb 031h,03ah,06eh,031h,0ffh	; 6443

; ----------------------------------------------------------------------
; DATOS el_general_que_se_mira: El general que se mira
;   0x6448..0x6449  (1 bytes)
DATA_el_general_que_se_mira:
	defb 000h	; 6448

; ----------------------------------------------------------------------
; DATOS la_linea_del_nombre: La linea del nombre
;   0x6449..0x644a  (1 bytes)
DATA_la_linea_del_nombre:
	defb 000h	; 6449

; ----------------------------------------------------------------------
; DATOS los_cuatro_numeros_del_general: Los cuatro numeros del general
;   0x644a..0x644d  (3 bytes)
DATA_los_cuatro_numeros_del_general:
	defb 048h,050h,03ah	; 644a

; ----------------------------------------------------------------------
; DATOS sus_hombres_en_letras: Sus hombres, en letras
;   0x644d..0x6453  (6 bytes)
DATA_sus_hombres_en_letras:
	defb 030h,030h,040h,04dh,050h,03ah	; 644d

; ----------------------------------------------------------------------
; DATOS sus_mp_en_letras: Sus MP, en letras
;   0x6453..0x6459  (6 bytes)
DATA_sus_mp_en_letras:
	defb 030h,030h,040h,041h,054h,03ah	; 6453

; ----------------------------------------------------------------------
; DATOS su_ataque_en_letras: Su ataque, en letras
;   0x6459..0x645f  (6 bytes)
DATA_su_ataque_en_letras:
	defb 030h,030h,040h,044h,046h,03ah	; 6459

; ----------------------------------------------------------------------
; DATOS su_df_en_letras: Su DF, en letras
;   0x645f..0x6462  (3 bytes)
DATA_su_df_en_letras:
	defb 030h,030h,0ffh	; 645f

; ----------------------------------------------------------------------
; DATOS name: «NAME»
;   0x6462..0x6470  (14 bytes)
DATA_name:
	defb 04eh,041h,04dh,045h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 6462  NAME         .

; ----------------------------------------------------------------------
; DATOS los_numeros_del_general: Los numeros del general
;   0x6470..0x6472  (2 bytes)
DATA_los_numeros_del_general:
	defb 000h,000h	; 6470

; ----------------------------------------------------------------------
; DATOS a_que_casillas_de_la_ficha_se: A que casillas de la ficha se suman
;   0x6472..0x647a  (8 bytes)
DATA_a_que_casillas_de_la_ficha_se:
	defb 0dch,0d0h,0c4h,0d0h,0c5h,0d0h,0ddh,0d0h	; 6472  ........

; ----------------------------------------------------------------------
; DATOS la_ficha_del_otro: La ficha del otro
;   0x647a..0x647c  (2 bytes)
DATA_la_ficha_del_otro:
	defb 000h,000h	; 647a

; ----------------------------------------------------------------------
; DATOS los_generales_del_otro: Los generales del otro
;   0x647c..0x647e  (2 bytes)
DATA_los_generales_del_otro:
	defb 000h,000h	; 647c

; ----------------------------------------------------------------------
; DATOS el_otro_guardado: El otro, guardado
;   0x647e..0x6480  (2 bytes)
DATA_el_otro_guardado:
	defb 000h,000h	; 647e

; ----------------------------------------------------------------------
; DATOS sus_generales_guardado: Sus generales, guardado
;   0x6480..0x6482  (2 bytes)
DATA_sus_generales_guardado:
	defb 000h,000h	; 6480

; ----------------------------------------------------------------------
; DATOS en_que_sitio_de_la_lista_esta: En que sitio de la lista esta
;   0x6482..0x6483  (1 bytes)
DATA_en_que_sitio_de_la_lista_esta:
	defb 000h	; 6482

; ----------------------------------------------------------------------
; DATOS que_general_es: Que general es
;   0x6483..0x6484  (1 bytes)
DATA_que_general_es:
	defb 000h	; 6483

; ----------------------------------------------------------------------
; DATOS su_nombre: Su nombre
;   0x6484..0x6486  (2 bytes)
DATA_su_nombre:
	defb 000h,000h	; 6484

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_descripcion: La orden que borra la descripcion
;   0x6486..0x6495  (15 bytes)
DATA_la_orden_que_borra_la_descripcion:
	defb 000h,000h,000h,000h,048h,000h,080h,000h,040h,000h,008h,000h,000h,000h,0c0h	; 6486  ....H...@......

; ----------------------------------------------------------------------
; DATOS que_hace_cada_objeto: Que hace cada objeto
;   0x6495..0x64a3  (14 bytes)
DATA_que_hace_cada_objeto:
	defb 05ch,05dh,060h,05dh,064h,05dh,05ch,05dh,0b2h,05dh,00dh,05fh,0b2h,05dh	; 6495  \]`]d]\].]._.]

; ----------------------------------------------------------------------
; DATOS que_objeto_es: Que objeto es
;   0x64a3..0x64a4  (1 bytes)
DATA_que_objeto_es:
	defb 000h	; 64a3

; ----------------------------------------------------------------------
; DATOS cual_se_ha_descrito: Cual se ha descrito
;   0x64a4..0x64a5  (1 bytes)
DATA_cual_se_ha_descrito:
	defb 000h	; 64a4

; ----------------------------------------------------------------------
; DATOS la_enfermedad_se_ha_curado: «La enfermedad se ha curado»
;   0x64a5..0x64ba  (21 bytes)
DATA_la_enfermedad_se_ha_curado:
	defb 0edh,092h,09ch,0e0h,0e1h,0e9h,020h,0ebh,0deh,08eh,093h,097h,096h,0deh,020h,0e5h	; 64a5  ...... ....... .
	defb 095h,08fh,0e0h,021h,0ffh	; 64b5

; ======================================================================
; CODIGO 0x64ba..0x656b  (177 bytes)
; ======================================================================


golpe_del_enemigo:
	ld a,001h		;64ba
	ld (0656dh),a		;64bc   ; a quien le toca pegar: 0 el jugador
	ld a,032h		;64bf   ; texto 32: ¡[rival] ataca!
	call dice		;64c1   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;64c4   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06620h)		;64c7   ; 0: no tiene hechizos
	or a			;64ca
	jr z,el_ataque_del_enemigo		;64cb
	call 0c84eh		;64cd   ; un numero al azar de 0 a 255, en A
	and 03fh		;64d0   ; al azar, de 0 a 63
	ld b,a			;64d2
	ld a,(06624h)		;64d3   ; cada cuanto usa el hechizo
	srl a		;64d6
	cp b			;64d8
	jr c,el_ataque_del_enemigo		;64d9
	ld a,(06620h)		;64db   ; los dados del hechizo; pero lo siguiente que hace es cargar otra cosa encima
el_ataque_del_enemigo:
	ld a,(0661fh)		;64de   ; siempre el ataque normal: el hechizo no llega a usarse nunca
	ld b,a			;64e1
	and 0f0h		;64e2   ; los dados, en los cuatro bits de arriba
	rrca			;64e4
	rrca			;64e5
	rrca			;64e6
	rrca			;64e7
	ld l,a			;64e8
	ld (0462fh),a		;64e9   ; cuantos dados
	ld a,b			;64ec
	and 00fh		;64ed   ; y los puntos, en los de abajo
	ld e,a			;64ef
	ld (065b6h),a		;64f0   ; los puntos fijos
	call escribe_los_dados		;64f3   ; «nD+n =»
	ld a,(0462fh)		;64f6   ; cuantos dados
	call echa_y_suma		;64f9   ; los dados, mas los puntos fijos
	ld hl,(0d0c5h)		;64fc   ; su DF
	ld a,l			;64ff
	ld (065a6h),a		;6500   ; la DF que queda por quitar
	call numero_corto		;6503
	ld a,028h		;6506   ; texto 28: DF de [héroe] = [n]
	ld de,09048h		;6508
	call dice_en		;650b
	call 0c86fh		;650e   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;6511   ; las seis fichas de los dados, a cero
	xor a			;6514
	ld (065a7h),a		;6515   ; los hombres que ha quitado
	call quita_de_uno_en_uno		;6518   ; primero la DF y luego los hombres
	call 0c80fh		;651b   ; limpia el cuadro de texto
	ld a,(0d0c2h)		;651e   ; sus hombres
	or a			;6521   ; le quedan hombres
	jp nz,siguiente_golpe		;6522
	ld hl,0656bh		;6525   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 2,(hl)		;6528   ; ha perdido
	call 00f87h		;652a   ; calla
	ld a,008h		;652d   ; musica de un golpe malo
	call 0c872h		;652f   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;6532   ; vuelve a la ultima ciudad con todos los hombres y MP, y sigue
	jp pierde_una_cualidad		;6535   ; al huir y al caer
derrota:		; Vuelve a la ultima ciudad con todos los hombres y MP, y sigue
	ld bc,(0d0c1h)		;6538   ; que heroe es
	ld a,003h		;653c   ; cara de vencido
	call pinta_la_cara		;653e
	ld a,03eh		;6541   ; texto 3E: [héroe] cae sin haber cumplido su sueño.
	call dice		;6543   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e2h		;6546   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 1,(hl)		;6549   ; bits 0 y 1: ni retenido ni enfermo
	res 0,(hl)		;654b   ; aviso 0: retenido
	ld a,0c4h		;654d   ; sesenta cuadros
	call 0c839h		;654f   ; espera: A vale 256 menos los cuadros
	ld hl,(0d0e8h)		;6552   ; donde esta la ultima ciudad
	ld (0d0d9h),hl		;6555   ; en que casilla esta
	ld a,(0d0eah)		;6558   ; por donde llego a ella
	ld (0d0dbh),a		;655b   ; hacia donde va
	ld a,(0d0dch)		;655e   ; los hombres que puede llevar
	ld (0d0c2h),a		;6561   ; sus hombres
	ld a,(0d0ddh)		;6564   ; todos los hombres
	ld (0d0c3h),a		;6567   ; sus MP
	ret			;656a

; ----------------------------------------------------------------------
; DATOS como_va_el_combate_0_jefe_1: Como va el combate: 0 jefe, 1 sin DF, 2
;   perdido, 3 solo mirar, 6 el ultimo, 7 en combate
;   0x656b..0x656c  (1 bytes)
DATA_como_va_el_combate_0_jefe_1:
	defb 000h	; 656b

; ----------------------------------------------------------------------
; DATOS lo_que_quiere_hacer_el_ordenador: Lo que quiere hacer el ordenador
;   0x656c..0x656d  (1 bytes)
DATA_lo_que_quiere_hacer_el_ordenador:
	defb 000h	; 656c

; ----------------------------------------------------------------------
; DATOS a_quien_le_toca_pegar_0_el: A quien le toca pegar: 0 el jugador
;   0x656d..0x656e  (1 bytes)
DATA_a_quien_le_toca_pegar_0_el:
	defb 000h	; 656d

; ----------------------------------------------------------------------
; DATOS la_df_que_tenia: La DF que tenia
;   0x656e..0x656f  (1 bytes)
DATA_la_df_que_tenia:
	defb 000h	; 656e

; ----------------------------------------------------------------------
; DATOS que_hace_cada_orden_del_combate: Que hace cada orden del combate
;   0x656f..0x6577  (8 bytes)
DATA_que_hace_cada_orden_del_combate:
	defb 03ah,055h,095h,056h,0bfh,05ch,095h,058h	; 656f  :U.V.\.X

; ----------------------------------------------------------------------
; DATOS la_tactica_elegida: La tactica elegida
;   0x6577..0x6578  (1 bytes)
DATA_la_tactica_elegida:
	defb 000h	; 6577

; ----------------------------------------------------------------------
; DATOS los_mp_que_cuesta_cada_tactica: Los MP que cuesta cada tactica
;   0x6578..0x657f  (7 bytes)
DATA_los_mp_que_cuesta_cada_tactica:
	defb 008h,00dh,014h,023h,028h,032h,00ch	; 6578

; ----------------------------------------------------------------------
; DATOS los_dados_que_tira_cada_tactica: Los dados que tira cada tactica
;   0x657f..0x6586  (7 bytes)
DATA_los_dados_que_tira_cada_tactica:
	defb 001h,002h,003h,004h,000h,005h,001h	; 657f

; ----------------------------------------------------------------------
; DATOS la_tactica_del_mapa_elegida: La tactica del mapa elegida
;   0x6586..0x6587  (1 bytes)
DATA_la_tactica_del_mapa_elegida:
	defb 000h	; 6586

; ----------------------------------------------------------------------
; DATOS los_mp_de_las_dos_tacticas_del: Los MP de las dos tacticas del mapa
;   0x6587..0x6589  (2 bytes)
DATA_los_mp_de_las_dos_tacticas_del:
	defb 00fh,028h	; 6587

; ----------------------------------------------------------------------
; DATOS las_dos_tacticas_del_mapa: Las dos tacticas del mapa
;   0x6589..0x6595  (12 bytes)
DATA_las_dos_tacticas_del_mapa:
	defb 024h,09ch,08dh,098h,0e1h,0eeh,093h,020h,020h,020h,020h,020h	; 6589  $......     

; ----------------------------------------------------------------------
; DATOS tactica_de_los_siete_astros: «Tactica de los Siete Astros»
;   0x6595..0x659e  (9 bytes)
DATA_tactica_de_los_siete_astros:
	defb 09ch,0e1h,09eh,092h,0e8h,0fdh,0eeh,093h,0ffh	; 6595  .........

; ----------------------------------------------------------------------
; DATOS tactica_del_atajo: «Tactica del Atajo»
;   0x659e..0x65a5  (7 bytes)
DATA_tactica_del_atajo:
	defb 09ch,08dh,098h,0e1h,0eeh,093h,0ffh	; 659e

; ----------------------------------------------------------------------
; DATOS que_enemigo_es: Que enemigo es
;   0x65a5..0x65a6  (1 bytes)
DATA_que_enemigo_es:
	defb 000h	; 65a5

; ----------------------------------------------------------------------
; DATOS la_df_que_queda_por_quitar: La DF que queda por quitar
;   0x65a6..0x65a7  (1 bytes)
DATA_la_df_que_queda_por_quitar:
	defb 000h	; 65a6

; ----------------------------------------------------------------------
; DATOS los_hombres_que_ha_quitado: Los hombres que ha quitado
;   0x65a7..0x65a8  (1 bytes)
DATA_los_hombres_que_ha_quitado:
	defb 000h	; 65a7

; ----------------------------------------------------------------------
; DATOS hp: «HP:»
;   0x65a8..0x65ac  (4 bytes)
DATA_hp:
	defb 048h,050h,03ah,0ffh	; 65a8

; ----------------------------------------------------------------------
; DATOS mp: «MP:»
;   0x65ac..0x65b0  (4 bytes)
DATA_mp:
	defb 04dh,050h,03ah,0ffh	; 65ac

; ----------------------------------------------------------------------
; DATOS nd_n: «nD+n =»
;   0x65b0..0x65b3  (3 bytes)
DATA_nd_n:
	defb 020h,044h,02bh	; 65b0

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos_en_letras: Los puntos fijos, en letras
;   0x65b3..0x65b6  (3 bytes)
DATA_los_puntos_fijos_en_letras:
	defb 020h,03dh,0ffh	; 65b3

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos: Los puntos fijos
;   0x65b6..0x65b7  (1 bytes)
DATA_los_puntos_fijos:
	defb 000h	; 65b6

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha: La orden que pinta la flecha
;   0x65b7..0x65bb  (4 bytes)
DATA_la_orden_que_pinta_la_flecha:
	defb 020h,000h,0c0h,000h	; 65b7

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_flecha: La columna de la flecha
;   0x65bb..0x65bd  (2 bytes)
DATA_la_columna_de_la_flecha:
	defb 000h,000h	; 65bb

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_flecha: La linea de la flecha
;   0x65bd..0x65c5  (8 bytes)
DATA_la_linea_de_la_flecha:
	defb 000h,000h,008h,000h,008h,000h,000h,000h	; 65bd  ........

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra_65C5: Si se pinta o se borra
;   0x65c5..0x65c6  (1 bytes)
DATA_si_se_pinta_o_se_borra_65C5:
	defb 0d0h	; 65c5

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_ventana_de: La orden que borra la ventana de la
;   derecha
;   0x65c6..0x65d5  (15 bytes)
DATA_la_orden_que_borra_la_ventana_de:
	defb 000h,000h,000h,000h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0c0h	; 65c6  ........8.p....

; ----------------------------------------------------------------------
; DATOS la_opcion_senalada: La opcion senalada
;   0x65d5..0x65d6  (1 bytes)
DATA_la_opcion_senalada:
	defb 000h	; 65d5

; ----------------------------------------------------------------------
; DATOS 1_se_ha_dejado_el_menu: 1: se ha dejado el menu
;   0x65d6..0x65d7  (1 bytes)
DATA_65D6:
	defb 000h	; 65d6

; ----------------------------------------------------------------------
; DATOS el_objeto_que_se_usa: El objeto que se usa
;   0x65d7..0x65d8  (1 bytes)
DATA_el_objeto_que_se_usa:
	defb 000h	; 65d7

; ----------------------------------------------------------------------
; DATOS las_opciones_del_menu: Las opciones del menu
;   0x65d8..0x65da  (2 bytes)
DATA_las_opciones_del_menu:
	defb 000h,000h	; 65d8

; ----------------------------------------------------------------------
; DATOS donde_va_la_flecha_en_cada_opcion: Donde va la flecha en cada opcion
;   0x65da..0x65dc  (2 bytes)
DATA_donde_va_la_flecha_en_cada_opcion:
	defb 000h,000h	; 65da

; ----------------------------------------------------------------------
; DATOS menu_del_combate: Menu del combate
;   0x65dc..0x65e6  (10 bytes)
DATA_menu_del_combate:
	defb 002h,003h,048h,080h,080h,080h,048h,090h,080h,090h	; 65dc  ..H...H...

; ----------------------------------------------------------------------
; DATOS menu_de_las_tacticas: Menu de las tacticas
;   0x65e6..0x65e7  (1 bytes)
DATA_menu_de_las_tacticas:
	defb 002h	; 65e6

; ----------------------------------------------------------------------
; DATOS cuantas_tacticas: Cuantas tacticas
;   0x65e7..0x65f6  (15 bytes)
DATA_cuantas_tacticas:
	defb 006h,048h,080h,0a0h,080h,048h,088h,0a0h,088h,048h,090h,0a0h,090h,048h,098h	; 65e7  .H...H...H...H.

; ----------------------------------------------------------------------
; DATOS menu_de_los_objetos: Menu de los objetos
;   0x65f6..0x6608  (18 bytes)
DATA_menu_de_los_objetos:
	defb 004h,007h,008h,080h,018h,080h,028h,080h,038h,080h,008h,090h,018h,090h,028h,090h	; 65f6  ......(.8.....(.
	defb 038h,090h	; 6606

; ----------------------------------------------------------------------
; DATOS menu_de_los_generales: Menu de los generales
;   0x6608..0x6609  (1 bytes)
DATA_menu_de_los_generales:
	defb 001h	; 6608

; ----------------------------------------------------------------------
; DATOS cuantos_generales: Cuantos generales
;   0x6609..0x6614  (11 bytes)
DATA_cuantos_generales:
	defb 004h,050h,050h,050h,058h,050h,060h,050h,068h,050h,070h	; 6609  .PPPXP`PhPp

; ----------------------------------------------------------------------
; DATOS menu_de_ordenes: Menu de ordenes
;   0x6614..0x661e  (10 bytes)
DATA_menu_de_ordenes:
	defb 002h,003h,048h,080h,078h,080h,048h,090h,078h,090h	; 6614  ..H.x.H.x.

; ----------------------------------------------------------------------
; DATOS los_hombres_del_enemigo: Los hombres del enemigo
;   0x661e..0x661f  (1 bytes)
DATA_los_hombres_del_enemigo:
	defb 000h	; 661e

; ----------------------------------------------------------------------
; DATOS su_ataque_dados_y_puntos: Su ataque: dados y puntos
;   0x661f..0x6620  (1 bytes)
DATA_su_ataque_dados_y_puntos:
	defb 000h	; 661f

; ----------------------------------------------------------------------
; DATOS los_dados_de_su_hechizo: Los dados de su hechizo
;   0x6620..0x6621  (1 bytes)
DATA_los_dados_de_su_hechizo:
	defb 000h	; 6620

; ----------------------------------------------------------------------
; DATOS su_df: Su DF
;   0x6621..0x6622  (1 bytes)
DATA_su_df:
	defb 000h	; 6621

; ----------------------------------------------------------------------
; DATOS el_dinero_que_da: El dinero que da
;   0x6622..0x6624  (2 bytes)
DATA_el_dinero_que_da:
	defb 000h,000h	; 6622

; ----------------------------------------------------------------------
; DATOS cada_cuanto_usa_el_hechizo: Cada cuanto usa el hechizo
;   0x6624..0x6625  (1 bytes)
DATA_cada_cuanto_usa_el_hechizo:
	defb 000h	; 6624

; ----------------------------------------------------------------------
; DATOS aparece_n1: «Aparece n1»
;   0x6625..0x6631  (12 bytes)
DATA_aparece_n1:
	defb 06eh,031h,096h,0deh,020h,091h,0f7h,0fch,0fah,0e0h,021h,0ffh	; 6625  n1.. .....!.

; ----------------------------------------------------------------------
; DATOS el_dibujo_de_cada_enemigo_lamina_y: El dibujo de cada enemigo: lamina
;   y sitio
;   0x6631..0x664e  (29 bytes)
DATA_el_dibujo_de_cada_enemigo_lamina_y:
	defb 071h,074h,061h,066h,060h,062h,067h,063h,070h,065h,054h,053h,050h,055h,064h,051h	; 6631  qtaf`bgcpeTSPUdQ
	defb 056h,057h,072h,052h,090h,091h,092h,093h,094h,095h,096h,097h,073h	; 6641  VWrR........s

; ======================================================================
; CODIGO 0x664e..0x6767  (281 bytes)
; ======================================================================


mueve_los_dados:
	ld a,001h		;664e
	ld (06771h),a		;6650   ; 1: aun no ha sonado
	ld hl,0d200h		;6653   ; las fichas de los dados o de las estrellas
	ld a,006h		;6656   ; las seis fichas
	ld (067d9h),a		;6658   ; cuantos quedan
L_665B:
	bit 0,(hl)		;665b   ; bit 0: rueda
	jr z,L_6671		;665d
	call mueve_un_dado		;665f
	ld hl,0d260h		;6662   ; el dado que se mueve
	ld de,(0676fh)		;6665   ; la ficha del dado que toca
	ld bc,00010h		;6669
	ldir		;666c   ; 16 bytes
	ld hl,(0676fh)		;666e   ; la ficha del dado que toca
L_6671:
	ld de,00010h		;6671   ; la ficha siguiente
	add hl,de			;6674
	ex de,hl			;6675
	ld hl,067d9h		;6676   ; cuantos quedan
	dec (hl)			;6679
	ex de,hl			;667a
	jr nz,L_665B		;667b
	ld a,001h		;667d
	ld (067ebh),a		;667f   ; 1: hay dados que pintar
	ret			;6682
mueve_un_dado:
	ld (0676fh),hl		;6683   ; la ficha del dado que toca
	ld de,0d260h		;6686   ; el dado que se mueve
	ld bc,00010h		;6689
	ldir		;668c   ; 16 bytes
	call anda_de_lado		;668e
	call cae		;6691
	call cambia_de_cara		;6694
	ld hl,0d266h		;6697   ; su velocidad de lado
	ld a,(hl)			;669a   ; sigue moviendose?
	inc hl			;669b
	or (hl)			;669c
	ld c,a			;669d
	inc hl			;669e
	ld a,(hl)			;669f
	inc hl			;66a0
	or (hl)			;66a1
	or c			;66a2
	jr nz,mira_el_suelo		;66a3
	ld a,002h		;66a5   ; 2: parado
	ld (0d260h),a		;66a7   ; el dado que se mueve
	call 0c84eh		;66aa   ; un numero al azar de 0 a 255, en A
	and 07fh		;66ad
L_66AF:
	sub 00ch		;66af   ; una de las doce caras
	jr nc,L_66AF		;66b1
	add a,00ch		;66b3
	ld (0d261h),a		;66b5   ; la cara del dado
	ld hl,06771h		;66b8   ; 1: aun no ha sonado
	dec (hl)			;66bb
	ret nz			;66bc
	ld (hl),001h		;66bd
	ld a,01ah		;66bf   ; ruido del dado que bota
	jp 0c872h		;66c1   ; toca lo que diga A y, si es musica, la apunta
mira_el_suelo:
	ld a,(0d26ch)		;66c4   ; cuantos botes lleva
	bit 1,a		;66c7
	ret nz			;66c9
	ld a,(0d269h)		;66ca   ; si cae o sube
	bit 7,a		;66cd
	ret nz			;66cf
	ld a,(0d265h)		;66d0   ; su linea, el byte alto
	ld hl,0d26ah		;66d3   ; si aun no toca el suelo
	cp (hl)			;66d6
	ret c			;66d7
	ld a,01ah		;66d8   ; ruido del rebote
	call 0c872h		;66da   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d26ch)		;66dd   ; cuantos botes lleva
	bit 0,a		;66e0
	jr nz,ya_no_bota		;66e2
rebota:
	ld a,(0d26ah)		;66e4   ; la linea del suelo
	sub 020h		;66e7
	ld (0d26ah),a		;66e9   ; la linea del suelo
	call 0c84eh		;66ec   ; un numero al azar de 0 a 255, en A
	and 003h		;66ef
	ld de,06767h		;66f1   ; con que fuerza, al azar
	call 0c866h		;66f4   ; HL = la entrada A de la lista de direcciones DE
	ld (0d268h),hl		;66f7   ; su velocidad hacia abajo
	ld a,001h		;66fa
	ld (0d26ch),a		;66fc   ; cuantos botes lleva
	ret			;66ff
ya_no_bota:
	ld a,002h		;6700
	ld (0d26ch),a		;6702   ; cuantos botes lleva
	ld hl,0fee0h		;6705
	ld (0d268h),hl		;6708   ; su velocidad hacia abajo
	ret			;670b
cambia_el_signo:		; Nadie la llama
	dec hl			;670c   ; uno menos
	ld a,l			;670d
	cpl			;670e   ; y del reves, los dos bytes
	ld l,a			;670f
	ld a,h			;6710
	cpl			;6711
	ld h,a			;6712
	ret			;6713
anda_de_lado:
	ld de,(0d266h)		;6714   ; su velocidad de lado
	ld a,e			;6718
	or d			;6719
	ret z			;671a
	ld hl,(0d262h)		;671b   ; la columna, mas la velocidad
	add hl,de			;671e
	ld (0d262h),hl		;671f   ; la columna del dado
	ld a,(0d26ch)		;6722   ; cuantos botes lleva
	bit 1,a		;6725
	ret z			;6727
	ex de,hl			;6728
	ld de,00020h		;6729   ; pierde fuerza
	add hl,de			;672c
	jr c,L_6733		;672d
L_672F:
	ld (0d266h),hl		;672f   ; su velocidad de lado
	ret			;6732
L_6733:
	ld hl,00000h		;6733
	jr L_672F		;6736
cae:
	ld de,(0d268h)		;6738   ; su velocidad hacia abajo
	ld a,e			;673c
	or d			;673d
	ret z			;673e
	ld hl,(0d264h)		;673f   ; la linea del dado
	add hl,de			;6742
	ld (0d264h),hl		;6743   ; la linea del dado
	ex de,hl			;6746
	ld de,0002fh		;6747   ; la gravedad
	ld a,(0d26ch)		;674a   ; cuantos botes lleva
	bit 1,a		;674d
	jr nz,L_6756		;674f
	add hl,de			;6751   ; cada vez cae mas deprisa
L_6752:
	ld (0d268h),hl		;6752   ; su velocidad hacia abajo
	ret			;6755
L_6756:
	add hl,de			;6756
	jr nc,L_6752		;6757
	ld hl,00000h		;6759
	jr L_6752		;675c
cambia_de_cara:
	call 0c84eh		;675e   ; un numero al azar de 0 a 255, en A
	and 00fh		;6761
	ld (0d261h),a		;6763   ; la cara del dado
	ret			;6766

; ----------------------------------------------------------------------
; DATOS la_fuerza_del_rebote: La fuerza del rebote
;   0x6767..0x676f  (8 bytes)
DATA_la_fuerza_del_rebote:
	defb 080h,0fch,040h,0fch,000h,0fch,0c0h,0fbh	; 6767  ..@.....

; ----------------------------------------------------------------------
; DATOS la_ficha_del_dado_que_toca: La ficha del dado que toca
;   0x676f..0x6771  (2 bytes)
DATA_la_ficha_del_dado_que_toca:
	defb 000h,000h	; 676f

; ----------------------------------------------------------------------
; DATOS 1_aun_no_ha_sonado: 1: aun no ha sonado
;   0x6771..0x6772  (1 bytes)
DATA_6771:
	defb 001h	; 6771

; ======================================================================
; CODIGO 0x6772..0x67d9  (103 bytes)
; ======================================================================


pinta_los_dados:		; La llama la interrupcion
	xor a			;6772
	ld (067ebh),a		;6773   ; 1: hay dados que pintar
	ld ix,0d200h		;6776   ; las fichas de los dados o de las estrellas
	ld a,006h		;677a
	ld (067d9h),a		;677c   ; seis dados
	ld a,004h		;677f
	ld (0cf38h),a		;6781   ; que mitad de la VRAM
	ld hl,0fa00h		;6784
	call 0c827h		;6787   ; la tabla de sprites
L_678A:
	ld a,(ix+000h)		;678a   ; 0 no hay, 1 en marcha, 2 parado
	or a			;678d
	jr nz,pinta_un_dado		;678e
L_6790:
	ld de,00010h		;6790   ; la ficha siguiente
	add ix,de		;6793
	ld hl,067d9h		;6795   ; cuantos quedan
	dec (hl)			;6798
	jr nz,L_678A		;6799
no_hay_mas_sprites:
	ld a,0d8h		;679b   ; D8: de aqui en adelante, nada
	di			;679d
	out (c),a		;679e
	ei			;67a0
	ret			;67a1
pinta_un_dado:
	ld a,(ix+001h)		;67a2   ; que dibujo ensena
	ld e,a			;67a5
	ld d,000h		;67a6
	ld hl,067dbh		;67a8   ; que dibujo lleva cada cara
	add hl,de			;67ab
	ld e,(hl)			;67ac
	ld a,(ix+005h)		;67ad   ; la linea
	sub 008h		;67b0
	ld l,a			;67b2
	di			;67b3   ; la linea
	out (c),a		;67b4
	ld a,(ix+003h)		;67b6   ; la columna
	sub 008h		;67b9
	ld h,a			;67bb
	out (c),a		;67bc
	ld a,e			;67be
	add a,a			;67bf
	add a,a			;67c0
	ld e,a			;67c1   ; cuatro dibujos por sprite
	out (c),a		;67c2
	xor a			;67c4   ; el color va aparte
	out (c),a		;67c5
	ld a,l			;67c7
	out (c),a		;67c8
	ld a,h			;67ca
	out (c),a		;67cb
	ld a,e			;67cd
	add a,004h		;67ce   ; otro sprite encima, para los puntos
	out (c),a		;67d0
	xor a			;67d2
	out (c),a		;67d3
	ei			;67d5
	jp L_6790		;67d6

; ----------------------------------------------------------------------
; DATOS cuantos_quedan: Cuantos quedan
;   0x67d9..0x67da  (1 bytes)
DATA_cuantos_quedan:
	defb 000h	; 67d9

; ----------------------------------------------------------------------
; DATOS cuantos_lleva: Cuantos lleva
;   0x67da..0x67db  (1 bytes)
DATA_cuantos_lleva:
	defb 000h	; 67da

; ----------------------------------------------------------------------
; DATOS el_dibujo_de_cada_cara_del_dado: El dibujo de cada cara del dado
;   0x67db..0x67eb  (16 bytes)
DATA_el_dibujo_de_cada_cara_del_dado:
	defb 000h,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh	; 67db  ................

; ----------------------------------------------------------------------
; DATOS 1_hay_dados_que_pintar: 1: hay dados que pintar
;   0x67eb..0x67ec  (1 bytes)
DATA_67EB:
	defb 000h	; 67eb

; ======================================================================
; CODIGO 0x67ec..0x6875  (137 bytes)
; ======================================================================


final:		; El dibujo del que ha ganado y el texto, que va subiendo
	ld hl,06a7dh		;67ec   ; los colores de la partida
	call 0c82dh		;67ef   ; baja los colores de HL hasta el negro
	call 00f87h		;67f2   ; calla
	ld hl,06930h		;67f5   ; la orden que borra la pantalla
	call 0c806h		;67f8   ; da al VDP la orden de 15 bytes de HL
	ld a,(0d0c1h)		;67fb   ; que heroe es
	ld de,06928h		;67fe   ; el dibujo del final de cada heroe
	call 0c866h		;6801   ; HL = la entrada A de la lista de direcciones DE
	ld c,l			;6804   ; el dibujo que le toca a cada heroe
	ld a,h			;6805
	ld b,001h		;6806
	call pon_la_escena		;6808
	ld a,001h		;680b
	ld (0cf55h),a		;680d   ; 1: sin animaciones (F2)
	call 0c85ah		;6810   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,06878h		;6813   ; la orden que coloca el dibujo del final
	call 0c806h		;6816   ; da al VDP la orden de 15 bytes de HL
	ld a,(0d0c1h)		;6819   ; el texto 14 y siguientes: el final de cada uno
	add a,014h		;681c
	ld de,(0a800h)		;681e   ; los textos: primero, la lista
	call 0c866h		;6822   ; HL = la entrada A de la lista de direcciones DE
	call escribe_el_final		;6825
	ld de,(0d0c1h)		;6828   ; hasta donde sube el de cada uno
	ld hl,0693fh		;682c   ; hasta donde sube cada texto
	call byte_de_la_tabla		;682f
	ld (06943h),a		;6832   ; hasta donde sube este
	ld bc,(00007h)		;6835   ; puerto de escritura del VDP
	inc c			;6839
	di			;683a
	ld a,080h		;683b   ; registro 0: modo de pantalla
	out (c),a		;683d
	ld a,093h		;683f   ; registro 19: en que linea salta el aviso
	out (c),a		;6841
	ei			;6843
	call 0c86ch		;6844   ; con acarreo si el que juega ahora lo lleva el ordenador
	ld a,00dh		;6847   ; el final malo, si ha ganado el ordenador
	jr nc,L_684D		;6849
	ld a,00ch		;684b   ; musica del final malo
L_684D:
	call 0c872h		;684d   ; toca lo que diga A y, si es musica, la apunta
	ld hl,06a7dh		;6850   ; colores, poco a poco
	call 0c830h		;6853   ; sube los colores desde lo que haya hasta los de HL
	ld a,001h		;6856
	ld (06875h),a		;6858   ; 1: la interrupcion parte la pantalla
el_texto_sube:
	call espera_un_cuadro		;685b
	ld hl,(06876h)		;685e   ; por donde sube el texto
	ld a,h			;6861
	ld hl,06943h		;6862   ; hasta donde sube este
	cp (hl)			;6865   ; ha llegado: se queda asi para siempre
	jr z,el_texto_sube		;6866
	ld hl,(06876h)		;6868   ; por donde sube el texto
	ld de,0001ch		;686b   ; 28 (dec.): un punto cada nueve cuadros
	add hl,de			;686e
	ld (06876h),hl		;686f   ; por donde sube el texto
	jp el_texto_sube		;6872

; ----------------------------------------------------------------------
; DATOS 1_la_interrupcion_parte_la_pantalla: 1: la interrupcion parte la
;   pantalla
;   0x6875..0x6876  (1 bytes)
DATA_6875:
	defb 000h	; 6875

; ----------------------------------------------------------------------
; DATOS por_donde_sube_el_texto: Por donde sube el texto
;   0x6876..0x6877  (1 bytes)
DATA_por_donde_sube_el_texto:
	defb 000h	; 6876

; ----------------------------------------------------------------------
; DATOS la_linea_del_texto: La linea del texto
;   0x6877..0x6878  (1 bytes)
DATA_la_linea_del_texto:
	defb 000h	; 6877

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_el_dibujo_del: La orden que coloca el dibujo del
;   final
;   0x6878..0x6887  (15 bytes)
DATA_la_orden_que_coloca_el_dibujo_del:
	defb 000h,000h,000h,000h,000h,000h,000h,001h,000h,001h,000h,001h,000h,000h,0c0h	; 6878  ...............

; ======================================================================
; CODIGO 0x6887..0x6928  (161 bytes)
; ======================================================================


con_aviso_de_linea:		; Tampoco la llama nadie
	ld a,(0f3dfh)		;6887   ; copia del registro 0 del VDP
	and 0efh		;688a
	jr L_6895		;688c
sin_aviso_de_linea:
	ld a,(0f3dfh)		;688e   ; copia del registro 0 del VDP
	or 010h		;6891
escribe_r0:
	ld c,000h		;6893
L_6895:
	ld (0f3dfh),a		;6895   ; copia del registro 0 del VDP
	ld e,080h		;6898
	di			;689a
	ld bc,(00007h)		;689b   ; puerto de escritura del VDP
	inc c			;689f
	out (c),a		;68a0
	out (c),e		;68a2
	ei			;68a4
	ret			;68a5
escribe_el_final:		; Como la biblioteca, pero sin cuadro: a una pagina que no se ve
	ld (0cf7fh),hl		;68a6   ; por donde va el texto
	xor a			;68a9
	ld (0cf89h),a		;68aa   ; la columna donde va
	inc a			;68ad   ; la segunda pagina
	ld (0cf8ch),a		;68ae   ; en que pagina
	ld a,0c8h		;68b1   ; empieza en la linea 200
	ld (0cf8bh),a		;68b3   ; la linea donde va
L_68B6:
	ld hl,(0cf7fh)		;68b6   ; por donde va el texto
	ld a,(hl)			;68b9
	cp 0ffh		;68ba
	ret z			;68bc
	ld b,a			;68bd
	inc hl			;68be
	ld (0cf7fh),hl		;68bf   ; por donde va el texto
	cp 040h		;68c2   ; @: linea nueva
	jp z,linea_del_final		;68c4
	sub 020h		;68c7
	cp 060h		;68c9
	jr c,L_68CF		;68cb
	sub 020h		;68cd   ; las japonesas, 20 mas abajo
L_68CF:
	ld c,a			;68cf
	and 01fh		;68d0
	rlca			;68d2
	rlca			;68d3
	rlca			;68d4
	ld (0cf85h),a		;68d5   ; la orden que pinta una letra: su columna en la lamina
	ld a,c			;68d8
	and 0e0h		;68d9
	rrca			;68db
	rrca			;68dc
	add a,0c0h		;68dd
	ld (0cf87h),a		;68df   ; su linea en la lamina
	ld a,b			;68e2
	cp 0deh		;68e3
	jr z,dakuten_del_final		;68e5
	cp 0dfh		;68e7
	jr nz,L_68FB		;68e9
dakuten_del_final:
	ld a,(0cf83h)		;68eb   ; la columna de la letra anterior
	ld (0cf89h),a		;68ee   ; la columna donde va
	ld a,(0cf84h)		;68f1   ; la linea de la letra anterior
	ld (0cf8bh),a		;68f4   ; la linea donde va
	ld a,098h		;68f7
	jr L_68FD		;68f9
L_68FB:
	ld a,0d0h		;68fb
L_68FD:
	ld (0cf93h),a		;68fd   ; D0: copia por bytes; 98: sin tapar
	ld hl,0cf85h		;6900   ; la orden que pinta una letra: su columna en la lamina
	call 0c806h		;6903   ; da al VDP la orden de 15 bytes de HL
	ld a,(0cf8bh)		;6906   ; la linea donde va
	ld (0cf84h),a		;6909   ; la linea de la letra anterior
	ld a,(0cf89h)		;690c   ; la columna donde va
	ld (0cf83h),a		;690f   ; la columna de la letra anterior
	add a,008h		;6912
	ld (0cf89h),a		;6914   ; la columna donde va
	jp L_68B6		;6917
linea_del_final:
	ld hl,0cf89h		;691a   ; la columna donde va
	ld (hl),000h		;691d
	inc hl			;691f
	inc hl			;6920
	ld a,(hl)			;6921
	add a,008h		;6922
	ld (hl),a			;6924
	jp L_68B6		;6925

; ----------------------------------------------------------------------
; DATOS el_dibujo_del_final_de_cada_heroe: El dibujo del final de cada heroe
;   0x6928..0x6930  (8 bytes)
DATA_el_dibujo_del_final_de_cada_heroe:
	defb 000h,00dh,001h,00dh,000h,00eh,001h,00eh	; 6928  ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_pantalla: La orden que borra la pantalla
;   0x6930..0x693f  (15 bytes)
DATA_la_orden_que_borra_la_pantalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,0c0h,000h,000h,000h,0c0h	; 6930  ...............

; ----------------------------------------------------------------------
; DATOS hasta_donde_sube_cada_texto: Hasta donde sube cada texto
;   0x693f..0x6943  (4 bytes)
DATA_hasta_donde_sube_cada_texto:
	defb 0e0h,0c8h,0d8h,0d0h	; 693f

; ----------------------------------------------------------------------
; DATOS hasta_donde_sube_este: Hasta donde sube este
;   0x6943..0x6944  (1 bytes)
DATA_hasta_donde_sube_este:
	defb 000h	; 6943

; ======================================================================
; CODIGO 0x6944..0x6a0d  (201 bytes)
; ======================================================================


prepara_el_fundido:		; Nadie la llama en este disco: es de los finales de los otros dos
	ld de,0d690h		;6944   ; los colores a los que se va
	ld bc,00020h		;6947   ; 32 bytes de colores
	ldir		;694a   ; 32 bytes
	ld a,001h		;694c   ; primero, el verde
	ld (0cf4eh),a		;694e   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,015h		;6951   ; 21 cambios
	ld (0cf4fh),a		;6953   ; cambios que faltan del fundido
	ld a,004h		;6956   ; cada cuatro cuadros
	ld (0cf50h),a		;6958   ; cuadros hasta el cambio siguiente
	ret			;695b
fundido_de_fondo:		; Un paso del fundido, sin parar lo demas. Aqui no la llama nadie
	ld hl,0cf4dh		;695c   ; 1: hay colores que pasar al VDP
L_695F:
	ld a,(hl)			;695f
	or a			;6960   ; los colores anteriores aun no estan puestos
	jr nz,L_695F		;6961
	ld hl,0cf50h		;6963   ; cuadros hasta el cambio siguiente
	dec (hl)			;6966   ; aun no toca
	ret nz			;6967
	ld a,(06a0dh)		;6968   ; cada cuantos cuadros cambia
	ld (hl),a			;696b
	ld hl,0cf4fh		;696c   ; cambios que faltan del fundido
	dec (hl)			;696f
	ld hl,0d670h		;6970   ; los colores que se estan viendo
	ld de,0d690h		;6973   ; los colores a los que se va
	ld a,(0cf4eh)		;6976   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	bit 0,a		;6979   ; bit 0: el verde
	jp nz,L_6989		;697b
	bit 1,a		;697e   ; bit 1: el rojo
	jp nz,L_69B3		;6980
	bit 2,a		;6983   ; bit 2: el azul
	jp nz,L_69E2		;6985
	ret			;6988
L_6989:
	inc hl			;6989
	inc de			;698a
	exx			;698b
	ld b,010h		;698c
un_verde:
	exx			;698e
	ld a,(de)			;698f   ; el que tiene que haber
	and 00fh		;6990
	ld c,a			;6992
	ld a,(hl)			;6993   ; y el que hay
	and 00fh		;6994
	cp c			;6996
	jr z,L_69A0		;6997
	jr c,L_699E		;6999
	dec a			;699b
	jr guarda_el_verde		;699c
L_699E:
	inc a			;699e
guarda_el_verde:
	ld (hl),a			;699f
L_69A0:
	inc hl			;69a0
	inc hl			;69a1
	inc de			;69a2
	inc de			;69a3
	exx			;69a4
	djnz un_verde		;69a5
	exx			;69a7
	ld a,002h		;69a8
	ld (0cf4eh),a		;69aa   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;69ad
	ld (0cf4dh),a		;69af   ; 1: hay colores que pasar al VDP
	ret			;69b2
L_69B3:
	exx			;69b3
	ld b,010h		;69b4
un_rojo:
	exx			;69b6
	ld a,(de)			;69b7   ; el que tiene que haber
	and 0f0h		;69b8
	ld c,a			;69ba
	ld a,(hl)			;69bb   ; y el que hay
	and 0f0h		;69bc
	cp c			;69be
	jr z,L_69CF		;69bf
	jr c,L_69C7		;69c1
	sub 010h		;69c3
	jr guarda_el_rojo		;69c5
L_69C7:
	add a,010h		;69c7
guarda_el_rojo:
	ld c,a			;69c9
	ld a,(hl)			;69ca
	and 00fh		;69cb
	or c			;69cd
	ld (hl),a			;69ce
L_69CF:
	inc hl			;69cf
	inc hl			;69d0
	inc de			;69d1
	inc de			;69d2
	exx			;69d3
	djnz un_rojo		;69d4
	exx			;69d6
	ld a,004h		;69d7
	ld (0cf4eh),a		;69d9   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;69dc
	ld (0cf4dh),a		;69de   ; 1: hay colores que pasar al VDP
	ret			;69e1
L_69E2:
	exx			;69e2
	ld b,010h		;69e3
un_azul:
	exx			;69e5
	ld a,(de)			;69e6   ; el que tiene que haber
	and 00fh		;69e7
	ld c,a			;69e9
	ld a,(hl)			;69ea   ; y el que hay
	and 00fh		;69eb
	cp c			;69ed
	jr z,L_69FC		;69ee
	jr c,L_69F5		;69f0
	dec a			;69f2
	jr guarda_el_azul		;69f3
L_69F5:
	inc a			;69f5
guarda_el_azul:
	ld c,a			;69f6
	ld a,(hl)			;69f7
	and 0f0h		;69f8
	or c			;69fa
	ld (hl),a			;69fb
L_69FC:
	inc hl			;69fc
	inc hl			;69fd
	inc de			;69fe
	inc de			;69ff
	exx			;6a00
	djnz un_azul		;6a01
	exx			;6a03
	ld a,001h		;6a04
	ld (0cf4eh),a		;6a06   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld (0cf4dh),a		;6a09   ; 1: hay colores que pasar al VDP
	ret			;6a0c

; ----------------------------------------------------------------------
; DATOS cada_cuantos_cuadros_cambia: Cada cuantos cuadros cambia
;   0x6a0d..0x6a0e  (1 bytes)
DATA_cada_cuantos_cuadros_cambia:
	defb 004h	; 6a0d

; ----------------------------------------------------------------------
; DATOS las_fichas_de_los_cuatro: Las fichas de los cuatro
;   0x6a0e..0x6a16  (8 bytes)
DATA_las_fichas_de_los_cuatro:
	defb 000h,0d0h,030h,0d0h,060h,0d0h,090h,0d0h	; 6a0e  ..0.`...

; ----------------------------------------------------------------------
; DATOS guardas: «Guardas?»
;   0x6a16..0x6a21  (11 bytes)
DATA_guardas:
	defb 053h,041h,056h,045h,09ch,0efh,09dh,096h,03fh,02ah,0ffh	; 6a16  SAVE....?*.

; ----------------------------------------------------------------------
; DATOS quita_la_proteccion: «Quita la proteccion»
;   0x6a21..0x6a45  (36 bytes)
DATA_quita_la_proteccion:
	defb 0d7h,0b2h,0c4h,0cch,0dfh,0dbh,0c3h,0b8h,0c4h,086h,020h,0eah,09dh,0deh,09ch,0e3h	; 6a21  .......... .....
	defb 040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h,0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh	; 6a31  @........ ......
	defb 09bh,092h,0a1h,0ffh	; 6a41

; ----------------------------------------------------------------------
; DATOS mete_el_disco: «Mete el disco»
;   0x6a45..0x6a63  (30 bytes)
DATA_mete_el_disco:
	defb 044h,049h,053h,04bh,031h,086h,020h,092h,0fah,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh	; 6a45  DISK1. ...@.....
	defb 0b7h,0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh	; 6a55  ... ..........

; ----------------------------------------------------------------------
; DATOS la_ficha_de_un_dado_al_salir: La ficha de un dado, al salir
;   0x6a63..0x6a66  (3 bytes)
DATA_la_ficha_de_un_dado_al_salir:
	defb 001h,000h,000h	; 6a63

; ----------------------------------------------------------------------
; DATOS su_columna_6A66: Su columna
;   0x6a66..0x6a68  (2 bytes)
DATA_su_columna_6A66:
	defb 0e8h,000h	; 6a66

; ----------------------------------------------------------------------
; DATOS su_linea_6A68: Su linea
;   0x6a68..0x6a69  (1 bytes)
DATA_su_linea_6A68:
	defb 0a0h	; 6a68

; ----------------------------------------------------------------------
; DATOS su_velocidad_de_lado: Su velocidad de lado
;   0x6a69..0x6a6b  (2 bytes)
DATA_su_velocidad_de_lado:
	defb 020h,0feh	; 6a69

; ----------------------------------------------------------------------
; DATOS su_velocidad_hacia_abajo: Su velocidad hacia abajo
;   0x6a6b..0x6a6d  (2 bytes)
DATA_su_velocidad_hacia_abajo:
	defb 000h,0fah	; 6a6b

; ----------------------------------------------------------------------
; DATOS su_suelo: Su suelo
;   0x6a6d..0x6a7d  (16 bytes)
DATA_su_suelo:
	defb 088h,002h,000h,0ffh,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,000h	; 6a6d  ................

; ----------------------------------------------------------------------
; DATOS los_colores_de_la_partida: Los colores de la partida
;   0x6a7d..0x6abc  (63 bytes)
DATA_los_colores_de_la_partida:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h,070h,005h	; 6a7d  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 6a8d  q.p. .Q.r.3.U.w.
	defb 000h,000h,010h,000h,020h,001h,031h,002h,042h,003h,053h,004h,064h,005h,075h,006h	; 6a9d  .... .1.B.S.d.u.
	defb 000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h,000h,000h,000h,0c0h	; 6aad  ....H..... ....

; ----------------------------------------------------------------------
; DATOS la_columna_del_enemigo_en_la_lamina: La columna del enemigo en la
;   lamina
;   0x6abc..0x6abe  (2 bytes)
DATA_la_columna_del_enemigo_en_la_lamina:
	defb 000h,000h	; 6abc

; ----------------------------------------------------------------------
; DATOS su_linea_6ABE: Su linea
;   0x6abe..0x6acb  (13 bytes)
DATA_su_linea_6ABE:
	defb 000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h,000h,000h,0d0h	; 6abe  ......8.X....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_muneco: La orden que pinta el muneco
;   0x6acb..0x6acd  (2 bytes)
DATA_la_orden_que_pinta_el_muneco:
	defb 0e0h,000h	; 6acb

; ----------------------------------------------------------------------
; DATOS que_heroe: Que heroe
;   0x6acd..0x6acf  (2 bytes)
DATA_que_heroe:
	defb 000h,003h	; 6acd

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va: La columna donde va
;   0x6acf..0x6ad1  (2 bytes)
DATA_la_columna_donde_va:
	defb 0c0h,000h	; 6acf

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va: La linea donde va
;   0x6ad1..0x6ada  (9 bytes)
DATA_la_linea_donde_va:
	defb 030h,002h,010h,000h,010h,000h,000h,000h,098h	; 6ad1  0........

; ----------------------------------------------------------------------
; DATOS la_orden_que_ensena_la_ventana: La orden que ensena la ventana
;   0x6ada..0x6ae9  (15 bytes)
DATA_la_orden_que_ensena_la_ventana:
	defb 090h,000h,000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h,0d0h	; 6ada  ....H...p.p....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_muneco_de: La orden que pinta el muneco de otro
;   0x6ae9..0x6aeb  (2 bytes)
DATA_la_orden_que_pinta_el_muneco_de:
	defb 0e0h,000h	; 6ae9

; ----------------------------------------------------------------------
; DATOS que_heroe_6AEB: Que heroe
;   0x6aeb..0x6aed  (2 bytes)
DATA_que_heroe_6AEB:
	defb 000h,003h	; 6aeb

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va_6AED: La columna donde va
;   0x6aed..0x6aef  (2 bytes)
DATA_la_columna_donde_va_6AED:
	defb 0c0h,000h	; 6aed

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va_6AEF: La linea donde va
;   0x6aef..0x6b08  (25 bytes)
DATA_la_linea_donde_va_6AEF:
	defb 030h,002h,010h,000h,010h,000h,000h,000h,098h,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6aef  0...............
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 6aff  .........

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_heroes: Los nombres de los heroes
;   0x6b08..0x6b3e  (54 bytes)
DATA_los_nombres_de_los_heroes:
	defb 018h,06bh,01eh,06bh,023h,06bh,028h,06bh,02eh,06bh,033h,06bh,038h,06bh,03eh,06bh	; 6b08  .k.k#k(k.k3k8k>k
	defb 0f8h,08dh,093h,0ebh,0deh,0ffh,09fh,093h,09fh,093h,0ffh,09fh,0fdh,099h,0fdh,0ffh	; 6b18  ................
	defb 094h,0fdh,09ch,08eh,093h,0ffh,0e1h,08eh,093h,0fbh,0ffh,09ah,093h,0f2h,092h,0ffh	; 6b28  ................
	defb 0f6h,093h,096h,0deh,092h,0ffh	; 6b38

; ----------------------------------------------------------------------
; DATOS vacio: «Vacio»
;   0x6b3e..0x6b43  (5 bytes)
DATA_vacio:
	defb 0f3h,093h,096h,098h,0ffh	; 6b3e

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   trozos del fundido, de los dibujos de los dados y de otros dibujos
;   0x6b43..0x8000  (5309 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 000h,000h,000h,000h,039h,07fh,07fh,0ffh,0ffh,07fh,03fh,03fh,01fh,00fh,000h,000h	; 6b43  ....9.....??....
	defb 000h,000h,000h,0f0h,0f8h,0fch,0fch,0feh,0feh,0feh,0feh,0feh,09ch,000h,000h,000h	; 6b53  ................
	defb 000h,006h,01fh,03fh,03fh,03fh,01fh,00fh,007h,000h,01ch,07eh,07ch,038h,000h,000h	; 6b63  ...???.....~|8..
	defb 030h,0fch,0feh,0feh,0feh,0feh,0fch,0fch,018h,000h,000h,038h,07ch,07ch,018h,000h	; 6b73  0..........8||..
	defb 0cbh,057h,0c2h,0e2h,069h,0c9h,023h,013h,0d9h,006h,010h,0d9h,01ah,0e6h,00fh,04fh	; 6b83  .W..i.#........O
	defb 07eh,0e6h,00fh,0b9h,028h,007h,038h,003h,03dh,018h,001h,03ch,077h,023h,023h,013h	; 6b93  ~...(.8.=..<w##.
	defb 013h,0d9h,010h,0e7h,0d9h,03eh,002h,032h,04eh,0cfh,03eh,001h,032h,04dh,0cfh,0c9h	; 6ba3  .....>.2N.>.2M..
	defb 0d9h,006h,010h,0d9h,01ah,0e6h,0f0h,04fh,07eh,0e6h,0f0h,0b9h,028h,00eh,038h,004h	; 6bb3  .......O~...(.8.
	defb 0d6h,010h,018h,002h,0c6h,010h,04fh,07eh,0e6h,00fh,0b1h,077h,023h,023h,013h,013h	; 6bc3  ......O~...w##..
	defb 0d9h,010h,0e0h,0d9h,03eh,004h,032h,04eh,0cfh,03eh,001h,032h,04dh,0cfh,0c9h,0d9h	; 6bd3  ....>.2N.>.2M...
	defb 006h,010h,0d9h,01ah,0e6h,00fh,04fh,07eh,0e6h,00fh,0b9h,028h,00ch,038h,003h,03dh	; 6be3  ......O~...(.8.=
	defb 018h,001h,03ch,04fh,07eh,0e6h,0f0h,0b1h,077h,023h,023h,013h,013h,060h,0c0h,080h	; 6bf3  ..<O~...w##..`..
	defb 000h,000h,000h,000h,000h,000h,001h,001h,000h,00dh,00dh,000h,001h,001h,000h,000h	; 6c03  ................
	defb 000h,000h,000h,000h,000h,000h,080h,080h,000h,0b0h,0b0h,000h,080h,080h,000h,000h	; 6c13  ................
	defb 000h,000h,000h,000h,001h,003h,006h,00eh,01fh,032h,032h,01fh,00eh,006h,003h,001h	; 6c23  .........22.....
	defb 000h,000h,000h,000h,080h,0c0h,060h,070h,0f8h,04ch,04ch,0f8h,070h,060h,0c0h,080h	; 6c33  ......`p.LL.p`..
	defb 000h,000h,000h,000h,000h,001h,001h,000h,000h,018h,018h,006h,006h,001h,001h,000h	; 6c43  ................
	defb 000h,000h,000h,000h,000h,080h,080h,060h,060h,018h,018h,000h,000h,080h,080h,000h	; 6c53  .......``.......
	defb 000h,000h,000h,000h,001h,002h,006h,00fh,01fh,027h,027h,019h,009h,006h,002h,001h	; 6c63  .........''.....
	defb 000h,000h,000h,000h,080h,040h,060h,090h,098h,0e4h,0e4h,0f8h,0f0h,060h,040h,080h	; 6c73  .....@`......`@.
	defb 000h,000h,000h,000h,000h,000h,001h,001h,010h,008h,004h,012h,011h,005h,005h,001h	; 6c83  ................
	defb 001h,001h,000h,000h,000h,000h,080h,080h,008h,010h,020h,050h,080h,050h,000h,040h	; 6c93  .......... P.P.@
	defb 000h,000h,000h,001h,003h,007h,00eh,01eh,02fh,037h,03bh,02dh,02eh,03ah,01ah,00eh	; 6ca3  ......../7;-.:..
	defb 006h,002h,000h,080h,0c0h,0e0h,070h,078h,0f0h,0e8h,0d8h,0a8h,078h,0a8h,0f0h,0a0h	; 6cb3  ......px....x...
	defb 0c0h,080h,001h,003h,001h,009h,003h,021h,00ah,004h,028h,010h,020h,000h,002h,000h	; 6cc3  .......!..(. ...
	defb 000h,000h,000h,000h,040h,000h,050h,080h,050h,020h,010h,048h,000h,000h,000h,000h	; 6cd3  ....@.P.P .H....
	defb 000h,000h,002h,004h,00eh,016h,03ch,01eh,035h,03bh,017h,02fh,01fh,01fh,00dh,007h	; 6ce3  ......<.5;./....
	defb 003h,001h,080h,0c0h,0a0h,0f0h,0a8h,078h,0a8h,0d8h,0e8h,0b0h,0f8h,0f0h,0e0h,0c0h	; 6cf3  .......x........
	defb 080h,000h,000h,000h,001h,000h,008h,020h,010h,008h,014h,002h,015h,001h,015h,001h	; 6d03  ....... ........
	defb 005h,001h,000h,000h,000h,000h,000h,020h,008h,010h,0a0h,050h,080h,070h,000h,040h	; 6d13  ....... ...P.p.@
	defb 000h,000h,001h,003h,006h,00fh,017h,01fh,02fh,037h,02bh,03dh,02ah,03eh,00ah,00eh	; 6d23  ......../7+=*>..
	defb 002h,002h,000h,080h,0c0h,0e0h,0f0h,0d8h,0f0h,0e8h,058h,0a8h,078h,088h,0f0h,0a0h	; 6d33  ..........X.x...
	defb 0c0h,080h,000h,000h,002h,000h,00ah,001h,00ah,004h,008h,010h,001h,001h,000h,000h	; 6d43  ................
	defb 000h,000h,080h,080h,080h,0a0h,0a0h,088h,048h,020h,010h,008h,080h,080h,000h,000h	; 6d53  ........H ......
	defb 000h,000h,001h,003h,005h,00fh,015h,01eh,015h,01bh,017h,00fh,01eh,00eh,007h,003h	; 6d63  ................
	defb 001h,000h,040h,060h,070h,058h,05ch,074h,0b4h,0dch,0ech,0f4h,078h,070h,0e0h,0c0h	; 6d73  ..@`pX\t....xp..
	defb 080h,000h,000h,000h,000h,000h,000h,000h,000h,00dh,00dh,000h,000h,000h,000h,000h	; 6d83  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h,0b0h,000h,000h,000h,000h,000h	; 6d93  ................
	defb 000h,000h,000h,000h,001h,003h,007h,00fh,01fh,032h,032h,01fh,00fh,007h,003h,001h	; 6da3  .........22.....
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0f8h,04ch,04ch,0f8h,0f0h,0e0h,0c0h,080h	; 6db3  .........LL.....
	defb 000h,000h,000h,000h,000h,000h,001h,001h,000h,00ch,00ch,000h,001h,001h,000h,000h	; 6dc3  ................
	defb 000h,000h,000h,000h,000h,000h,080h,080h,000h,030h,030h,000h,080h,080h,000h,000h	; 6dd3  .........00.....
	defb 000h,000h,000h,000h,001h,003h,006h,00eh,01fh,033h,033h,01fh,00eh,006h,003h,001h	; 6de3  .........33.....
	defb 000h,000h,000h,000h,080h,0c0h,060h,070h,0f8h,0cch,0cch,0f8h,070h,0f0h,0f8h,0fch	; 6df3  ......`p....p...
	defb 0fch,098h,090h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00dh	; 6e03  ................
	defb 00dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h	; 6e13  ................
	defb 0b0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,00fh,01fh,032h	; 6e23  ...............2
	defb 032h,01fh,00fh,007h,003h,001h,000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0f8h,04ch	; 6e33  2..............L
	defb 04ch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,001h,001h,000h,00ch	; 6e43  L...............
	defb 00ch,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,030h	; 6e53  ...............0
	defb 030h,000h,080h,080h,000h,000h,000h,000h,000h,000h,001h,003h,006h,00eh,01fh,033h	; 6e63  0..............3
	defb 033h,01fh,00eh,006h,003h,001h,000h,000h,000h,000h,080h,0c0h,060h,070h,0f8h,0cch	; 6e73  3...........`p..
	defb 0cch,0f8h,070h,060h,0c0h,080h,000h,000h,000h,000h,000h,000h,001h,001h,000h,00dh	; 6e83  ..p`............
	defb 00dh,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,0b0h	; 6e93  ................
	defb 0b0h,000h,080h,080h,000h,000h,000h,000h,000h,000h,001h,003h,006h,00eh,01fh,032h	; 6ea3  ...............2
	defb 032h,01fh,00eh,006h,003h,001h,000h,000h,000h,000h,080h,0c0h,060h,070h,0f8h,04ch	; 6eb3  2...........`p.L
	defb 04ch,0f8h,070h,060h,0c0h,080h,000h,000h,000h,000h,000h,001h,001h,000h,000h,018h	; 6ec3  L.p`............
	defb 018h,006h,006h,001h,001h,000h,000h,000h,000h,000h,000h,080h,080h,060h,060h,018h	; 6ed3  .............``.
	defb 018h,000h,000h,080h,080h,000h,000h,000h,000h,000h,001h,002h,006h,00fh,01fh,027h	; 6ee3  ...............'
	defb 027h,019h,009h,006h,002h,001h,000h,000h,000h,000h,080h,040h,060h,090h,098h,0e4h	; 6ef3  '..........@`...
	defb 0e4h,0f8h,0f0h,060h,040h,080h,000h,000h,000h,000h,000h,000h,001h,001h,010h,008h	; 6f03  ...`@...........
	defb 004h,012h,011h,005h,005h,001h,001h,001h,000h,000h,000h,000h,080h,080h,008h,010h	; 6f13  ................
	defb 020h,050h,080h,050h,000h,040h,000h,000h,000h,001h,003h,007h,00eh,01eh,02fh,037h	; 6f23   P.P.@......../7
	defb 03bh,02dh,02eh,03ah,01ah,00eh,006h,002h,000h,080h,0c0h,0e0h,070h,078h,0f0h,0e8h	; 6f33  ;-.:........px..
	defb 0d8h,0a8h,078h,0a8h,0f0h,0a0h,0c0h,080h,001h,003h,001h,009h,003h,021h,00ah,004h	; 6f43  ..x..........!..
	defb 028h,010h,020h,000h,002h,000h,000h,000h,000h,000h,040h,000h,050h,080h,050h,020h	; 6f53  (. .......@.P.P 
	defb 010h,048h,000h,000h,000h,000h,000h,000h,002h,004h,00eh,016h,03ch,01eh,035h,03bh	; 6f63  .H..........<.5;
	defb 017h,02fh,01fh,01fh,00dh,007h,003h,001h,080h,0c0h,0a0h,0f0h,0a8h,078h,0a8h,0d8h	; 6f73  ./...........x..
	defb 0e8h,0b0h,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,001h,000h,008h,020h,010h,008h	; 6f83  ............. ..
	defb 014h,002h,015h,001h,015h,001h,005h,001h,000h,000h,000h,000h,000h,020h,008h,010h	; 6f93  ............. ..
	defb 0a0h,050h,080h,070h,000h,040h,000h,000h,001h,003h,006h,00fh,017h,01fh,02fh,037h	; 6fa3  .P.p.@......../7
	defb 02bh,03dh,02ah,03eh,00ah,00eh,002h,002h,000h,080h,0c0h,0e0h,0f0h,0d8h,0f0h,0e8h	; 6fb3  +=*>............
	defb 058h,0a8h,078h,088h,0f0h,0a0h,0c0h,080h,000h,000h,002h,000h,00ah,001h,00ah,004h	; 6fc3  X.x.............
	defb 008h,010h,001h,001h,000h,000h,000h,000h,080h,080h,080h,0a0h,0a0h,088h,048h,020h	; 6fd3  ..............H 
	defb 010h,008h,080h,080h,000h,000h,000h,000h,001h,003h,005h,00fh,015h,01eh,015h,01bh	; 6fe3  ................
	defb 017h,00fh,01eh,00eh,007h,003h,001h,000h,040h,060h,070h,058h,05ch,074h,0b4h,0dch	; 6ff3  ........@`pX\t..
	defb 0ech,0f4h,078h,070h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,00dh	; 7003  ..xp............
	defb 00dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0b0h	; 7013  ................
	defb 0b0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,007h,00fh,01fh,032h	; 7023  ...............2
	defb 032h,01fh,00fh,007h,003h,001h,000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0f8h,04ch	; 7033  2..............L
	defb 04ch,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,001h,001h,000h,00ch	; 7043  L...............
	defb 00ch,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,030h	; 7053  ...............0
	defb 030h,000h,080h,080h,000h,000h,000h,000h,000h,000h,001h,003h,006h,00eh,01fh,033h	; 7063  0..............3
	defb 033h,01fh,00eh,006h,003h,001h,000h,000h,000h,000h,080h,0c0h,060h,070h,0f8h,0cch	; 7073  3...........`p..
	defb 0cch,0f8h,070h,060h,0c0h,080h,000h,000h,000h,000h,000h,000h,001h,001h,000h,00dh	; 7083  ..p`............
	defb 00dh,000h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,0b0h	; 7093  ................
	defb 0b0h,000h,080h,080h,000h,000h,000h,000h,000h,000h,001h,003h,006h,00eh,01fh,032h	; 70a3  ...............2
	defb 032h,01fh,00eh,006h,003h,001h,000h,000h,000h,000h,080h,0c0h,060h,070h,0f8h,04ch	; 70b3  2...........`p.L
	defb 04ch,0f8h,070h,060h,0c0h,080h,000h,000h,000h,000h,000h,001h,001h,000h,000h,018h	; 70c3  L.p`............
	defb 018h,006h,006h,001h,001h,000h,000h,000h,000h,000h,000h,080h,080h,060h,060h,018h	; 70d3  .............``.
	defb 018h,000h,000h,080h,080h,000h,000h,000h,000h,000h,001h,002h,006h,00fh,01fh,027h	; 70e3  ...............'
	defb 027h,019h,009h,006h,002h,001h,000h,000h,000h,000h,080h,040h,060h,090h,098h,0e4h	; 70f3  '..........@`...
	defb 0e4h,0f8h,0f0h,060h,040h,080h,000h,000h,000h,000h,000h,000h,001h,001h,010h,008h	; 7103  ...`@...........
	defb 004h,012h,011h,005h,005h,001h,001h,001h,000h,000h,000h,000h,080h,080h,008h,010h	; 7113  ................
	defb 020h,050h,080h,050h,000h,040h,000h,000h,000h,001h,003h,007h,00eh,01eh,02fh,037h	; 7123   P.P.@......../7
	defb 03bh,02dh,02eh,03ah,01ah,00eh,006h,002h,000h,080h,0c0h,0e0h,070h,078h,0f0h,0e8h	; 7133  ;-.:........px..
	defb 0d8h,0a8h,078h,0a8h,0f0h,0a0h,0c0h,080h,001h,003h,001h,009h,003h,021h,00ah,004h	; 7143  ..x..........!..
	defb 028h,010h,020h,000h,002h,000h,000h,000h,000h,000h,040h,000h,050h,080h,050h,020h	; 7153  (. .......@.P.P 
	defb 010h,048h,000h,000h,000h,000h,000h,000h,002h,004h,00eh,016h,03ch,01eh,035h,03bh	; 7163  .H..........<.5;
	defb 017h,02fh,01fh,01fh,00dh,007h,003h,001h,080h,0c0h,0a0h,0f0h,0a8h,078h,0a8h,0d8h	; 7173  ./...........x..
	defb 0e8h,0b0h,0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,001h,000h,008h,020h,010h,008h	; 7183  ............. ..
	defb 014h,002h,015h,001h,015h,001h,005h,001h,000h,000h,000h,000h,000h,020h,008h,010h	; 7193  ............. ..
	defb 0a0h,050h,080h,070h,000h,040h,000h,000h,001h,003h,006h,00fh,017h,01fh,02fh,037h	; 71a3  .P.p.@......../7
	defb 02bh,03dh,02ah,03eh,00ah,00eh,002h,002h,000h,080h,0c0h,0e0h,0f0h,0d8h,0f0h,0e8h	; 71b3  +=*>............
	defb 058h,0a8h,078h,088h,0f0h,0a0h,0c0h,080h,000h,000h,002h,000h,00ah,001h,00ah,004h	; 71c3  X.x.............
	defb 008h,010h,001h,001h,000h,000h,000h,000h,080h,080h,080h,0a0h,0a0h,088h,048h,020h	; 71d3  ..............H 
	defb 010h,008h,080h,080h,000h,000h,000h,000h,001h,003h,005h,00fh,015h,01eh,015h,01bh	; 71e3  ................
	defb 017h,00fh,01eh,00eh,007h,003h,001h,000h,040h,060h,070h,058h,05ch,07ch,0cbh,07ch	; 71f3  ........@`pX\|.|
	defb 0c1h,09ch,0c9h,01ch,0cbh,07ch,0cbh,07ch,0c1h,0cbh,07ch,0cbh,07ch,0cbh,022h,022h	; 7203  .....|.|..|.|.""
	defb 032h,022h,017h,0cbh,07ch,0cbh,07ch,0cbh,07ch,0c1h,033h,033h,084h,022h,01ah,02bh	; 7213  2"..|.|.|.33.".+
	defb 016h,06bh,061h,011h,066h,061h,066h,016h,066h,061h,06bh,0b6h,011h,061h,016h,0bbh	; 7223  .ka.faf.fak..a..
	defb 061h,066h,016h,066h,066h,011h,016h,0bbh,0b1h,084h,022h,086h,033h,002h,022h,022h	; 7233  af.ff.....".3.""
	defb 083h,033h,024h,031h,011h,013h,033h,032h,022h,022h,023h,031h,013h,032h,022h,011h	; 7243  .3$1..32""#1.2".
	defb 033h,033h,022h,023h,033h,033h,032h,022h,023h,035h,04fh,044h,0f5h,0f4h,053h,033h	; 7253  33"#332"#5OD..S3
	defb 033h,054h,0f4h,0f5h,0f4h,053h,032h,085h,022h,004h,032h,033h,032h,022h,085h,0bbh	; 7263  3T...S2.".232"..
	defb 001h,01bh,084h,0bbh,004h,0b1h,011h,011h,01bh,084h,0bbh,001h,0b1h,085h,0bbh,084h	; 7273  ................
	defb 022h,088h,011h,003h,033h,033h,032h,083h,022h,004h,02bh,016h,06bh,061h,083h,011h	; 7283  "...332.".+.ka..
	defb 014h,06bh,061h,066h,061h,066h,066h,011h,066h,016h,066h,061h,066h,011h,011h,016h	; 7293  .kafaff.f.faf...
	defb 016h,011h,06bh,0b1h,0b2h,086h,022h,001h,032h,088h,022h,004h,032h,022h,022h,023h	; 72a3  ..k...".2.".2""#
	defb 086h,022h,001h,032h,08ah,022h,00dh,035h,04fh,05fh,044h,045h,033h,022h,023h,035h	; 72b3  .".2.".5O_DE3"#5
	defb 044h,0f5h,04fh,053h,084h,022h,001h,032h,083h,022h,01ah,032h,022h,0cch,0b7h,0cch	; 72c3  D.OS.".2.".2"...
	defb 0b7h,0c1h,07bh,07ch,0cbh,07ch,0cbh,07ch,0cbh,07ch,0cbh,07ch,0cbh,07ch,0cbh,07ch	; 72d3  ..{|.|.|.|.|.|.|
	defb 01ch,0cbh,07ch,0cbh,07ch,084h,022h,08ah,033h,083h,022h,01ch,032h,021h,016h,066h	; 72e3  ..|.|.".3.".2!.f
	defb 011h,016h,0bbh,061h,06bh,061h,016h,061h,011h,011h,016h,0b6h,011h,011h,016h,0b6h	; 72f3  ...aka.a........
	defb 016h,08bh,0b1h,01bh,061h,06bh,061h,0b2h,089h,022h,001h,023h,08ah,022h,001h,023h	; 7303  ....aka..".#.".#
	defb 08fh,022h,009h,035h,04fh,054h,04fh,045h,032h,032h,022h,035h,083h,044h,001h,053h	; 7313  .".5OTOE22"5.D.S
	defb 08bh,022h,001h,035h,083h,044h,001h,053h,083h,022h,008h,033h,054h,0f4h,044h,045h	; 7323  .".5.D.S.".3T.DE
	defb 032h,022h,023h,08ah,022h,002h,037h,054h,088h,044h,002h,04fh,0f4h,084h,044h,003h	; 7333  2"#.".7T.D.O..D.
	defb 045h,073h,032h,091h,022h,001h,032h,088h,022h,005h,044h,0ffh,044h,057h,032h,086h	; 7343  Es2.".2.".D.DW2.
	defb 022h,015h,023h,075h,044h,0ffh,044h,044h,0ffh,045h,054h,04fh,0f4h,045h,054h,045h	; 7353  ".#uD.DD.ETO.ETE
	defb 054h,04fh,0f4h,045h,054h,0ffh,044h,083h,022h,00ah,023h,075h,044h,04fh,0f4h,04fh	; 7363  TO.ET.D.".#uDO.O
	defb 0f4h,044h,057h,032h,083h,022h,017h,044h,044h,055h,044h,044h,055h,044h,044h,023h	; 7373  .DW2.".DDUDDUDD#
	defb 025h,0f4h,0f5h,04fh,053h,032h,022h,023h,023h,054h,0f4h,054h,0f5h,032h,084h,022h	; 7383  %..OS2"##T.T.2."
	defb 001h,023h,083h,022h,018h,032h,022h,023h,023h,037h,054h,04fh,0f4h,055h,044h,045h	; 7393  .#.".2"##7TO.UDE
	defb 0ffh,044h,045h,054h,04fh,0f4h,055h,04fh,0f4h,045h,073h,032h,032h,087h,022h,002h	; 73a3  .DETO.UO.Es22.".
	defb 032h,023h,083h,022h,007h,032h,022h,022h,032h,022h,032h,023h,086h,022h,006h,045h	; 73b3  2#.".2""2"2#.".E
	defb 054h,054h,057h,032h,032h,084h,022h,006h,023h,023h,075h,045h,045h,054h,085h,044h	; 73c3  TTW22.".##uEET.D
	defb 006h,04fh,0f4h,044h,044h,04fh,0f4h,085h,044h,010h,022h,022h,023h,033h,075h,0f5h	; 73d3  .O.DDO..D.""#3u.
	defb 054h,044h,044h,045h,05fh,057h,033h,032h,022h,022h,086h,044h,014h,04fh,0f4h,022h	; 73e3  TDDE_W32"".D.O."
	defb 035h,044h,0f5h,0f4h,053h,033h,022h,022h,035h,04fh,05fh,054h,053h,032h,032h,022h	; 73f3  5D..S3""5O_TS22"
	defb 032h,089h,022h,012h,037h,05fh,055h,04fh,0f4h,04fh,0f4h,044h,044h,04fh,0f4h,044h	; 7403  2.".7_UO.O.DDO.D
	defb 044h,04fh,0f4h,055h,0f5h,073h,087h,022h,010h,023h,022h,023h,022h,023h,023h,022h	; 7413  DO.U.s.".#"#"##"
	defb 022h,032h,033h,033h,022h,022h,032h,022h,032h,084h,022h,014h,0ffh,044h,04fh,057h	; 7423  "233""2"2."..DOW
	defb 033h,022h,022h,032h,023h,022h,022h,033h,075h,0f4h,044h,0ffh,044h,055h,044h,0ffh	; 7433  3""2#""3u.D.DUD.
	defb 088h,044h,004h,0ffh,044h,055h,044h,083h,022h,00ah,033h,075h,044h,04fh,0f4h,0ffh	; 7443  .D..DUD.".3uDO..
	defb 044h,044h,057h,033h,083h,022h,00eh,04fh,0f4h,044h,044h,04fh,0f4h,044h,044h,033h	; 7453  DDW3.".O.DDO.DD3
	defb 05fh,04fh,044h,0f4h,053h,083h,022h,005h,035h,04fh,04fh,054h,053h,086h,022h,001h	; 7463  _OD.S.".5OOTS.".
	defb 023h,086h,022h,012h,037h,054h,044h,055h,044h,055h,044h,045h,054h,044h,04fh,0f4h	; 7473  #.".7TDUDUDETDO.
	defb 044h,044h,055h,044h,045h,073h,086h,022h,012h,032h,023h,033h,022h,033h,033h,032h	; 7483  DDUDEs.".2#3"332
	defb 023h,023h,033h,077h,073h,033h,033h,022h,033h,032h,023h,083h,022h,006h,044h,0ffh	; 7493  ##3ws33"32#.".D.
	defb 044h,057h,072h,023h,084h,022h,005h,032h,027h,075h,044h,0ffh,083h,044h,00eh,0ffh	; 74a3  DWr#.".2'uD..D..
	defb 044h,044h,055h,04fh,0f4h,04fh,0f4h,055h,044h,044h,0ffh,044h,044h,083h,022h,00ah	; 74b3  DDUO.O.UDD.DD.".
	defb 023h,075h,04fh,0f4h,055h,055h,04fh,0f4h,057h,032h,083h,022h,00eh,045h,054h,04fh	; 74c3  #uO.UUO.W2.".ETO
	defb 0f4h,044h,044h,045h,054h,055h,0f4h,054h,054h,044h,052h,083h,022h,001h,035h,083h	; 74d3  .DDETU.TTDR.".5.
	defb 044h,005h,043h,022h,022h,032h,022h,083h,033h,019h,032h,022h,033h,022h,022h,032h	; 74e3  D.C""2".3.2"3""2
	defb 023h,075h,0ffh,044h,0ffh,044h,04fh,0f4h,0ffh,054h,044h,045h,054h,0ffh,044h,0ffh	; 74f3  #u.D.DO..TDET.D.
	defb 044h,057h,033h,083h,022h,017h,032h,022h,023h,037h,073h,037h,077h,077h,033h,037h	; 7503  DW3.".2"#7s7ww37
	defb 077h,077h,055h,057h,077h,077h,073h,037h,073h,032h,022h,023h,022h,083h,044h,00ah	; 7513  wwUWwws7s2"#".D.
	defb 0f5h,073h,037h,073h,022h,022h,037h,073h,037h,05fh,086h,044h,00ah,055h,044h,04fh	; 7523  .s7s""7s7_.D.UDO
	defb 0f4h,044h,044h,04fh,0f4h,044h,055h,083h,044h,005h,022h,022h,032h,033h,075h,086h	; 7533  .DDO.DU.D.""23u.
	defb 044h,013h,057h,033h,023h,022h,022h,044h,04fh,0f4h,044h,044h,04fh,0f4h,044h,0f4h	; 7543  D.W3#""DO.DDO.D.
	defb 044h,0f5h,04fh,04fh,053h,083h,022h,00fh,023h,054h,045h,044h,045h,032h,022h,055h	; 7553  D.OOS.".#TEDE2"U
	defb 033h,035h,05fh,055h,033h,033h,035h,083h,022h,013h,023h,075h,045h,054h,044h,044h	; 7563  35_U335.".#uETDD
	defb 055h,044h,044h,0ffh,044h,04fh,0f4h,044h,045h,054h,044h,057h,032h,085h,022h,012h	; 7573  UDD.DO.DETDW2.".
	defb 023h,075h,057h,075h,055h,055h,077h,075h,055h,055h,044h,0f5h,055h,055h,057h,075h	; 7583  #uWuUUwuUUD.UUWu
	defb 057h,032h,083h,022h,015h,045h,054h,0ffh,04fh,057h,075h,057h,077h,077h,075h,057h	; 7593  W2.".ET.OWuWwwuW
	defb 075h,0f4h,0ffh,045h,054h,0ffh,055h,044h,04fh,0f4h,086h,044h,005h,04fh,0f4h,044h	; 75a3  u..ET.UDO..D.O.D
	defb 055h,0ffh,083h,022h,00ah,023h,075h,0f5h,054h,0ffh,04fh,0f5h,05fh,057h,032h,083h	; 75b3  U..".#u.T.O._W2.
	defb 022h,006h,044h,044h,045h,054h,04fh,0f4h,083h,044h,005h,0ffh,044h,0f5h,045h,032h	; 75c3  ".DDETO..D..D.E2
	defb 083h,022h,00fh,023h,054h,0f5h,0f4h,0f5h,033h,022h,044h,055h,0ffh,044h,04fh,055h	; 75d3  .".#T...3"DU.DOU
	defb 0ffh,0f4h,083h,022h,012h,033h,075h,044h,04fh,0f4h,04fh,0f4h,055h,044h,044h,055h	; 75e3  ...".3uDO.O.UDDU
	defb 044h,044h,04fh,0f4h,044h,04fh,057h,086h,022h,012h,037h,05fh,045h,05fh,04fh,04fh	; 75f3  DDO.DOW.".7_E_OO
	defb 055h,05fh,044h,0ffh,044h,044h,0f4h,0f4h,0f5h,054h,0f5h,073h,083h,022h,084h,044h	; 7603  U_D.DD...T.s.".D
	defb 008h,045h,05fh,045h,055h,055h,054h,0f5h,054h,085h,044h,00fh,04fh,0f4h,044h,044h	; 7613  .E_EUUT.T.D.O.DD
	defb 0ffh,045h,054h,045h,054h,0ffh,044h,044h,04fh,0f4h,044h,083h,022h,002h,037h,05fh	; 7623  .ETET.DDO.D.".7_
	defb 084h,044h,004h,04fh,0f4h,0f5h,073h,083h,022h,020h,04fh,0f4h,04fh,0f4h,044h,044h	; 7633  .D.O..s." O.O.DD
	defb 04fh,0f4h,045h,054h,045h,044h,0f5h,032h,022h,022h,032h,033h,054h,044h,0f4h,045h	; 7643  O.ETED.2""23TD.E
	defb 032h,022h,044h,0ffh,044h,0ffh,044h,044h,055h,045h,083h,022h,012h,027h,05fh,055h	; 7653  2"D.D.DDUE.".'_U
	defb 044h,055h,044h,044h,0ffh,044h,044h,04fh,0f4h,044h,055h,044h,055h,0f5h,072h,085h	; 7663  DUDD.DDO.DUDU.r.
	defb 022h,003h,032h,027h,054h,084h,044h,006h,04fh,044h,045h,054h,044h,055h,084h,044h	; 7673  ".2'T.D.ODETDU.D
	defb 008h,045h,072h,023h,022h,022h,0ffh,044h,055h,084h,044h,002h,0f4h,04fh,084h,044h	; 7683  .Er#"".DU.D..O.D
	defb 025h,055h,044h,0ffh,044h,044h,045h,054h,045h,054h,044h,0ffh,0ffh,044h,045h,054h	; 7693  %UD.DDETETD..DET
	defb 045h,054h,044h,044h,022h,032h,022h,037h,054h,04fh,045h,054h,045h,054h,044h,045h	; 76a3  ETDD"2"7TOETETDE
	defb 073h,022h,023h,022h,044h,055h,084h,044h,01fh,055h,044h,04fh,0f5h,0f4h,04fh,053h	; 76b3  s"#"DU.D.UDO..OS
	defb 032h,032h,022h,022h,035h,044h,0f4h,044h,053h,022h,032h,055h,044h,055h,044h,044h	; 76c3  22""5D.DS"2UDUDD
	defb 0ffh,044h,0ffh,022h,022h,032h,027h,054h,084h,044h,006h,04fh,044h,045h,054h,044h	; 76d3  .D.""2'T.D.ODETD
	defb 055h,084h,044h,003h,045h,072h,023h,085h,022h,005h,027h,05fh,055h,044h,055h,084h	; 76e3  U.D.Er#.".'_UDU.
	defb 044h,001h,0ffh,083h,044h,005h,055h,044h,055h,0f5h,072h,083h,022h,006h,044h,0ffh	; 76f3  D...D.UDU.r.".D.
	defb 04fh,0f4h,04fh,0f4h,084h,044h,033h,04fh,0f4h,04fh,0f4h,0ffh,044h,044h,0f4h,044h	; 7703  O.O..D3O.O..DD.D
	defb 04fh,0f4h,044h,0ffh,044h,044h,0ffh,044h,04fh,0f4h,044h,04fh,044h,022h,023h,023h	; 7713  O.D.DD.DO.DOD"##
	defb 037h,054h,055h,044h,0ffh,044h,044h,055h,045h,073h,032h,032h,022h,044h,044h,04fh	; 7723  7TUD.DDUEs22"DDO
	defb 0f4h,04fh,0f4h,044h,0ffh,045h,044h,04fh,055h,033h,083h,022h,010h,023h,035h,045h	; 7733  .O.D.EDOU3.".#5E
	defb 0f4h,054h,053h,022h,023h,04fh,0f4h,044h,044h,045h,054h,0ffh,054h,083h,022h,012h	; 7743  .TS"#O.DDET.T.".
	defb 037h,05fh,045h,05fh,04fh,04fh,055h,05fh,044h,0ffh,044h,044h,0f4h,0f4h,0f5h,054h	; 7753  7_E_OOU_D.DD...T
	defb 0f5h,073h,086h,022h,004h,033h,075h,044h,0ffh,084h,044h,00ah,0ffh,044h,055h,044h	; 7763  .s.".3uD..D..DUD
	defb 0ffh,044h,0ffh,044h,057h,033h,083h,022h,020h,045h,054h,044h,04fh,0f4h,044h,0ffh	; 7773  .D.DW3." ETDO.D.
	defb 044h,044h,0ffh,044h,04fh,0f4h,044h,045h,054h,055h,055h,05fh,044h,04fh,0f5h,054h	; 7783  DD.DO.DETUU_DO.T
	defb 044h,044h,045h,05fh,0f4h,044h,0f5h,055h,055h,083h,022h,004h,037h,05fh,044h,0ffh	; 7793  DDE_.D.UU.".7_D.
	defb 084h,044h,002h,0f5h,073h,083h,022h,083h,044h,002h,04fh,0f4h,084h,044h,004h,055h	; 77a3  .D..s.".D.O..D.U
	defb 055h,033h,023h,084h,022h,00fh,035h,04fh,044h,05fh,045h,032h,022h,044h,04fh,0f5h	; 77b3  U3#.".5OD_E2"DO.
	defb 044h,04fh,0f4h,044h,044h,083h,022h,012h,023h,075h,057h,075h,055h,055h,077h,075h	; 77c3  DO.DD.".#uWuUUwu
	defb 055h,055h,044h,0f5h,055h,055h,057h,075h,057h,032h,086h,022h,007h,023h,075h,045h	; 77d3  UUD.UUWuW2.".#uE
	defb 054h,044h,04fh,0f5h,084h,044h,007h,0ffh,044h,044h,045h,054h,057h,032h,083h,022h	; 77e3  TDO..D..DDETW2."
	defb 002h,044h,0ffh,083h,044h,001h,055h,084h,044h,00ah,055h,044h,044h,04fh,0f4h,044h	; 77f3  .D..D.U.D.UDDO.D
	defb 077h,077h,075h,0f4h,083h,044h,002h,055h,055h,083h,044h,004h,04fh,057h,077h,077h	; 7803  wwu..D.UU.D.OWww
	defb 083h,022h,00ah,023h,075h,044h,045h,054h,0ffh,054h,044h,057h,032h,083h,022h,037h	; 7813  .".#uDET.TDW2."7
	defb 044h,0ffh,045h,044h,044h,054h,0ffh,044h,055h,033h,033h,023h,022h,022h,032h,022h	; 7823  D.EDDT.DU33#""2"
	defb 022h,035h,05fh,044h,044h,045h,032h,022h,055h,055h,044h,05fh,044h,055h,055h,0ffh	; 7833  "5_DDE2"UUD_DUU.
	defb 022h,032h,022h,023h,037h,073h,037h,077h,077h,033h,037h,077h,077h,055h,057h,077h	; 7843  "2"#7s7ww37wwUWw
	defb 077h,073h,037h,073h,032h,022h,023h,083h,022h,02ch,032h,023h,075h,04fh,044h,0ffh	; 7853  ws7s2"#.",2#uOD.
	defb 044h,04fh,0f4h,045h,05fh,0f4h,045h,054h,0ffh,044h,0f4h,057h,032h,023h,022h,022h	; 7863  DO.E_.ET.D.W2#""
	defb 0ffh,044h,055h,044h,0ffh,044h,045h,054h,045h,054h,044h,0ffh,044h,055h,04fh,0f4h	; 7873  .DUD.DETETD.DUO.
	defb 033h,033h,037h,054h,045h,054h,084h,044h,006h,045h,054h,045h,073h,033h,033h,083h	; 7883  337TET.D.ETEs33.
	defb 022h,003h,023h,075h,0f4h,083h,044h,004h,0ffh,04fh,057h,032h,083h,022h,001h,0ffh	; 7893  ".#u..D..OW2."..
	defb 087h,044h,003h,033h,023h,032h,085h,022h,00dh,023h,05fh,054h,054h,0f4h,043h,022h	; 78a3  .D.3#2.".#_TT.C"
	defb 032h,053h,033h,055h,033h,055h,083h,033h,083h,022h,012h,032h,023h,033h,022h,033h	; 78b3  2S3U3U.3.".2#3"3
	defb 033h,032h,023h,023h,033h,077h,073h,033h,033h,022h,033h,032h,023h,086h,022h,012h	; 78c3  32##3ws33"32#.".
	defb 037h,054h,044h,055h,044h,055h,044h,045h,054h,044h,04fh,0f4h,044h,044h,055h,044h	; 78d3  7TDUDUDETDO.DDUD
	defb 045h,073h,083h,022h,020h,045h,054h,044h,045h,044h,044h,04fh,0f4h,04fh,0f4h,044h	; 78e3  Es." ETDEDDO.O.D
	defb 044h,054h,044h,045h,054h,033h,022h,033h,075h,0f4h,044h,0ffh,044h,044h,0ffh,044h	; 78f3  DTDET3"3u.D.DD.D
	defb 04fh,057h,033h,022h,033h,083h,022h,004h,033h,075h,044h,0ffh,084h,044h,002h,057h	; 7903  OW3"3.".3uD..D.W
	defb 033h,083h,022h,00bh,044h,054h,04fh,0f4h,04fh,0f4h,045h,044h,022h,022h,032h,085h	; 7913  3.".DTO.O.ED""2.
	defb 022h,010h,023h,05fh,044h,054h,0f4h,0f3h,032h,022h,033h,022h,033h,032h,033h,022h	; 7923  ".#_DT..2"3"323"
	defb 033h,023h,084h,022h,010h,023h,022h,023h,022h,023h,023h,022h,022h,032h,033h,033h	; 7933  3#.".#"#"##""233
	defb 022h,022h,032h,022h,032h,087h,022h,00ah,037h,05fh,055h,0ffh,044h,04fh,0f4h,044h	; 7943  ""2"2.".7_U.DO.D
	defb 044h,0ffh,084h,044h,004h,0ffh,055h,0f5h,073h,083h,022h,010h,044h,044h,0ffh,044h	; 7953  D..D..U.s.".DD.D
	defb 045h,05fh,0f4h,044h,044h,04fh,0f5h,054h,044h,0ffh,044h,044h,083h,023h,00ah,037h	; 7963  E_.DDO.TD.DD.#.7
	defb 054h,044h,044h,0ffh,0ffh,044h,044h,045h,073h,083h,032h,018h,022h,022h,023h,037h	; 7973  TDD..DDEs.2.""#7
	defb 05fh,044h,044h,0ffh,0ffh,044h,044h,0f5h,073h,032h,022h,022h,044h,04fh,0f4h,044h	; 7983  _DD..DD.s2""DO.D
	defb 044h,04fh,0f4h,044h,084h,022h,001h,032h,084h,022h,006h,035h,04fh,044h,04fh,04fh	; 7993  DO.D.".2.".5ODOO
	defb 032h,087h,022h,001h,032h,087h,022h,002h,032h,023h,083h,022h,007h,032h,022h,022h	; 79a3  2.".2.".2#.".2""
	defb 032h,022h,032h,023h,087h,022h,01dh,023h,023h,037h,054h,044h,044h,055h,044h,045h	; 79b3  2"2#.".##7TDDUDE
	defb 05fh,0f4h,045h,054h,04fh,0f4h,055h,044h,044h,045h,073h,032h,032h,022h,0ffh,045h	; 79c3  _.ETO.UDDEs22".E
	defb 044h,0ffh,04fh,0f4h,084h,044h,006h,04fh,0f4h,0ffh,044h,05fh,0f4h,083h,022h,00ah	; 79d3  D.O..D.O..D_..".
	defb 037h,054h,055h,045h,054h,045h,054h,055h,045h,073h,086h,022h,00ah,037h,054h,0ffh	; 79e3  7TUETETUEs.".7T.
	defb 045h,054h,045h,054h,0ffh,045h,073h,083h,022h,005h,0ffh,044h,044h,055h,055h,083h	; 79f3  ETET.Es."..DDUU.
	defb 044h,002h,022h,023h,087h,022h,006h,035h,04fh,044h,05fh,045h,032h,085h,022h,004h	; 7a03  D."#.".5OD_E2.".
	defb 032h,022h,022h,032h,08fh,022h,001h,032h,08bh,022h,003h,037h,054h,0ffh,083h,044h	; 7a13  2""2.".2.".7T..D
	defb 002h,04fh,0f4h,087h,044h,003h,0ffh,045h,073h,083h,022h,085h,044h,006h,045h,04fh	; 7a23  .O..D..Es.".D.EO
	defb 0f4h,04fh,0f4h,054h,085h,044h,00eh,022h,022h,023h,037h,05fh,044h,0ffh,044h,044h	; 7a33  .O.T.D.""#7_D.DD
	defb 0ffh,044h,0f5h,073h,032h,085h,022h,002h,037h,05fh,086h,044h,002h,0f5h,073h,083h	; 7a43  .D.s2.".7_.D..s.
	defb 022h,083h,044h,011h,04fh,0f4h,044h,044h,0ffh,022h,023h,0bbh,0b6h,0bbh,0b6h,06bh	; 7a53  ".D.O.DD."#....k
	defb 0bbh,0b6h,0bbh,0bbh,066h,084h,0bbh,008h,0b6h,06bh,0bbh,0b6h,0bbh,012h,023h,023h	; 7a63  ....f....k....##
	defb 083h,022h,003h,023h,022h,032h,087h,022h,001h,032h,087h,022h,014h,032h,022h,022h	; 7a73  .".#"2.".2.".2""
	defb 0bbh,0bbh,0b6h,06bh,0bbh,0b1h,032h,032h,023h,023h,06bh,0bbh,0b6h,06bh,0bbh,0bbh	; 7a83  ...k..22##k..k..
	defb 0b6h,08eh,0bbh,003h,06bh,022h,023h,084h,0bbh,012h,066h,0bbh,0bbh,066h,0bbh,0b6h	; 7a93  ....k"#...f..f..
	defb 06bh,012h,023h,022h,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,06bh,0bbh,08ah,022h,083h,011h	; 7aa3  k.#"......k.."..
	defb 005h,066h,011h,066h,022h,021h,086h,0bbh,003h,023h,026h,0b6h,089h,0bbh,001h,0b6h	; 7ab3  .f.f"!...#&.....
	defb 087h,0bbh,00ch,0b6h,061h,032h,022h,023h,026h,033h,023h,032h,022h,032h,032h,083h	; 7ac3  ....a2"#&3#2"22.
	defb 023h,005h,032h,032h,022h,032h,032h,083h,023h,007h,032h,032h,022h,032h,032h,0b6h	; 7ad3  #.22"22.#.22"22.
	defb 06bh,083h,0bbh,005h,0b6h,012h,022h,022h,026h,084h,0bbh,002h,0b6h,06bh,085h,0bbh	; 7ae3  k.....""&....k..
	defb 001h,066h,084h,0bbh,001h,066h,085h,0bbh,005h,023h,026h,0bbh,0bbh,0b6h,088h,0bbh	; 7af3  .f...f...#&.....
	defb 003h,061h,032h,022h,087h,0bbh,001h,0b6h,08ah,022h,010h,017h,011h,07ch,011h,07ch	; 7b03  .a2"....."...|.|
	defb 011h,022h,021h,0b7h,0cch,0b7h,0cch,0b7h,0cch,022h,03bh,083h,0bbh,00dh,0b6h,06bh	; 7b13  ."!......";....k
	defb 0bbh,0bbh,066h,0b6h,0bbh,0bbh,0b6h,06bh,06bh,0bbh,066h,083h,0bbh,01bh,0b3h,033h	; 7b23  ..f....kk.f....3
	defb 022h,022h,026h,023h,066h,023h,063h,063h,023h,022h,036h,066h,033h,063h,063h,0b3h	; 7b33  ""&#f#cc#"6f3cc.
	defb 023h,023h,03bh,0b6h,033h,023h,013h,022h,022h,083h,0bbh,00ah,0b6h,06bh,0b6h,033h	; 7b43  ##;.3#.""....k.3
	defb 023h,032h,033h,0bbh,0b6h,06bh,085h,0bbh,023h,0b6h,06bh,0bbh,0bbh,0b6h,06bh,0b6h	; 7b53  #23..k..#.k...k.
	defb 06bh,0bbh,0bbh,0b6h,06bh,0bbh,0bbh,022h,03bh,0b6h,0bbh,0bbh,0b6h,06bh,0bbh,0bbh	; 7b63  k...k..";....k..
	defb 0b6h,0b6h,0bbh,0bbh,0b3h,033h,022h,0b6h,06bh,0b6h,0bbh,0b6h,083h,0bbh,08ah,022h	; 7b73  .....3".k......"
	defb 001h,01bh,085h,0bbh,002h,022h,021h,086h,0bbh,005h,023h,0bbh,0bbh,0b6h,06bh,083h	; 7b83  ....."!...#...k.
	defb 0bbh,005h,066h,0bbh,0bbh,0b6h,06bh,083h,0bbh,00ah,066h,0bbh,0bbh,0b6h,06bh,0b1h	; 7b93  ..f...k...f...k.
	defb 033h,022h,023h,06bh,083h,0bbh,016h,0b6h,033h,063h,036h,0bbh,0bbh,066h,06bh,0b6h	; 7ba3  3"#k....3c6..fk.
	defb 0bbh,0b3h,036h,0bbh,06bh,066h,066h,061h,033h,022h,0bbh,0bbh,066h,083h,0bbh,004h	; 7bb3  ..6.kffa3"..f...
	defb 0b6h,036h,063h,06bh,083h,0bbh,001h,066h,083h,0bbh,004h,066h,0bbh,0bbh,066h,086h	; 7bc3  .6ck...f...f..f.
	defb 0bbh,00ah,066h,0bbh,0bbh,066h,0bbh,023h,06bh,0bbh,0b6h,06bh,083h,0bbh,008h,0b6h	; 7bd3  ..f..f.#k..k....
	defb 0bbh,0bbh,0b6h,06bh,0b1h,033h,022h,086h,0bbh,002h,0b6h,0bbh,087h,022h,019h,021h	; 7be3  ...k.3"......".!
	defb 022h,022h,017h,0b7h,0cch,0b7h,0cch,0b7h,023h,021h,07ch,0b7h,0cch,0b7h,0cch,0b7h	; 7bf3  ""......#!|.....
	defb 022h,0bbh,0b6h,0bbh,0b6h,06bh,0bbh,0b6h,084h,0bbh,006h,066h,0bbh,0bbh,066h,0bbh	; 7c03  "....k.....f..f.
	defb 0b6h,083h,0bbh,008h,066h,012h,032h,022h,0bbh,066h,0bbh,066h,087h,0bbh,00dh,066h	; 7c13  ....f.2".f.f...f
	defb 0bbh,0bbh,0b6h,0bbh,0b6h,0bbh,06bh,0bbh,061h,032h,022h,0b6h,083h,0bbh,002h,0b6h	; 7c23  ......k.a2".....
	defb 06bh,084h,0bbh,002h,0b6h,06bh,083h,0bbh,001h,06bh,085h,0bbh,001h,0b6h,084h,0bbh	; 7c33  k....k...k......
	defb 001h,06bh,085h,0bbh,00ah,022h,06bh,0bbh,06bh,066h,0bbh,0bbh,066h,0bbh,066h,083h	; 7c43  .k..."k.kf..f.f.
	defb 0bbh,008h,066h,012h,032h,0bbh,0b6h,0bbh,0bbh,066h,083h,0bbh,087h,022h,004h,021h	; 7c53  ..f.2....f...".!
	defb 022h,022h,01bh,085h,0bbh,002h,022h,021h,086h,0bbh,002h,023h,06bh,084h,0bbh,008h	; 7c63  ""...."!...#k...
	defb 06bh,0bbh,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,084h,0bbh,007h,06bh,0bbh,0b6h,0b1h,012h	; 7c73  k...k......k....
	defb 022h,023h,089h,0bbh,004h,06bh,0bbh,0bbh,0b6h,084h,0bbh,00ah,06bh,0bbh,0bbh,0b6h	; 7c83  "#...k......k...
	defb 013h,032h,0bbh,0b6h,0bbh,066h,083h,0bbh,002h,066h,066h,083h,0bbh,003h,066h,0bbh	; 7c93  .2...f...ff...f.
	defb 06bh,084h,0bbh,001h,06bh,088h,0bbh,001h,0b6h,083h,0bbh,006h,023h,06bh,06bh,0bbh	; 7ca3  k...k.......#kk.
	defb 0bbh,0b6h,087h,0bbh,005h,0b6h,012h,022h,0b6h,06bh,086h,0bbh,087h,022h,015h,021h	; 7cb3  .......".k...".!
	defb 022h,022h,017h,0cch,0b7h,0cch,0b7h,0cch,022h,021h,0b7h,0cch,0b7h,0cch,0b7h,0cch	; 7cc3  ""......"!......
	defb 023h,036h,0bbh,066h,083h,0bbh,007h,06bh,0b6h,06bh,0bbh,06bh,0bbh,0bbh,083h,06bh	; 7cd3  #6.f...k.k.k...k
	defb 00bh,0bbh,0bbh,066h,0bbh,063h,033h,022h,023h,03bh,0bbh,06bh,083h,0bbh,011h,06bh	; 7ce3  ...f.c3"#;.k...k
	defb 0b6h,06bh,0bbh,06bh,0bbh,0bbh,06bh,06bh,0bbh,06bh,0bbh,0bbh,0b6h,0b1h,063h,022h	; 7cf3  .k.k..kk.k....c"
	defb 090h,0bbh,002h,0b6h,06bh,084h,0bbh,004h,0b6h,06bh,0b6h,06bh,084h,0bbh,004h,0b6h	; 7d03  ....k....k.k....
	defb 06bh,023h,036h,084h,0bbh,01dh,06bh,06bh,0b6h,06bh,0bbh,06bh,0bbh,063h,033h,022h	; 7d13  k#6...kk.k.k.c3"
	defb 0bbh,0bbh,0b6h,06bh,0bbh,066h,0bbh,06bh,022h,022h,011h,022h,011h,022h,011h,021h	; 7d23  ...k.f.k"".".".!
	defb 022h,022h,01bh,085h,0bbh,002h,022h,021h,086h,011h,005h,022h,036h,0bbh,0bbh,06bh	; 7d33  ""...."!..."6..k
	defb 087h,0bbh,001h,06bh,084h,0bbh,001h,06bh,083h,0bbh,008h,063h,013h,032h,022h,03bh	; 7d43  ...k...k...c.2";
	defb 0bbh,0bbh,06bh,087h,0bbh,001h,06bh,083h,0bbh,008h,0b6h,06bh,0bbh,066h,0bbh,0b6h	; 7d53  ..k...k....k.f..
	defb 013h,022h,091h,0bbh,005h,0b6h,06bh,0bbh,06bh,066h,084h,0bbh,00bh,066h,0b6h,0bbh	; 7d63  ."....k.kf...f..
	defb 0b6h,06bh,0bbh,022h,036h,0bbh,0b6h,06bh,087h,0bbh,004h,06bh,063h,013h,032h,084h	; 7d73  .k."6..k...kc.2.
	defb 0bbh,001h,06bh,083h,0bbh,012h,022h,022h,016h,011h,0cbh,011h,0cbh,011h,022h,022h	; 7d83  ..k...""......""
	defb 017h,0b7h,0cch,0b7h,0cch,0b7h,032h,023h,086h,033h,010h,023h,026h,06bh,0bbh,0bbh	; 7d93  ......2#.3.#&k..
	defb 0b6h,0bbh,066h,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,0bbh,0b6h,085h,0bbh,005h,011h,032h	; 7da3  ..f..k.........2
	defb 022h,023h,02bh,083h,0bbh,001h,0b6h,083h,0bbh,01dh,0b6h,06bh,0bbh,0bbh,0b6h,0bbh	; 7db3  "#+........k....
	defb 0b6h,0bbh,0b6h,06bh,0bbh,0bbh,061h,032h,022h,0bbh,0bbh,066h,0b6h,0bbh,0b6h,06bh	; 7dc3  ...k..a2"..f...k
	defb 0bbh,0bbh,0b6h,06bh,0bbh,06bh,066h,092h,0bbh,006h,023h,026h,06bh,0bbh,0bbh,0b6h	; 7dd3  ...k.kf...#&k...
	defb 083h,0bbh,009h,0b6h,06bh,0bbh,0bbh,0b6h,032h,022h,0bbh,0b6h,083h,0bbh,007h,0b6h	; 7de3  ....k...2"......
	defb 0bbh,0bbh,022h,022h,011h,01bh,083h,0bbh,004h,0b1h,022h,022h,01bh,085h,0bbh,003h	; 7df3  ..""......""....
	defb 022h,023h,031h,085h,033h,005h,022h,03bh,0b6h,06bh,06bh,083h,0bbh,005h,0b6h,0bbh	; 7e03  "#1.3.";.kk.....
	defb 0b6h,06bh,0b6h,083h,0bbh,00bh,0b6h,0bbh,066h,0bbh,016h,0b1h,033h,032h,022h,03bh	; 7e13  .k......f...32";
	defb 066h,085h,0bbh,004h,0b6h,0bbh,0b6h,06bh,084h,0bbh,00ah,0b6h,0bbh,0b6h,06bh,0b6h	; 7e23  f......k......k.
	defb 0b6h,033h,032h,0b6h,06bh,084h,0bbh,004h,0b6h,06bh,0b6h,06bh,084h,0bbh,004h,0b6h	; 7e33  .32.k....k.k....
	defb 06bh,0bbh,066h,08ch,0bbh,015h,066h,0bbh,022h,03bh,0b6h,06bh,0b6h,06bh,0bbh,0bbh	; 7e43  k.f...f.";.k.k..
	defb 0b6h,06bh,0bbh,0bbh,0b6h,0b1h,033h,032h,0bbh,0bbh,066h,085h,0bbh,003h,022h,022h	; 7e53  .k....32..f...""
	defb 016h,085h,011h,008h,022h,023h,017h,0cch,0b7h,0cch,0b7h,0cch,083h,022h,001h,023h	; 7e63  ...."#.......".#
	defb 084h,022h,002h,032h,016h,083h,0bbh,01bh,066h,0b6h,061h,066h,0b6h,06bh,0b6h,06bh	; 7e73  .".2....f.af.k.k
	defb 066h,0b6h,061h,066h,0bbh,0bbh,0b6h,011h,011h,013h,022h,032h,06bh,0bbh,0bbh,06bh	; 7e83  f.af......"2k..k
	defb 0bbh,0bbh,066h,087h,0bbh,001h,066h,085h,0bbh,003h,066h,013h,022h,084h,0bbh,001h	; 7e93  ..f...f...f."...
	defb 0b6h,086h,0bbh,001h,06bh,084h,0bbh,001h,066h,083h,0bbh,008h,066h,0bbh,06bh,0bbh	; 7ea3  ....k...f...f.k.
	defb 0bbh,0b6h,0bbh,066h,083h,0bbh,003h,066h,032h,06bh,085h,0bbh,001h,066h,086h,0bbh	; 7eb3  ...f...f2k...f..
	defb 002h,013h,022h,084h,0bbh,006h,0b6h,06bh,0bbh,066h,022h,022h,086h,011h,003h,022h	; 7ec3  .."....k.f""..."
	defb 023h,01bh,085h,0bbh,089h,022h,01bh,031h,016h,066h,016h,036h,061h,061h,011h,061h	; 7ed3  #....".1.f.6aa.a
	defb 066h,061h,016h,036h,061h,061h,011h,061h,066h,061h,0b1h,011h,032h,023h,022h,036h	; 7ee3  fa.6aa.afa..2#"6
	defb 0bbh,06bh,084h,0bbh,001h,066h,083h,0bbh,001h,066h,083h,0bbh,002h,066h,0b6h,083h	; 7ef3  .k...f...f...f..
	defb 0bbh,006h,063h,032h,023h,0bbh,0bbh,06bh,08ah,0bbh,007h,0b6h,0bbh,0bbh,011h,0bbh	; 7f03  ..c2#..k........
	defb 0b6h,06bh,083h,0bbh,002h,06bh,0b6h,083h,0bbh,008h,0b6h,06bh,0bbh,011h,022h,036h	; 7f13  .k...k.....k.."6
	defb 0bbh,06bh,084h,0bbh,00ch,066h,0bbh,0bbh,06bh,0bbh,0b6h,032h,023h,06bh,0b6h,0bbh	; 7f23  .k...f..k..2#k..
	defb 06bh,084h,0bbh,004h,022h,022h,01bh,016h,083h,066h,009h,061h,022h,021h,07ch,0b7h	; 7f33  k...""...f.a"!|.
	defb 0cch,0b7h,0cch,0b7h,087h,022h,010h,032h,022h,013h,016h,011h,033h,013h,011h,012h	; 7f43  .....".2"...3...
	defb 013h,013h,021h,013h,033h,013h,011h,083h,013h,001h,021h,083h,013h,004h,033h,022h	; 7f53  ..!.3.....!...3"
	defb 023h,063h,083h,0bbh,001h,066h,084h,0bbh,004h,066h,0bbh,0bbh,066h,084h,0bbh,006h	; 7f63  #c...f...f..f...
	defb 066h,0bbh,0bbh,031h,033h,022h,083h,0bbh,00ah,066h,0bbh,0bbh,066h,0bbh,0bbh,066h	; 7f73  f..13"...f..f..f
	defb 0bbh,0bbh,066h,083h,0bbh,002h,013h,01bh,083h,0bbh,001h,066h,084h,0bbh,001h,066h	; 7f83  ..f........f...f
	defb 083h,0bbh,008h,0b1h,031h,023h,06bh,066h,0bbh,0bbh,066h,084h,0bbh,006h,066h,0bbh	; 7f93  ....1#kf..f...f.
	defb 0bbh,061h,033h,022h,085h,0bbh,007h,066h,0bbh,0bbh,022h,022h,011h,016h,084h,066h	; 7fa3  .a3"...f..""...f
	defb 002h,022h,021h,086h,0bbh,001h,023h,083h,022h,001h,023h,084h,022h,020h,023h,033h	; 7fb3  ."!...#.".#." #3
	defb 033h,022h,032h,033h,022h,022h,032h,032h,023h,022h,032h,033h,022h,022h,032h,032h	; 7fc3  3"23""22#"23""22
	defb 023h,023h,032h,023h,022h,022h,033h,0bbh,0b6h,0bbh,0bbh,0b6h,06bh,0b6h,08ah,0bbh	; 7fd3  ##2#""3.....k...
	defb 00bh,0b6h,0b6h,033h,013h,022h,0b6h,06bh,0bbh,0bbh,0b6h,06bh,084h,0bbh,00bh,0b6h	; 7fe3  ...3.".k...k....
	defb 06bh,0bbh,0bbh,0b6h,06bh,032h,033h,06bh,0b6h,06bh,086h,0bbh,00ah	; 7ff3  k...k23k.k...
