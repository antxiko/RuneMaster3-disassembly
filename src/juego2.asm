; ==========================================================================
; Rune Master III - la partida, disco 2 (disco 2, sector 010, se ejecuta en 4000)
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
l4694h:	equ 0x04694
l5828h:	equ 0x05828
l675ch:	equ 0x0675c

; ======================================================================
; CODIGO 0x4000..0x452c  (1324 bytes)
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
	ld hl,interrupcion		;402a   ; «Vacio»
	ld (00039h),hl		;402d
	call prepara_la_memoria		;4030   ; los chips que ha encontrado
	call 0c803h		;4033   ; la vuelve a poner
	ld a,0feh		;4036   ; dos cuadros
	call 0c839h		;4038   ; espera: A vale 256 menos los cuadros
	call con_sprites		;403b
	ld ix,0d000h		;403e   ; de cada jugador, con que numero de heroe juega
	ld hl,06229h		;4042   ; el orden de los cuatro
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
	jr z,L_407F		;4058
	call 0c860h		;405a   ; vuelve a poner la BIOS
	ld hl,00591h		;405d   ; sector 591
	ld de,0d000h		;4060   ; los dos sectores de la partida guardada
	ld b,002h		;4063   ; sectores 591 y 592
	xor a			;4065
	call 0c103h		;4066   ; lee B sectores desde el HL en DE
	call 0c85dh		;4069   ; pone la RAM donde esta la BIOS
	ld hl,0d109h		;406c   ; las casillas de sucesos, como estaban al guardar
	ld de,056bdh		;406f   ; que pasa en cada casilla
	ld bc,000edh		;4072
	ldir		;4075   ; 237 bytes
	ld a,(0d108h)		;4077   ; si Kongming ya se unio, el cruce de su cabana va hacia otro lado
	ld (04d39h),a		;407a
	jr L_4085		;407d
L_407F:
	ld hl,00001h		;407f   ; el primer dia
	ld (0d106h),hl		;4082   ; que dia es
L_4085:
	call pon_el_dia		;4085
	call pinta_a_los_cuatro		;4088   ; abajo
	ld hl,06f1fh		;408b   ; los colores de la partida
	call 0c830h		;408e   ; sube los colores desde lo que haya hasta los de HL
	ld a,003h		;4091   ; musica del mapa
	call 0c872h		;4093   ; toca lo que diga A y, si es musica, la apunta
L_4096:
	xor a			;4096   ; los textos comunes
	call pon_los_textos		;4097
	ld a,(0d0f1h)		;409a   ; a quien le toca
	dec a			;409d
	ld de,06eb0h		;409e   ; las fichas de los cuatro
	call 0c866h		;40a1   ; HL = la entrada A de la lista de direcciones DE
	call pinta_su_ficha		;40a4   ; su ficha, a D0C0
L_40A7:
	ld a,(0d0c1h)		;40a7   ; que heroe es
	ld (0cfbah),a		;40aa   ; que heroe juega
	ld hl,(0d0d9h)		;40ad   ; donde esta
	call 0c83fh		;40b0   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;40b3   ; pinta el mapa de alrededor
	ld a,(0d0c0h)		;40b6   ; la ficha del que juega: su turno, de 1 a 4
	ld (04d31h),a		;40b9   ; a quien no hay que pintar
	call pinta_a_los_demas		;40bc   ; los otros tres, si se ven
	ld bc,(0d0c0h)		;40bf   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;40c3   ; y el suyo encima
	call 0c85ah		;40c6   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,(0d0e0h)		;40c9   ; turnos que descansa, y lo que gana
	ld b,a			;40cc   ; los cuatro bits de abajo: turnos que le quedan de descanso
	and 00fh		;40cd
	jr z,turno_sin_descanso		;40cf
	ld l,a			;40d1   ; cuantos
	ld h,000h		;40d2
	call numero		;40d4   ; HL en cinco letras, sin ceros delante
	ld a,023h		;40d7   ; texto 23: A [héroe] le quedan [n] turnos de descanso.
	call dice		;40d9   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e2h		;40dc   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;40df   ; bit 5: este turno ya esta visto
	call espera_la_barra		;40e1   ; el ordenador solo hace una pausa
	ld a,(0d0e0h)		;40e4   ; turnos que descansa, y lo que gana
	ld b,a			;40e7
	and 00fh		;40e8
	dec a			;40ea
	jr z,L_40F8		;40eb   ; el ultimo turno de descanso
	ld c,a			;40ed
	ld a,b			;40ee
	and 0f0h		;40ef
	or c			;40f1   ; uno menos
	ld (0d0e0h),a		;40f2   ; turnos que descansa, y lo que gana
	jp acaba_el_turno		;40f5
L_40F8:
	ld (0d0e0h),a		;40f8   ; se acabo el descanso
	ld a,b			;40fb
	and 0f0h		;40fc   ; los cuatro bits de arriba: lo que ganaba por descansar
	jp z,acaba_el_turno		;40fe
	rrca			;4101
	rrca			;4102
	rrca			;4103
	rrca			;4104
	ld hl,0d0c0h		;4105   ; la ficha del que juega: su turno, de 1 a 4
	ld de,(0d0e1h)		;4108   ; que cualidad
	ld d,000h		;410c
	add hl,de			;410e
	add a,(hl)			;410f   ; se le suma
	ld (hl),a			;4110
	jp acaba_el_turno		;4111
turno_sin_descanso:
	ld a,(0d0e2h)		;4114   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 0,a		;4117   ; bit 0: retenido por el rio o por la nieve
	jr z,pide_el_dado		;4119
	ld hl,0d0e2h		;411b   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;411e   ; bit 5: ya esta visto
	ld hl,(0d0e3h)		;4120   ; la rutina que lo retuvo: tira otra vez el dado
	call 0c869h		;4123   ; para llamar a la rutina que diga HL
L_4126:
	ld a,(0d0e2h)		;4126   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 0,a		;4129   ; aviso 0: retenido
	jp nz,acaba_el_turno		;412b   ; sigue sin poder pasar
	ld a,(04696h)		;412e   ; lo que le deja andar
	jp anda_lo_que_salga		;4131
pide_el_dado:
	call 0c80fh		;4134   ; limpia el cuadro de texto
	ld a,020h		;4137   ; texto 20: Le toca a [héroe]. Tira el dado.
	call dice		;4139   ; escribe en el cuadro el texto A de la lista de A800
	xor a			;413c
	ld (0688fh),a		;413d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld (06890h),a		;4140   ; lo que quiere hacer el ordenador
	call 0c86ch		;4143   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,espera_el_dado		;4146   ; el ordenador no mira las teclas
	call 0c86fh		;4148   ; los 30 cuadros que el ordenador espera antes de contestar
	jp piensa_el_ordenador		;414b   ; decide que hacer antes de tirar el dado
espera_el_dado:
	call espera_un_cuadro		;414e
	ld a,(0cf49h)		;4151   ; lo que se acaba de apretar
	bit 5,a		;4154   ; SHIFT: el menu
	jp nz,menu_de_ordenes		;4156   ; SHIFT
	bit 4,a		;4159   ; la barra: tira
	jr nz,tira_el_dado		;415b
	bit 6,a		;415d   ; F1: guardar la partida
	jp nz,guarda_la_partida		;415f
	jp espera_el_dado		;4162
tira_el_dado:
	call 0c80fh		;4165   ; limpia el cuadro de texto
	ld a,001h		;4168   ; un dado
	call echa_los_dados		;416a
L_416D:
	call espera_los_dados		;416d   ; hasta que se paren todos
	call suma_los_dados		;4170
anda_lo_que_salga:
	ld l,a			;4173
	ld de,08048h		;4174   ; las casillas que le quedan, en el cuadro
	call pon_dos_cifras		;4177
	call espera_un_poco		;417a
	call borra_los_dados		;417d   ; quita los dados de la pantalla
	call anda		;4180   ; anda hasta donde haya que parar
	ld a,(0688fh)		;4183   ; FF: ha ganado la partida
	cp 0ffh		;4186
	jp z,final		;4188   ; el dibujo, las estrellas y el texto, que va subiendo
	call mira_la_casilla		;418b   ; lo que haya en la casilla
	call musica_del_mapa		;418e   ; si no esta puesta ya
	ld a,(04696h)		;4191   ; le quedan pasos: sigue
	or a			;4194
	jr nz,anda_lo_que_salga		;4195
acaba_el_turno:
	ld a,008h		;4197
	ld (0494eh),a		;4199   ; la columna de la cara
	call musica_del_mapa		;419c   ; si no esta puesta ya
	ld a,(0d0e2h)		;419f   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 5,a		;41a2   ; bit 5: si ya ha habido suceso, no hay encuentro
	jr nz,pasa_el_turno		;41a4
	ld hl,(0d0d9h)		;41a6   ; donde esta
	call 0c83fh		;41a9   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;41ac   ; pinta el mapa de alrededor
	ld a,(0d0c0h)		;41af   ; la ficha del que juega: su turno, de 1 a 4
	ld (04d31h),a		;41b2   ; a quien no hay que pintar
	call pinta_a_los_demas		;41b5   ; los otros tres, si se ven
	ld bc,(0d0c0h)		;41b8   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;41bc   ; y el suyo encima
	ld hl,06f9ch		;41bf   ; la orden que ensena la ventana
	call 0c806h		;41c2   ; da al VDP la orden de 15 bytes de HL
	call encuentro		;41c5   ; un enemigo o un general, al azar
	call musica_del_mapa		;41c8   ; si no esta puesta ya
pasa_el_turno:
	ld hl,0d0e2h		;41cb   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 5,(hl)		;41ce   ; aviso 5: suceso ya visto
	ld a,(0d0f1h)		;41d0   ; la ficha vuelve a su sitio
	dec a			;41d3
	ld de,06eb0h		;41d4   ; las fichas de los cuatro
	call 0c866h		;41d7   ; HL = la entrada A de la lista de direcciones DE
	ex de,hl			;41da
	ld hl,0d0c0h		;41db   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;41de
	ldir		;41e1   ; 48 bytes
	ld hl,0d0f1h		;41e3   ; a quien le toca, de 1 a 4
	ld a,(hl)			;41e6
	cp 004h		;41e7   ; tras el cuarto, un dia mas
	jr z,L_41EF		;41e9
	inc (hl)			;41eb
	jp L_4096		;41ec
L_41EF:
	ld (hl),001h		;41ef
	ld hl,(0d106h)		;41f1   ; que dia es
	inc hl			;41f4
	ld (0d106h),hl		;41f5   ; que dia es
	call pon_el_dia		;41f8
	jp L_4096		;41fb
piensa_el_ordenador:		; Decide que hacer antes de tirar el dado
	ld a,(0d0dch)		;41fe   ; los hombres que puede llevar
	srl a		;4201   ; la cuarta parte de lo que puede llevar
	srl a		;4203
	ld c,a			;4205
	ld a,(0d0c2h)		;4206   ; sus hombres
	cp c			;4209   ; con mas de eso no se preocupa
	jp nc,el_ordenador_y_sus_objetos		;420a
	ld hl,0d0d1h		;420d   ; sus objetos
	ld b,008h		;4210
	ld c,004h		;4212   ; los tres primeros curan
L_4214:
	ld a,(hl)			;4214
	or a			;4215
	jr z,L_421B		;4216
	cp c			;4218
	jr c,L_422B		;4219
L_421B:
	inc hl			;421b   ; el siguiente hueco
	djnz L_4214		;421c
	ld a,(0d0c3h)		;421e   ; sin pildoras: si le llega para la tactica que cura
	cp 028h		;4221
	jp c,tira_el_dado		;4223
	ld hl,06890h		;4226   ; lo que quiere hacer el ordenador
	set 3,(hl)		;4229   ; que use la tactica que cura
L_422B:
	ld hl,06890h		;422b   ; lo que quiere hacer el ordenador
	set 0,(hl)		;422e   ; que se cure con un objeto
	jp menu_de_ordenes		;4230   ; SHIFT
cura_la_enfermedad:
	ld hl,0d0d1h		;4233   ; su arma
	ld b,008h		;4236
	ld c,003h		;4238   ; solo valen las dos primeras pildoras
	jr L_4214		;423a
el_ordenador_y_sus_objetos:
	call 0c84eh		;423c   ; un numero al azar de 0 a 255, en A
	cp 020h		;423f   ; una de cada ocho veces
	jp c,mira_que_lleva		;4241
	ld a,(0d0e2h)		;4244   ; bit 1: enfermo
	bit 1,a		;4247   ; aviso 1: enfermo
	jr nz,cura_la_enfermedad		;4249
	jp tira_el_dado		;424b
mira_que_lleva:
	ld a,005h		;424e   ; 5: la carta secreta
	call lo_lleva		;4250   ; Z si el objeto A esta entre los ocho suyos
	jr z,usa_la_carta		;4253
	ld a,006h		;4255   ; 6: el caballo veloz
	call lo_lleva		;4257   ; Z si el objeto A esta entre los ocho suyos
	jr z,L_4273		;425a
	ld a,007h		;425c   ; 7: el libro de Sun Wu
	call lo_lleva		;425e   ; Z si el objeto A esta entre los ocho suyos
	jr z,L_427B		;4261
	ld a,(0d0c3h)		;4263   ; sus MP
	cp 028h		;4266
	jp c,tira_el_dado		;4268
	ld hl,06890h		;426b   ; lo que quiere hacer el ordenador
	set 3,(hl)		;426e   ; que use la tactica que cura
	jp menu_de_ordenes		;4270   ; SHIFT
L_4273:
	ld hl,06890h		;4273   ; lo que quiere hacer el ordenador
	set 1,(hl)		;4276   ; que mande la carta
	jp menu_de_ordenes		;4278   ; SHIFT
L_427B:
	ld hl,06890h		;427b   ; lo que quiere hacer el ordenador
	set 2,(hl)		;427e   ; que use el caballo
	jp menu_de_ordenes		;4280   ; SHIFT
usa_la_carta:
	ld a,(0d0e6h)		;4283   ; cuantos generales tiene
	cp 005h		;4286   ; con cinco generales no cabe otro
	jp z,tira_el_dado		;4288
	ld a,003h		;428b
	ld (06890h),a		;428d   ; lo que quiere hacer el ordenador
	jp menu_de_ordenes		;4290   ; SHIFT
lo_lleva:		; Z si el objeto A esta entre los ocho suyos
	ld hl,0d0d1h		;4293   ; su arma
	ld bc,00008h		;4296
	cpir		;4299
	ret			;429b
espera_un_cuadro:
	ld hl,0cf54h		;429c   ; la interrupcion la pone a 0
	ld (hl),001h		;429f
L_42A1:
	ld a,(hl)			;42a1   ; la interrupcion lo pone a 0
	or a			;42a2
	jr nz,L_42A1		;42a3
	ret			;42a5
guarda_la_partida:
	ld a,014h		;42a6   ; ruido de aceptar
	call 0c872h		;42a8   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;42ab   ; limpia el cuadro de texto
	ld hl,06eb8h		;42ae   ; «Guardas?»
	call 0c851h		;42b1   ; escribe el texto de HL en el cuadro
	ld a,(0cfb1h)		;42b4   ; la respuesta: 0 si, 1 no
	or a			;42b7   ; dijo que no
	jr z,L_42C0		;42b8
	call 0c80fh		;42ba   ; limpia el cuadro de texto
	jp pide_el_dado		;42bd
L_42C0:
	ld a,001h		;42c0   ; que se vuelva a mirar el disco
	ld (05653h),a		;42c2   ; 1: en 8000 estan los generales y no la ciudad
	ld a,(04d39h)		;42c5
	ld (0d108h),a		;42c8   ; lo que se guarda de las casillas
	ld hl,056bdh		;42cb   ; las casillas de sucesos van con la partida
	ld de,0d109h		;42ce   ; las casillas de sucesos, para guardarlas
	ld bc,000edh		;42d1
	ldir		;42d4   ; 237 bytes
mete_el_disco:
	call 0c80fh		;42d6   ; limpia el cuadro de texto
	ld hl,00000h		;42d9   ; sector 000
	ld b,001h		;42dc   ; 1 sectores
	call 0c80ch		;42de   ; B sectores desde el HL, a 8000
	ld hl,(08003h)		;42e1   ; el nombre del disco
	xor a			;42e4   ; 72 33: el principio del nombre del disco, «r31»
	ld de,03372h		;42e5
	sbc hl,de		;42e8
	jr nz,disco_equivocado		;42ea
	ld a,(08005h)		;42ec   ; el numero del disco
	cp 032h		;42ef   ; el disco de esta historia es el 2
	jr nz,disco_equivocado		;42f1
	call 00f87h		;42f3   ; calla
	call 0c800h		;42f6   ; sin interrupcion mientras escribe
	call 0c860h		;42f9   ; vuelve a poner la BIOS
	ld hl,0d000h		;42fc   ; las fichas de los cuatro
	ld de,00591h		;42ff   ; los dos sectores de la partida guardada
	ld b,002h		;4302   ; sectores 591 y 592
	xor a			;4304
	call 0c106h		;4305   ; escribe B sectores
	jr c,L_432A		;4308   ; si falla la escritura, lo dice
	call 0c85dh		;430a   ; pone la RAM donde esta la BIOS
	call 0c803h		;430d   ; la vuelve a poner
	call 0c80fh		;4310   ; limpia el cuadro de texto
	ld a,003h		;4313   ; musica del mapa
	call 0c872h		;4315   ; toca lo que diga A y, si es musica, la apunta
	jp pide_el_dado		;4318
disco_equivocado:
	call 0c80fh		;431b   ; limpia el cuadro de texto
	ld hl,06ee7h		;431e   ; «Mete el disco»
	call 0c851h		;4321   ; escribe el texto de HL en el cuadro
	call espera_la_barra		;4324   ; el ordenador solo hace una pausa
	jp mete_el_disco		;4327
L_432A:
	call 0c85dh		;432a   ; pone la RAM donde esta la BIOS
	call 0c803h		;432d   ; la vuelve a poner
	ld hl,06ec3h		;4330   ; «Quita la proteccion»
	call 0c851h		;4333   ; escribe el texto de HL en el cuadro
	call espera_la_barra		;4336   ; el ordenador solo hace una pausa
	jp mete_el_disco		;4339
interrupcion:		; Con la RAM en la pagina 0
	di			;433c   ; guarda todos los registros
	push hl			;433d
	push de			;433e
	push bc			;433f
	push af			;4340
	exx			;4341
	ex af,af'			;4342
	push hl			;4343
	push de			;4344
	push bc			;4345   ; tambien los registros de reserva
	push af			;4346   ; los de indice tambien
	push iy		;4347
	push ix		;4349
	jr cada_cuadro		;434b
interrupcion_con_la_bios:		; La llama el gancho FD9A
	pop hl			;434d   ; la direccion de vuelta a la BIOS sobra
	di			;434e
cada_cuadro:
	ld bc,(00006h)		;434f   ; puerto de lectura del VDP
	inc c			;4353   ; el estado 0: quita el aviso
	in a,(c)		;4354
	ld a,(06d98h)		;4356   ; 1: la interrupcion parte la pantalla
	or a			;4359
	jp z,L_43CD		;435a
	ld b,001h		;435d   ; estado 1
	out (c),b		;435f
	ld b,08fh		;4361   ; registro 15: el estado 1
	out (c),b		;4363
	in a,(c)		;4365   ; su bit 0: el aviso de linea
	ld b,000h		;4367   ; estado 0
	out (c),b		;4369
	ld b,08fh		;436b   ; registro 15: que estado se lee
	out (c),b		;436d
	ei			;436f
	bit 0,a		;4370   ; cual de los dos avisos ha sido
	jr z,L_43A3		;4372
	ld bc,(00007h)		;4374   ; puerto de escritura del VDP
	inc c			;4378
	ld a,(0ffe7h)		;4379   ; copia del registro 8 del VDP
	or 002h		;437c
	out (c),a		;437e
	ld a,088h		;4380   ; registro 8: sprites
	out (c),a		;4382
	ld a,03fh		;4384
	out (c),a		;4386
	ld a,082h		;4388   ; registro 2: que pagina se ensena
	out (c),a		;438a
	ld a,(06d9ah)		;438c   ; la linea del texto
	out (c),a		;438f
	ld a,097h		;4391   ; registro 23: por que linea empieza la pantalla
	out (c),a		;4393
	ld a,(0f3dfh)		;4395   ; copia del registro 0 del VDP
	and 0efh		;4398
	out (c),a		;439a
	ld a,080h		;439c   ; registro 0: modo de pantalla
	out (c),a		;439e
	jp fin_de_la_interrupcion		;43a0
L_43A3:
	ld bc,(00007h)		;43a3   ; puerto de escritura del VDP
	inc c			;43a7
	ld a,(0ffe7h)		;43a8   ; copia del registro 8 del VDP
	and 0fdh		;43ab
	out (c),a		;43ad
	ld a,088h		;43af   ; registro 8: sprites
	out (c),a		;43b1
	ld a,01fh		;43b3
	out (c),a		;43b5
	ld a,082h		;43b7   ; registro 2: que pagina se ensena
	out (c),a		;43b9
	xor a			;43bb
	out (c),a		;43bc
	ld a,097h		;43be   ; registro 23: por que linea empieza la pantalla
	out (c),a		;43c0
	ld a,(0f3dfh)		;43c2   ; copia del registro 0 del VDP
	or 010h		;43c5
	out (c),a		;43c7
	ld a,080h		;43c9   ; registro 0: modo de pantalla
	out (c),a		;43cb
L_43CD:
	ld hl,0cf53h		;43cd   ; las cuentas de los cuadros
	inc (hl)			;43d0
	ld a,(06b1fh)		;43d1   ; los dados que haya rodando
	or a			;43d4
	call nz,pinta_los_dados		;43d5
	ld a,(0cf4dh)		;43d8   ; si hay colores nuevos
	or a			;43db   ; solo si han cambiado
	call nz,0c836h		;43dc   ; pasa al VDP los colores de D670
	call 0c82ah		;43df   ; los mandos
	ld a,(0cf49h)		;43e2   ; F2: sin animaciones
	bit 7,a		;43e5   ; F2
	jr z,L_43F1		;43e7
	ld a,(0cf55h)		;43e9   ; 1: sin animaciones (F2)
	xor 001h		;43ec
	ld (0cf55h),a		;43ee   ; 1: sin animaciones (F2)
L_43F1:
	ld a,(00000h)		;43f1   ; si en 0000 no esta la BIOS
	cp 0f3h		;43f4
	jr z,fin_del_cuadro		;43f6
	ld a,(0cf37h)		;43f8   ; o si no se puede llamar
	cp 0ffh		;43fb
	call nz,00100h		;43fd   ; un cuadro de musica
fin_del_cuadro:
	xor a			;4400   ; ya ha pasado el cuadro
	ld (0cf54h),a		;4401   ; la interrupcion la pone a 0
fin_de_la_interrupcion:
	pop ix		;4404   ; los devuelve, en el orden contrario
	pop iy		;4406
	pop af			;4408   ; y los devuelve en el orden contrario
	pop bc			;4409
	pop de			;440a   ; los de reserva
	pop hl			;440b
	ex af,af'			;440c
	exx			;440d   ; los de reserva
	pop af			;440e   ; los de reserva
	pop bc			;440f
	pop de			;4410
	pop hl			;4411
	ei			;4412
	ret			;4413
enciende_la_pantalla:
	ld a,(0f3e0h)		;4414   ; copia del registro 1 del VDP
	or 040h		;4417   ; enciende
	jr escribe_r1		;4419
apaga_la_pantalla:
	ld a,(0f3e0h)		;441b   ; copia del registro 1 del VDP
	and 0bfh		;441e   ; apaga
	jr escribe_r1		;4420
con_sprites:
	call enciende_la_pantalla		;4422
	jp activa_los_sprites		;4425
apaga_la_pantalla_y_los_sprites:		; Nadie la llama
	call apaga_la_pantalla		;4428
	jp quita_los_sprites		;442b
escribe_r1:
	ld e,081h		;442e   ; registro 1
	ld (0f3e0h),a		;4430   ; copia del registro 1 del VDP
escribe_el_registro:
	di			;4433
	ld bc,(00007h)		;4434   ; puerto de escritura del VDP
	inc c			;4438
	out (c),a		;4439
	out (c),e		;443b
	ei			;443d
	ret			;443e
activa_los_sprites:
	ld a,(0ffe7h)		;443f   ; copia del registro 8 del VDP
	and 0fdh		;4442
	jr escribe_r8		;4444
quita_los_sprites:
	ld a,(0ffe7h)		;4446   ; copia del registro 8 del VDP
	or 002h		;4449
escribe_r8:
	ld (0ffe7h),a		;444b   ; copia del registro 8 del VDP
	ld e,088h		;444e
	jp escribe_el_registro		;4450
dice:		; Escribe en el cuadro el texto A de la lista de A800
	ld de,(0a800h)		;4453   ; los textos: primero, la lista
	call 0c866h		;4457   ; HL = la entrada A de la lista de direcciones DE
	jp 0c851h		;445a   ; escribe el texto de HL en el cuadro
dice_en:		; Igual, en la columna E y la linea D
	push de			;445d
	ld de,(0a800h)		;445e   ; los textos: primero, la lista
	call 0c866h		;4462   ; HL = la entrada A de la lista de direcciones DE
	pop de			;4465
	jp 0c854h		;4466   ; escribe el texto de HL en la columna E y la linea D
borra_los_dados:		; Las seis fichas de los dados, a cero
	ld hl,0d200h		;4469   ; las fichas de los dados o de las estrellas
	ld de,0d201h		;446c
	ld bc,0005fh		;446f
	ld (hl),000h		;4472
	ldir		;4474
	ld a,001h		;4476
	ld (06b1fh),a		;4478   ; 1: hay dados que pintar
	ret			;447b
byte_de_la_tabla:		; A = el byte E de la tabla HL
	ld d,000h		;447c
	add hl,de			;447e
	ld a,(hl)			;447f
	ret			;4480
musica_del_mapa:		; Si no esta puesta ya
	ld a,(0cf37h)		;4481   ; la musica que suena
	cp 003h		;4484
	ret z			;4486
L_4487:
	call 00f87h		;4487   ; calla
	ld a,003h		;448a
	ld (0cf37h),a		;448c   ; la musica que suena
	jp 00fc3h		;448f   ; toca lo que diga A
espera_un_poco:
	call 0c86ch		;4492   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_449C		;4495
	ld a,(0cf55h)		;4497   ; con F2, no
	or a			;449a
	ret nz			;449b
L_449C:
	ld a,0ech		;449c   ; veinte cuadros
	jp 0c839h		;449e   ; espera: A vale 256 menos los cuadros
mira_el_mapa:		; Con las flechas se pasea por todo el mapa
	call 0c80fh		;44a1   ; limpia el cuadro de texto
	ld a,001h		;44a4   ; que se pinte tambien al que juega
	ld (0452eh),a		;44a6   ; 1: se esta mirando el mapa
	ld hl,(0d0d9h)		;44a9   ; en que casilla esta
L_44AC:
	ld (0452ch),hl		;44ac   ; donde mira
	ld (0cf5dh),hl		;44af   ; el centro de la ventana
	call 0c83fh		;44b2   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;44b5   ; pinta las 7 por 7 baldosas de D6B0
	call pinta_a_los_demas		;44b8   ; A cada uno, si cae dentro de la ventana
	ld hl,06f9ch		;44bb   ; la orden que ensena la ventana
	call 0c806h		;44be   ; da al VDP la orden de 15 bytes de HL
pasea:
	call espera_un_cuadro		;44c1
	ld a,(0cf48h)		;44c4   ; lo que esta apretado
	bit 5,a		;44c7   ; SHIFT: vuelve al menu
	jp nz,deja_de_mirar		;44c9
	call mueve_la_vista		;44cc   ; con acarreo si se ha movido
	jr c,L_44AC		;44cf
	jr pasea		;44d1
mueve_la_vista:		; Con acarreo si se ha movido
	bit 0,a		;44d3   ; arriba
	jr nz,vista_arriba		;44d5
	bit 1,a		;44d7   ; abajo
	jr nz,vista_abajo		;44d9
	bit 2,a		;44db   ; izquierda
	jr nz,vista_izquierda		;44dd
	bit 3,a		;44df   ; derecha
	jr nz,vista_derecha		;44e1
L_44E3:
	xor a			;44e3   ; nada: sin acarreo
	ret			;44e4
vista_arriba:
	ld de,0ffe0h		;44e5   ; una fila son 32 casillas
	jr vista_nueva		;44e8
vista_abajo:
	ld de,00020h		;44ea
	jr vista_nueva		;44ed
vista_izquierda:
	ld a,(0452ch)		;44ef   ; la casilla que se mira
	and 01fh		;44f2
	cp 003h		;44f4   ; el borde del mapa
	jr z,L_44E3		;44f6
	ld de,0ffffh		;44f8   ; las subranuras
	jr vista_nueva		;44fb
vista_derecha:
	ld a,(0452ch)		;44fd   ; la casilla que se mira
	and 01fh		;4500
	cp 01ch		;4502   ; el borde del mapa
	jr z,L_44E3		;4504
	ld de,00001h		;4506
vista_nueva:
	ld hl,(0452ch)		;4509   ; la casilla que se mira
	add hl,de			;450c
	ld a,h			;450d
	or a			;450e   ; las tres primeras filas no se ensenan
	jr nz,L_4518		;450f
	ld a,l			;4511
	and 0f0h		;4512
	cp 060h		;4514
	jr c,L_44E3		;4516
L_4518:
	cp 009h		;4518   ; el mapa de esta tiene mas filas
	jr nz,L_4523		;451a
	ld a,l			;451c
	and 0f0h		;451d
	cp 0a0h		;451f
	jr nc,L_44E3		;4521
L_4523:
	scf			;4523   ; que se mueva
	ret			;4524
deja_de_mirar:
	xor a			;4525
	ld (0452eh),a		;4526   ; 1: se esta mirando el mapa
	jp L_40A7		;4529

; ----------------------------------------------------------------------
; DATOS la_casilla_que_se_mira: La casilla que se mira
;   0x452c..0x452e  (2 bytes)
DATA_la_casilla_que_se_mira:
	defb 000h,000h	; 452c

; ----------------------------------------------------------------------
; DATOS 1_se_esta_mirando_el_mapa: 1: se esta mirando el mapa
;   0x452e..0x452f  (1 bytes)
DATA_452E:
	defb 000h	; 452e

; ======================================================================
; CODIGO 0x452f..0x457f  (80 bytes)
; ======================================================================


pinta_a_los_cuatro:		; Abajo: el nombre y los hombres de cada uno
	ld a,(0d0f1h)		;452f   ; a quien le toca, de 1 a 4
	ld (0457fh),a		;4532   ; el turno, guardado
	ld a,001h		;4535
	ld (0d0f1h),a		;4537   ; a quien le toca, de 1 a 4
L_453A:
	ld a,(0d0f1h)		;453a   ; a quien le toca, de 1 a 4
	dec a			;453d
	ld l,030h		;453e
	call 0c84bh		;4540   ; A por L, en DE
	ld hl,0d000h		;4543   ; su ficha
	add hl,de			;4546
	ld de,0d0c0h		;4547   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;454a
	ldir		;454d   ; 48 bytes
	call pon_los_hombres_abajo		;454f
	ld a,(0d0c1h)		;4552   ; que heroe es
	ld de,06fbah		;4555   ; los nombres de los heroes
	call 0c866h		;4558   ; HL = la entrada A de la lista de direcciones DE
	push hl			;455b
	ld l,030h		;455c
	ld a,(0d0f1h)		;455e   ; a quien le toca, de 1 a 4
	dec a			;4561
	call 0c84bh		;4562   ; A por L, en DE
	ld a,e			;4565   ; 48 puntos cada uno
	add a,040h		;4566
	ld e,a			;4568
	ld d,0a8h		;4569
	pop hl			;456b
	call 0c854h		;456c   ; escribe el texto de HL en la columna E y la linea D
	ld hl,0d0f1h		;456f   ; a quien le toca, de 1 a 4
	ld a,(hl)			;4572
	cp 004h		;4573
	jr z,deja_el_turno		;4575
	inc (hl)			;4577
	jr L_453A		;4578
deja_el_turno:
	ld a,(0457fh)		;457a   ; el turno, guardado
	ld (hl),a			;457d
	ret			;457e

; ----------------------------------------------------------------------
; DATOS el_turno_guardado: El turno, guardado
;   0x457f..0x4580  (1 bytes)
DATA_el_turno_guardado:
	defb 000h	; 457f

; ======================================================================
; CODIGO 0x4580..0x45ee  (110 bytes)
; ======================================================================


prepara_la_memoria:
	ld hl,0482ch		;4580   ; donde se escribe un numero
	ld (0cfbfh),hl		;4583   ; las cifras del numero
	ld hl,04cf6h		;4586   ; que hace el ordenador ante un si o no
	ld (0cfa9h),hl		;4589   ; que hace el ordenador ante un si o no
	ld hl,06fbah		;458c   ; el de «vacio»
	ld (0cfbdh),hl		;458f   ; los nombres de los cuatro heroes
	call borra_los_dados		;4592   ; los chips que ha encontrado
	ld hl,0d670h		;4595   ; los colores que se estan viendo
	ld de,0d671h		;4598
	ld bc,0001fh		;459b
	ld (hl),000h		;459e
	ldir		;45a0
	ld a,001h		;45a2
	ld (0cf4dh),a		;45a4   ; 1: hay colores que pasar al VDP
	ld hl,0006ah		;45a7   ; el programa de sonido de este disco, que lleva otras musicas
	ld b,01ah		;45aa   ; 26 sectores
	call 0c80ch		;45ac   ; 26 sectores
	ld hl,08000h		;45af   ; la lista de los nombres de los generales
	ld de,00100h		;45b2
	ld bc,03400h		;45b5   ; de 8000 a 0100, a la pagina 0
	ldir		;45b8   ; 13312 bytes
	call 0c860h		;45ba   ; vuelve a poner la BIOS
	xor a			;45bd
	call que_chips_hay		;45be   ; que mire que chips hay
	push af			;45c1
	call 0c85dh		;45c2   ; pone la RAM donde esta la BIOS
	pop af			;45c5
	call 00eb7h		;45c6   ; prepara el programa de sonido
	ret			;45c9
colores_de_las_estrellas:		; Prepara los colores de los sprites: B juegos de 64 bytes desde DE
	ld hl,0f800h		;45ca   ; la tabla de colores de los sprites
	ld (045eeh),hl		;45cd   ; por que sprite va
	ld (045f0h),de		;45d0   ; de donde salen los colores
un_juego_de_colores:
	push bc			;45d4
	ld hl,(045f0h)		;45d5   ; de donde salen los colores
	ld de,(045eeh)		;45d8   ; por que sprite va
	ld bc,00040h		;45dc   ; 64 bytes cada vez
	call 0c815h		;45df   ; igual, a la segunda mitad (10000 en adelante)
	ld a,(045eeh)		;45e2   ; por que sprite va
	add a,040h		;45e5   ; los sprites siguientes
	ld (045eeh),a		;45e7   ; por que sprite va
	pop bc			;45ea
	djnz un_juego_de_colores		;45eb
	ret			;45ed

; ----------------------------------------------------------------------
; DATOS por_que_sprite_va: Por que sprite va
;   0x45ee..0x45f0  (2 bytes)
DATA_por_que_sprite_va:
	defb 000h,000h	; 45ee

; ----------------------------------------------------------------------
; DATOS de_donde_salen_los_colores: De donde salen los colores
;   0x45f0..0x45f2  (2 bytes)
DATA_de_donde_salen_los_colores:
	defb 000h,000h	; 45f0

; ======================================================================
; CODIGO 0x45f2..0x4695  (163 bytes)
; ======================================================================


echa_los_dados:		; A = cuantos
	ld (04695h),a		;45f2   ; cuantos dados
	ld hl,0d200h		;45f5   ; fuera los que hubiera
	ld de,00010h		;45f8   ; de 16 en 16 bytes
	ld (04698h),hl		;45fb   ; la ficha del dado
	ld b,006h		;45fe
L_4600:
	ld (hl),000h		;4600   ; sin dado
	add hl,de			;4602
	djnz L_4600		;4603
	ld hl,0d200h		;4605   ; las fichas de los dados o de las estrellas
	exx			;4608
	ld hl,0469ah		;4609   ; como sale cada dado: columna, linea, suelo y velocidades
	ld b,a			;460c
pon_un_dado:
	ld a,(hl)			;460d   ; la forma de tirarlo de este dado
	ld (06f08h),a		;460e
	inc hl			;4611
	ld a,(hl)			;4612
	ld (06f0ah),a		;4613
	inc hl			;4616
	ld a,(hl)			;4617   ; linea y columna de salida
	ld (06f0fh),a		;4618   ; su suelo
	inc hl			;461b
	ld e,(hl)			;461c
	inc hl			;461d
	ld d,(hl)			;461e
	ld (06f0bh),de		;461f   ; velocidad de lado
	inc hl			;4623
	ld e,(hl)			;4624
	inc hl			;4625
	ld d,(hl)			;4626
	ld (06f0dh),de		;4627   ; velocidad de arriba abajo
	inc hl			;462b
	exx			;462c
	ld hl,06f05h		;462d   ; la ficha de un dado, al salir
	ld de,(04698h)		;4630   ; la ficha del dado
	ld bc,00010h		;4634   ; dieciseis bytes de ficha
	ldir		;4637   ; 16 bytes
	ld hl,(04698h)		;4639   ; la ficha del dado
	ld de,00010h		;463c   ; la ficha siguiente
	add hl,de			;463f
	ld (04698h),hl		;4640   ; la ficha del dado
	exx			;4643
	djnz pon_un_dado		;4644
	exx			;4646
	ld a,(0cf53h)		;4647   ; mezcla el azar con los cuadros que han pasado
	ld hl,0cfach		;464a   ; la semilla del azar
	add a,(hl)			;464d
	inc hl			;464e
	ld c,(hl)			;464f
	ld (hl),a			;4650
	dec hl			;4651
	ld (hl),c			;4652
	ld a,01bh		;4653   ; ruido del dado
	jp 0c872h		;4655   ; toca lo que diga A y, si es musica, la apunta
espera_los_dados:		; Hasta que se paren todos
	call espera_un_cuadro		;4658
	call mueve_los_dados		;465b
	ld hl,0d200h		;465e   ; las fichas de los dados o de las estrellas
	ld de,00010h		;4661
	ld bc,(l4694h)		;4664
L_4668:
	ld a,(hl)			;4668   ; 2: parado
	cp 002h		;4669
	jr nz,espera_los_dados		;466b
	add hl,de			;466d   ; el dado siguiente
	djnz L_4668		;466e
	ret			;4670
suma_los_dados:
	ld hl,0d200h		;4671   ; las fichas de los dados o de las estrellas
	ld de,0000fh		;4674
	ld bc,(l4694h)		;4677
	ld c,000h		;467b
L_467D:
	ld a,(hl)			;467d
	cp 002h		;467e
	jr nz,L_4690		;4680
	inc hl			;4682
	ld a,(hl)			;4683   ; la cara, de 0 a 11
	cp 006h		;4684
	jr c,L_468A		;4686   ; las caras de 6 a 11 son las mismas con el dado girado
	sub 006h		;4688
L_468A:
	inc a			;468a   ; cada una vale uno mas
	add a,c			;468b
	ld c,a			;468c
	add hl,de			;468d
	djnz L_467D		;468e
L_4690:
	ld a,c			;4690
	ld (04696h),a		;4691   ; lo que ha salido, o los pasos que quedan
L_4694:
	ret			;4694

; ----------------------------------------------------------------------
; DATOS cuantos_dados: Cuantos dados
;   0x4695..0x4696  (1 bytes)
DATA_cuantos_dados:
	defb 000h	; 4695

; ----------------------------------------------------------------------
; DATOS lo_que_ha_salido_o_los_pasos: Lo que ha salido, o los pasos que quedan
;   0x4696..0x4697  (1 bytes)
DATA_lo_que_ha_salido_o_los_pasos:
	defb 000h	; 4696

; ----------------------------------------------------------------------
; DATOS los_pasos_que_quedaban: Los pasos que quedaban
;   0x4697..0x4698  (1 bytes)
DATA_los_pasos_que_quedaban:
	defb 000h	; 4697

; ----------------------------------------------------------------------
; DATOS la_ficha_del_dado: La ficha del dado
;   0x4698..0x469a  (2 bytes)
DATA_la_ficha_del_dado:
	defb 000h,000h	; 4698

; ----------------------------------------------------------------------
; DATOS como_sale_cada_dado_columna_linea_suel: Como sale cada dado: columna,
;   linea, suelo y velocidades
;   0x469a..0x46c4  (42 bytes)
DATA_como_sale_cada_dado_columna_linea_suel:
	defb 0f8h,090h,070h,080h,0feh,000h,0fch,0f8h,094h,064h,058h,0feh,0a0h,0fbh,0f8h,092h	; 469a  ..p......dX.....
	defb 06ch,0a8h,0feh,0e0h,0fbh,0f8h,08eh,078h,030h,0feh,040h,0fch,0f8h,090h,074h,0d0h	; 46aa  l......x0.@...t.
	defb 0feh,020h,0fch,0f8h,094h,068h,008h,0feh,0c0h,0fbh	; 46ba  . ...h....

; ======================================================================
; CODIGO 0x46c4..0x477d  (185 bytes)
; ======================================================================


pinta_una_cara:		; La cara de un general son cuatro piezas: pelo, cejas y ojos, nariz y boca
	ld bc,00618h		;46c4   ; veinticuatro puntos de ancho, seis por fila
	ld l,000h		;46c7
	call donde_esta_la_pieza		;46c9   ; de la pieza a su columna y su linea en la lamina
	ld (0478eh),a		;46cc
	call por_24		;46cf   ; la nariz
	ld (0478ch),a		;46d2   ; las piezas de los ojos
	exx			;46d5   ; el pelo o el gorro
	ld hl,0478ch		;46d6   ; la orden de la primera pieza de la cara
	call 0c806h		;46d9   ; da al VDP la orden de 15 bytes de HL
	exx			;46dc
	inc de			;46dd
	ld bc,00608h		;46de
	ld l,030h		;46e1
	call donde_esta_la_pieza		;46e3   ; de la pieza a su columna y su linea en la lamina
	ld (0479dh),a		;46e6
	call por_16		;46e9
	add a,030h		;46ec
	ld (0479bh),a		;46ee   ; las piezas de los ojos
	exx			;46f1   ; el pelo o el gorro
	ld hl,0479bh		;46f2   ; la segunda pieza
	call 0c806h		;46f5   ; da al VDP la orden de 15 bytes de HL
	exx			;46f8
	inc de			;46f9
	ld bc,00904h		;46fa
	ld l,048h		;46fd
	call donde_esta_la_pieza		;46ff   ; de la pieza a su columna y su linea en la lamina
	ld (047ach),a		;4702
	call por_16		;4705   ; la nariz
	ld (047aah),a		;4708   ; las piezas de los ojos
	exx			;470b   ; el pelo o el gorro
	ld hl,047aah		;470c   ; la tercera
	call 0c806h		;470f   ; da al VDP la orden de 15 bytes de HL
	exx			;4712
	inc de			;4713
	ld bc,0060ah		;4714
	ld l,050h		;4717
	call donde_esta_la_pieza		;4719   ; de la pieza a su columna y su linea en la lamina
	ld (047bbh),a		;471c
	call por_24		;471f   ; la nariz
	ld (047b9h),a		;4722   ; la cuarta
	exx			;4725   ; la boca y la barba
	ld hl,047b9h		;4726   ; la cuarta
	call 0c806h		;4729   ; da al VDP la orden de 15 bytes de HL
	exx			;472c
	ret			;472d
donde_esta_la_pieza:		; De la pieza a su columna y su linea en la lamina
	ld a,(de)			;472e
	cp b			;472f   ; cabe en esta fila
	jr c,L_4741		;4730
	sub b			;4732   ; una fila menos
	ld h,a			;4733
	ld a,l			;4734   ; y una fila mas abajo en la lamina
	add a,c			;4735
	ld l,a			;4736
	ld a,h			;4737
	cp b			;4738   ; cabe en esta fila
	jr c,L_4741		;4739
	sub b			;473b   ; otra vez, por si era la tercera fila
	ld h,a			;473c
	ld a,l			;473d   ; y una fila mas abajo en la lamina
	add a,c			;473e
	ld l,a			;473f
	ld a,h			;4740
L_4741:
	ld b,a			;4741
	ld a,l			;4742
	ret			;4743
por_24:
	ld a,b			;4744   ; por ocho
	add a,a			;4745
	add a,a			;4746
	add a,a			;4747
	ld c,a			;4748
	add a,a			;4749   ; y por tres
	add a,c			;474a
	ret			;474b
por_16:
	ld a,b			;474c   ; por dos, cuatro veces
	add a,a			;474d
	add a,a			;474e
	add a,a			;474f
	add a,a			;4750
	ret			;4751
cuatro_caras:		; Pinta en los marcos la cara B del que juega y la C. No la llama nadie
	ld b,a			;4752
	ld c,000h		;4753
	rlca			;4755
	ld c,a			;4756
	rlca			;4757
	add a,c			;4758
	add a,b			;4759
	ld (0477fh),a		;475a   ; la linea del dibujo en la lamina
	xor a			;475d
	ld (0477dh),a		;475e   ; la orden que cambia una cara
	ld (04783h),a		;4761   ; la mitad que toca
	ld hl,0477dh		;4764   ; la orden que cambia una cara
	call 0c806h		;4767   ; la mitad de arriba
	ld a,070h		;476a
	ld (0477dh),a		;476c   ; la orden que cambia una cara
	ld a,038h		;476f
	ld (04783h),a		;4771   ; la mitad que toca
	ld hl,0477dh		;4774   ; la orden que cambia una cara
	call 0c806h		;4777   ; da al VDP la orden de 15 bytes de HL
	jp 0c85ah		;477a   ; pasa el dibujo que hay preparado a la ventana grande

; ----------------------------------------------------------------------
; DATOS la_orden_que_cambia_una_cara: La orden que cambia una cara
;   0x477d..0x477f  (2 bytes)
DATA_la_orden_que_cambia_una_cara:
	defb 000h,000h	; 477d

; ----------------------------------------------------------------------
; DATOS la_linea_del_dibujo_en_la_lamina: La linea del dibujo en la lamina
;   0x477f..0x4783  (4 bytes)
DATA_la_linea_del_dibujo_en_la_lamina:
	defb 000h,001h,090h,000h	; 477f

; ----------------------------------------------------------------------
; DATOS la_mitad_que_toca: La mitad que toca
;   0x4783..0x478c  (9 bytes)
DATA_la_mitad_que_toca:
	defb 000h,002h,070h,000h,038h,000h,000h,000h,0d0h	; 4783  ..p.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_la_primera_pieza_de: La orden de la primera pieza de la
;   cara
;   0x478c..0x479b  (15 bytes)
DATA_la_orden_de_la_primera_pieza_de:
	defb 000h,000h,000h,002h,054h,000h,020h,000h,018h,000h,016h,000h,000h,000h,0d0h	; 478c  ....T. ........

; ----------------------------------------------------------------------
; DATOS la_segunda_pieza: La segunda pieza
;   0x479b..0x47aa  (15 bytes)
DATA_la_segunda_pieza:
	defb 000h,000h,000h,002h,058h,000h,02ch,000h,010h,000h,006h,000h,000h,000h,0d0h	; 479b  ....X.,........

; ----------------------------------------------------------------------
; DATOS la_tercera: La tercera
;   0x47aa..0x47b9  (15 bytes)
DATA_la_tercera:
	defb 000h,000h,000h,002h,058h,000h,032h,000h,010h,000h,004h,000h,000h,000h,098h	; 47aa  ....X.2........

; ----------------------------------------------------------------------
; DATOS la_cuarta: La cuarta
;   0x47b9..0x47c8  (15 bytes)
DATA_la_cuarta:
	defb 000h,000h,000h,002h,054h,000h,036h,000h,018h,000h,00ah,000h,000h,000h,0d0h	; 47b9  ....T.6........

; ======================================================================
; CODIGO 0x47c8..0x4829  (97 bytes)
; ======================================================================


pon_el_dia:
	ld hl,(0d106h)		;47c8   ; que dia es
	ld de,0b008h		;47cb
	jp pon_cuatro_cifras		;47ce
numero_corto:		; L, en letras, en 47C3
	ld h,000h		;47d1
numero:		; HL en cinco letras, sin ceros delante
	ld bc,0482dh		;47d3   ; la ultima cifra
	exx			;47d6
	ld b,005h		;47d7
L_47D9:
	exx			;47d9
	ld de,0000ah		;47da
	call 0c845h		;47dd   ; HL entre DE: cociente en HL, resto en DE
	ld a,e			;47e0   ; la cifra
	add a,030h		;47e1
	ld (bc),a			;47e3
	dec bc			;47e4
	exx			;47e5
	djnz L_47D9		;47e6
	exx			;47e8
	ld hl,04829h		;47e9   ; las cinco cifras
	ld bc,00400h		;47ec   ; los ceros de delante
L_47EF:
	ld a,(hl)			;47ef   ; los ceros de delante
	cp 030h		;47f0
	ret nz			;47f2
	ld (hl),020h		;47f3   ; en blanco
	inc hl			;47f5
	djnz L_47EF		;47f6
	ret			;47f8   ; ya solo quedan cifras de verdad
pon_cuatro_cifras:
	call numero_y_sigue		;47f9
	ld hl,0482ah		;47fc   ; las cuatro ultimas cifras
	jp 0c854h		;47ff   ; escribe el texto de HL en la columna E y la linea D
pon_tres_cifras:
	ld h,000h		;4802
	call numero_y_sigue		;4804
	ld hl,0482bh		;4807   ; las tres ultimas cifras
	jp 0c854h		;480a   ; escribe el texto de HL en la columna E y la linea D
pon_dos_cifras:
	ld h,000h		;480d
	call numero_y_sigue		;480f
	ld hl,0482ch		;4812   ; las dos ultimas cifras
	jp 0c854h		;4815   ; escribe el texto de HL en la columna E y la linea D
pon_una_cifra:
	ld h,000h		;4818
	call numero_y_sigue		;481a
	ld hl,0482dh		;481d   ; la ultima cifra
	jp 0c854h		;4820   ; escribe el texto de HL en la columna E y la linea D
numero_y_sigue:
	push de			;4823
	call numero		;4824   ; HL en cinco letras, sin ceros delante
	pop de			;4827
	ret			;4828

; ----------------------------------------------------------------------
; DATOS las_cinco_cifras: Las cinco cifras
;   0x4829..0x482a  (1 bytes)
DATA_las_cinco_cifras:
	defb 000h	; 4829

; ----------------------------------------------------------------------
; DATOS las_cuatro_ultimas_cifras: Las cuatro ultimas cifras
;   0x482a..0x482b  (1 bytes)
DATA_las_cuatro_ultimas_cifras:
	defb 000h	; 482a

; ----------------------------------------------------------------------
; DATOS las_tres_ultimas_cifras: Las tres ultimas cifras
;   0x482b..0x482c  (1 bytes)
DATA_las_tres_ultimas_cifras:
	defb 000h	; 482b

; ----------------------------------------------------------------------
; DATOS las_dos_ultimas_cifras: Las dos ultimas cifras
;   0x482c..0x482d  (1 bytes)
DATA_las_dos_ultimas_cifras:
	defb 000h	; 482c

; ----------------------------------------------------------------------
; DATOS la_ultima_cifra: La ultima cifra
;   0x482d..0x482f  (2 bytes)
DATA_la_ultima_cifra:
	defb 000h,0ffh	; 482d

; ======================================================================
; CODIGO 0x482f..0x493b  (268 bytes)
; ======================================================================


pinta_su_ficha:		; Copia la ficha de HL en D0C0 y pinta el lado izquierdo
	ld de,0d0c0h		;482f   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;4832
	ldir		;4835   ; la columna de cada cosa del marco
	ld a,008h		;4837
	ld (0494eh),a		;4839   ; la columna de la cara
	ld (0495dh),a		;483c
	add a,020h		;483f
	ld (0496ch),a		;4841
	ld bc,(0d0c1h)		;4844   ; que heroe es
	xor a			;4848
	call pinta_la_cara		;4849
	ld a,(0d0c1h)		;484c   ; que heroe es
	call pinta_su_nombre		;484f
	ld b,0c0h		;4852
	ld a,(0d0e2h)		;4854   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 2,a		;4857   ; bit 2: solo la primera historia lo usa
	jr z,L_485D		;4859
	ld b,0d0h		;485b
L_485D:
	ld a,b			;485d
	ld (04985h),a		;485e
	ld hl,04977h		;4861   ; la orden que pinta lo que lleva
	call 0c806h		;4864   ; da al VDP la orden de 15 bytes de HL
pinta_los_numeros:
	call pon_los_hombres_abajo		;4867
	call pon_los_hombres		;486a
	call pon_los_mp		;486d
	call pon_el_dinero		;4870
	call pon_el_ataque		;4873
	jp pinta_los_objetos		;4876   ; los ocho huecos, en dos filas de cuatro
pinta_su_nombre:
	ld l,038h		;4879
	call 0c84bh		;487b   ; A por L, en DE
	ld a,e			;487e
	add a,010h		;487f
	ld (0495bh),a		;4881   ; su linea en la lamina
	add a,010h		;4884
	ld (0496ah),a		;4886
	ld hl,04959h		;4889   ; la orden de medio nombre
	call 0c806h		;488c   ; da al VDP la orden de 15 bytes de HL
	ld hl,04968h		;488f   ; la orden del otro medio nombre
	jp 0c806h		;4892   ; da al VDP la orden de 15 bytes de HL
pon_los_hombres_abajo:
	ld l,030h		;4895
	ld a,(0d0f1h)		;4897   ; a quien le toca, de 1 a 4
	dec a			;489a
	call 0c84bh		;489b   ; A por L, en DE
	ld a,e			;489e
	add a,050h		;489f
	ld e,a			;48a1
	ld d,0b0h		;48a2
	ld hl,(0d0dch)		;48a4   ; los hombres que puede llevar
	jp pon_tres_cifras		;48a7
pon_los_hombres:
	ld hl,(0d0c2h)		;48aa   ; sus hombres
	ld de,05828h		;48ad
	jp pon_tres_cifras		;48b0
pon_los_mp:
	ld hl,(0d0c3h)		;48b3   ; sus MP
	ld de,06028h		;48b6
	jp pon_tres_cifras		;48b9
pon_el_dinero:
	ld hl,(0d0cah)		;48bc   ; su dinero
	ld de,06820h		;48bf
	jp pon_cuatro_cifras		;48c2
pon_el_ataque:
	ld hl,(0d0deh)		;48c5   ; los dados de su ataque
	ld de,07020h		;48c8
	call pon_una_cifra		;48cb
	ld hl,(0d0dfh)		;48ce   ; los puntos fijos de su ataque
	ld de,07038h		;48d1
	call pon_una_cifra		;48d4
pon_la_df:
	ld hl,(0d0c5h)		;48d7   ; su DF
	ld de,07820h		;48da
	jp pon_dos_cifras		;48dd
pinta_la_cara:		; C = el heroe; A = que gesto: 0 serio, 1 y 2 en combate, 3 vencido
	ld l,038h		;48e0
	call 0c84bh		;48e2   ; A por L, en DE
	ld a,e			;48e5
	ld (0494ah),a		;48e6   ; la orden que pinta la cara
	ld a,c			;48e9
	ld l,038h		;48ea
	call 0c84bh		;48ec   ; 56 puntos cada uno
	ld a,e			;48ef
	ld (0494ch),a		;48f0   ; el gesto de la cara
	ld hl,0494ah		;48f3   ; la orden que pinta la cara
	jp 0c806h		;48f6   ; da al VDP la orden de 15 bytes de HL
pinta_los_objetos:		; Los ocho huecos, en dos filas de cuatro
	ld a,008h		;48f9
	ld (0493fh),a		;48fb   ; la columna del objeto
	ld a,088h		;48fe
	ld (04941h),a		;4900   ; la linea del objeto
	ld iy,0d0d1h		;4903   ; del primero, el arma
	ld b,008h		;4907
	ld c,004h		;4909
L_490B:
	push bc			;490b
	ld a,(iy+000h)		;490c
	rlca			;490f   ; por ocho: su columna en la lamina
	rlca			;4910
	rlca			;4911   ; el dibujo mide 8 puntos
	ld (0493bh),a		;4912   ; la orden que pinta un objeto
	ld hl,0493bh		;4915   ; la orden que pinta un objeto
	call 0c806h		;4918   ; da al VDP la orden de 15 bytes de HL
	inc iy		;491b
	pop bc			;491d
	dec c			;491e
	jr z,segunda_fila		;491f
	ld a,(0493fh)		;4921   ; la columna del objeto
	add a,010h		;4924
	ld (0493fh),a		;4926   ; la columna del objeto
	djnz L_490B		;4929
	ret			;492b
segunda_fila:
	ld c,004h		;492c
	ld a,008h		;492e
	ld (0493fh),a		;4930   ; la columna del objeto
	ld a,098h		;4933
	ld (04941h),a		;4935   ; la linea del objeto
	djnz L_490B		;4938
	ret			;493a

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_objeto: La orden que pinta un objeto
;   0x493b..0x493f  (4 bytes)
DATA_la_orden_que_pinta_un_objeto:
	defb 000h,000h,0f0h,000h	; 493b

; ----------------------------------------------------------------------
; DATOS la_columna_del_objeto: La columna del objeto
;   0x493f..0x4941  (2 bytes)
DATA_la_columna_del_objeto:
	defb 000h,000h	; 493f

; ----------------------------------------------------------------------
; DATOS la_linea_del_objeto: La linea del objeto
;   0x4941..0x494a  (9 bytes)
DATA_la_linea_del_objeto:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 4941  .........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_cara: La orden que pinta la cara
;   0x494a..0x494c  (2 bytes)
DATA_la_orden_que_pinta_la_cara:
	defb 000h,000h	; 494a

; ----------------------------------------------------------------------
; DATOS el_gesto_de_la_cara: El gesto de la cara
;   0x494c..0x494e  (2 bytes)
DATA_el_gesto_de_la_cara:
	defb 000h,003h	; 494c

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_cara: La columna de la cara
;   0x494e..0x4959  (11 bytes)
DATA_la_columna_de_la_cara:
	defb 008h,000h,008h,000h,038h,000h,038h,000h,000h,000h,0d0h	; 494e  ....8.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_medio_nombre: La orden de medio nombre
;   0x4959..0x495b  (2 bytes)
DATA_la_orden_de_medio_nombre:
	defb 0e0h,000h	; 4959

; ----------------------------------------------------------------------
; DATOS su_linea_en_la_lamina: Su linea en la lamina
;   0x495b..0x4968  (13 bytes)
DATA_su_linea_en_la_lamina:
	defb 000h,003h,008h,000h,040h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 495b  ....@. ......

; ----------------------------------------------------------------------
; DATOS la_orden_del_otro_medio_nombre: La orden del otro medio nombre
;   0x4968..0x4977  (15 bytes)
DATA_la_orden_del_otro_medio_nombre:
	defb 0e0h,000h,000h,003h,028h,000h,040h,000h,018h,000h,010h,000h,000h,000h,0d0h	; 4968  ....(.@........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_lo_que_lleva: La orden que pinta lo que lleva
;   0x4977..0x4986  (15 bytes)
DATA_la_orden_que_pinta_lo_que_lleva:
	defb 030h,000h,0f0h,000h,008h,000h,050h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 4977  0.....P........

; ======================================================================
; CODIGO 0x4986..0x4bd5  (591 bytes)
; ======================================================================


anda:		; Casilla a casilla, mientras queden pasos
	call que_salidas_hay		;4986   ; cuantas salidas tiene la casilla
	ld a,002h		;4989
	cp e			;498b
	jp c,en_un_cruce		;498c   ; mas de dos: es un cruce
L_498F:
	ld bc,(04bd5h)		;498f   ; de donde venia
	ld a,(0d0dbh)		;4993   ; hacia donde va
	bit 0,a		;4996   ; arriba
	jr nz,sigue_hacia_arriba		;4998
	bit 1,a		;499a   ; abajo
	jr nz,sigue_hacia_abajo		;499c
	bit 2,a		;499e   ; izquierda: la opcion de antes
	jr nz,sigue_hacia_la_izquierda		;49a0
	bit 3,a		;49a2   ; derecha
	jr nz,sigue_hacia_la_derecha		;49a4
siguiente_paso:
	ld hl,(0cf5dh)		;49a6   ; el centro de la ventana
	ld (0d0d9h),hl		;49a9   ; en que casilla esta
	ld hl,04696h		;49ac   ; un paso menos
	dec (hl)			;49af
	ld l,(hl)			;49b0
	ld de,08048h		;49b1
	call pon_dos_cifras		;49b4
	call pierde_por_enfermo		;49b7   ; si esta enfermo, pierde un hombre
	call mira_quien_hay		;49ba   ; si hay un jefe o alguien parado, se queda
L_49BD:
	ld a,(04696h)		;49bd   ; lo que ha salido, o los pasos que quedan
	or a			;49c0
	ret z			;49c1
	jp anda		;49c2   ; casilla a casilla, mientras queden pasos
sigue_hacia_arriba:		; Si se puede; si no, gira
	bit 0,b		;49c5
	jr z,gira_desde_arriba		;49c7
	ld de,0ffe0h		;49c9   ; una fila mas arriba
	ld a,011h		;49cc
	jp da_un_paso		;49ce
gira_desde_arriba:
	bit 3,b		;49d1
	jr nz,sigue_hacia_la_derecha		;49d3
	jr sigue_hacia_la_izquierda		;49d5
sigue_hacia_abajo:
	bit 1,b		;49d7
	jp z,gira_desde_arriba		;49d9
	ld de,00020h		;49dc
	ld a,022h		;49df
	jp da_un_paso		;49e1
sigue_hacia_la_izquierda:
	bit 2,b		;49e4
	jp z,gira_desde_la_izquierda		;49e6
	ld de,0ffffh		;49e9   ; las subranuras
	ld a,044h		;49ec
	jp da_un_paso		;49ee
gira_desde_la_izquierda:
	bit 0,b		;49f1
	jr nz,sigue_hacia_arriba		;49f3
	jr sigue_hacia_abajo		;49f5
sigue_hacia_la_derecha:
	bit 3,b		;49f7
	jp z,gira_desde_la_izquierda		;49f9
	ld de,00001h		;49fc
	ld a,088h		;49ff
	jp da_un_paso		;4a01
da_un_paso:
	ld (0d0dbh),a		;4a04   ; hacia donde va
	ld hl,(0d0d9h)		;4a07   ; en que casilla esta
	add hl,de			;4a0a
	call 0c83fh		;4a0b   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;4a0e   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;4a11   ; la ficha del que juega: su turno, de 1 a 4
	ld (04d31h),a		;4a14   ; a quien no hay que pintar
	call pinta_a_los_demas		;4a17   ; A cada uno, si cae dentro de la ventana
	ld hl,06f8dh		;4a1a   ; los dos dibujos del muneco se turnan
	ld a,(hl)			;4a1d
	xor 010h		;4a1e
	ld (hl),a			;4a20
	ld bc,(0d0c0h)		;4a21   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;4a25
	ld a,(0cf55h)		;4a28   ; 1: sin animaciones (F2)
	or a			;4a2b
	jr nz,L_4A33		;4a2c
	ld a,0feh		;4a2e   ; a menos que haya prisa
	call 0c839h		;4a30   ; espera: A vale 256 menos los cuadros
L_4A33:
	ld hl,06f9ch		;4a33   ; la orden que ensena la ventana
	call 0c806h		;4a36   ; da al VDP la orden de 15 bytes de HL
	ld a,012h		;4a39   ; ruido del paso
	call 0c872h		;4a3b   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d6c8h)		;4a3e   ; la casilla en la que esta: el centro de la ventana
	cp 002h		;4a41   ; 02: una ciudad
	jp nz,siguiente_paso		;4a43
	ld b,001h		;4a46   ; el ordenador entra
	ld hl,(0d0d9h)		;4a48   ; en que casilla esta
	ld de,(0d0e8h)		;4a4b   ; la ultima ciudad en la que ha estado
	xor a			;4a4f   ; pero no en la que acaba de estar
	sbc hl,de		;4a50
	jr nz,L_4A63		;4a52
	ld b,002h		;4a54
	ld hl,(0d0cah)		;4a56   ; su dinero
	ld de,000c8h		;4a59   ; ni con menos de 200 monedas
	xor a			;4a5c
	sbc hl,de		;4a5d
	jr c,L_4A63		;4a5f
	ld b,001h		;4a61
L_4A63:
	ld a,b			;4a63
	ld (05663h),a		;4a64   ; lo que contestara el ordenador
	ld a,022h		;4a67   ; texto 22: ¿Entras en la aldea?
	call dice		;4a69   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4a6c   ; dijo que no
	or a			;4a6f
	jp nz,siguiente_paso		;4a70
	ld hl,0d0e2h		;4a73   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4a76   ; aviso 5: suceso ya visto
	ld hl,04696h		;4a78   ; se le acaba el turno
	ld (hl),000h		;4a7b
	call 00f87h		;4a7d   ; calla
	ld a,(05650h)		;4a80   ; si no hay dibujos encima, ya esta en la memoria
	cp 0ffh		;4a83
	jr nz,carga_la_ciudad		;4a85
	ld a,(05653h)		;4a87   ; los generales se cargan donde la ciudad
	cp 001h		;4a8a
	jr nz,entra_en_la_ciudad		;4a8c
carga_la_ciudad:
	ld hl,000fch		;4a8e   ; los cuatro que atienden y los monos
	ld b,016h		;4a91   ; 22 sectores
	call 0c80ch		;4a93   ; B sectores desde el HL, a 8000
	ld hl,08000h		;4a96   ; la lista de los nombres de los generales
	ld de,08000h		;4a99
	call 0c821h		;4a9c   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,00112h		;4a9f   ; los voluntarios y los tres arboles
	ld b,010h		;4aa2   ; 16 sectores
	call 0c80ch		;4aa4   ; B sectores desde el HL, a 8000
	ld hl,08000h		;4aa7   ; la lista de los nombres de los generales
	ld de,0b800h		;4aaa
	call 0c821h		;4aad   ; descomprime HL en la VRAM, DE; primera mitad
carga_el_programa_de_la_ciudad:
	ld hl,00122h		;4ab0   ; el programa
	ld b,00ah		;4ab3   ; 10 sectores
	call 0c80ch		;4ab5   ; B sectores desde el HL, a 8000
	ld hl,0ffffh		;4ab8   ; las subranuras
	ld (05650h),hl		;4abb   ; que lamina hay cargada
	ld h,000h		;4abe
	ld (05652h),hl		;4ac0   ; que textos hay cargados
entra_en_la_ciudad:
	call 08000h		;4ac3   ; la ciudad
	xor a			;4ac6   ; los textos comunes
	call pon_los_textos		;4ac7
	ld hl,04cf6h		;4aca
	ld (0cfa9h),hl		;4acd   ; que hace el ordenador ante un si o no
	ld hl,(0cf5dh)		;4ad0   ; el centro de la ventana
	ld (0d0d9h),hl		;4ad3   ; en que casilla esta
	jp L_4487		;4ad6
pinta_su_muneco:		; B = el heroe
	ld a,0c0h		;4ad9
	ld (06f91h),a		;4adb   ; la columna donde va
	ld a,030h		;4ade
	ld (06f93h),a		;4ae0   ; la linea donde va
	ld a,b			;4ae3
	rlca			;4ae4
	rlca			;4ae5   ; por 56: es lo que mide cada heroe en la lamina
	rlca			;4ae6   ; que heroe es
	ld c,a			;4ae7
	rlca			;4ae8
	ld b,a			;4ae9
	rlca			;4aea
	add a,b			;4aeb
	add a,c			;4aec
	ld (06f8fh),a		;4aed   ; que heroe
	ld hl,06f8dh		;4af0   ; la orden que pinta el muneco
	jp 0c806h		;4af3   ; da al VDP la orden de 15 bytes de HL
pinta_a_los_demas:		; A cada uno, si cae dentro de la ventana
	ld iy,0d000h		;4af6   ; las fichas de los cuatro
	xor a			;4afa
	ld (06b0ch),a		;4afb   ; cuantos lleva
L_4AFE:
	ld a,(0452eh)		;4afe   ; 1: se esta mirando el mapa
	or a			;4b01
	jr nz,L_4B0C		;4b02
	ld a,(04d31h)		;4b04   ; a quien no hay que pintar
	cp (iy+000h)		;4b07   ; su turno
	jr z,L_4B44		;4b0a
L_4B0C:
	ld e,(iy+019h)		;4b0c   ; en que casilla esta
	ld d,(iy+01ah)		;4b0f   ; su casilla, el byte alto
	ld hl,(0cf5dh)		;4b12   ; la esquina de la ventana
	ld bc,0ff9dh		;4b15
	add hl,bc			;4b18
	ld (0cf5bh),hl		;4b19   ; la esquina de la ventana
	ld b,007h		;4b1c
L_4B1E:
	push bc			;4b1e
	ld hl,(0cf5bh)		;4b1f   ; la fila de arriba
	xor a			;4b22
	sbc hl,de		;4b23
	jr z,L_4B29		;4b25
	jr nc,L_4B37		;4b27
L_4B29:
	ld bc,00007h		;4b29   ; siete casillas a la derecha
	ld hl,(0cf5bh)		;4b2c   ; la esquina de la ventana
	add hl,bc			;4b2f
	xor a			;4b30
	sbc hl,de		;4b31
	jr z,L_4B37		;4b33
	jr nc,pinta_al_otro		;4b35
L_4B37:
	ld hl,(0cf5bh)		;4b37   ; una fila mas abajo
	ld bc,00020h		;4b3a
	add hl,bc			;4b3d
	ld (0cf5bh),hl		;4b3e   ; la esquina de la ventana
	pop bc			;4b41
	djnz L_4B1E		;4b42
L_4B44:
	ld de,00030h		;4b44
	add iy,de		;4b47
	ld hl,06b0ch		;4b49   ; cuantos lleva
	ld a,(hl)			;4b4c
	cp 003h		;4b4d
	ret z			;4b4f
	inc (hl)			;4b50
	jp L_4AFE		;4b51
pinta_al_otro:
	ex de,hl			;4b54
	ld de,(0cf5bh)		;4b55   ; la esquina de la ventana
	xor a			;4b59
	sbc hl,de		;4b5a
	ld a,l			;4b5c
	add a,a			;4b5d   ; por 16: la columna en la pantalla
	add a,a			;4b5e
	add a,a			;4b5f
	add a,a			;4b60
	add a,090h		;4b61
	ld (06fafh),a		;4b63
	pop bc			;4b66
	ld a,007h		;4b67
	sub b			;4b69
	add a,a			;4b6a   ; por 16: la linea
	add a,a			;4b6b
	add a,a			;4b6c
	add a,a			;4b6d
	ld (06fb1h),a		;4b6e
	ld a,(iy+001h)		;4b71   ; que heroe es
	rlca			;4b74
	rlca			;4b75
	rlca			;4b76   ; que heroe es
	ld c,a			;4b77
	rlca			;4b78
	ld b,a			;4b79
	rlca			;4b7a
	add a,b			;4b7b
	add a,c			;4b7c
	ld (06fadh),a		;4b7d
	ld hl,06fabh		;4b80   ; la orden que pinta el muneco de otro
	call 0c806h		;4b83   ; da al VDP la orden de 15 bytes de HL
	jr L_4B44		;4b86
que_salidas_hay:		; B: un bit por lado; E: cuantas. Se anda por las baldosas menores de 0A
	ld a,(0d6c8h)		;4b88   ; el centro
	cp 003h		;4b8b   ; 03: la puerta de una muralla
	jr z,cruza_la_puerta		;4b8d
	ld e,000h		;4b8f
	ld b,000h		;4b91
	ld a,(0d6c1h)		;4b93   ; la de arriba
	ld c,001h		;4b96
	call mira_un_lado		;4b98
	ld a,(0d6cfh)		;4b9b   ; la de abajo
	ld c,002h		;4b9e
	call mira_un_lado		;4ba0
	ld a,(0d6c7h)		;4ba3   ; la de la izquierda
	ld c,004h		;4ba6
	call mira_un_lado		;4ba8
	ld a,(0d6c9h)		;4bab   ; la de la derecha
	ld c,008h		;4bae
	call mira_un_lado		;4bb0
	ld c,e			;4bb3
	ld (04bd5h),bc		;4bb4   ; los lados que tiene abiertos la casilla
	ld a,b			;4bb8
	ret			;4bb9
mira_un_lado:
	cp 011h		;4bba   ; 11: la cabana de Kongming tambien se pisa
	jr z,L_4BC1		;4bbc
	cp 00ah		;4bbe   ; 0A o mas no se pisa
	ret nc			;4bc0
L_4BC1:
	ld a,b			;4bc1   ; su bit
	or c			;4bc2
	ld b,a			;4bc3
	inc e			;4bc4   ; y una salida mas
	ret			;4bc5
cruza_la_puerta:		; La puerta de una muralla: aparece al otro lado
	ld hl,00364h		;4bc6   ; columna 4, fila 27
	ld (0d0d9h),hl		;4bc9   ; en que casilla esta
	ld hl,00302h		;4bcc
	ld (04bd5h),hl		;4bcf   ; los lados que tiene abiertos la casilla
	ld e,l			;4bd2
	ld a,h			;4bd3
	ret			;4bd4

; ----------------------------------------------------------------------
; DATOS los_lados_que_tiene_abiertos_la_casill: Los lados que tiene abiertos
;   la casilla
;   0x4bd5..0x4bd7  (2 bytes)
DATA_los_lados_que_tiene_abiertos_la_casill:
	defb 000h,000h	; 4bd5

; ======================================================================
; CODIGO 0x4bd7..0x4d31  (346 bytes)
; ======================================================================


en_un_cruce:
	call cruce_obligado		;4bd7   ; hay cruces en los que no se elige
	ld a,021h		;4bda   ; texto 21: El camino se bifurca. Tira el dado.
	call dice		;4bdc   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86ch		;4bdf   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_4BE9		;4be2
	call 0c86fh		;4be4   ; los 30 cuadros que el ordenador espera antes de contestar
	jr L_4BF3		;4be7
L_4BE9:
	call espera_un_cuadro		;4be9
	ld a,(0cf49h)		;4bec   ; lo que se acaba de apretar
	bit 4,a		;4bef   ; la barra
	jr z,L_4BE9		;4bf1
L_4BF3:
	ld hl,0cf94h		;4bf3   ; la orden que borra el cuadro de texto
	call 0c806h		;4bf6   ; da al VDP la orden de 15 bytes de HL
	ld a,(04696h)		;4bf9   ; lo que ha salido, o los pasos que quedan
	ld (04697h),a		;4bfc   ; los pasos que quedaban
	ld a,001h		;4bff   ; 1 dado
	call echa_los_dados		;4c01
	call espera_los_dados		;4c04   ; hasta que se paren todos
	ld hl,04d49h		;4c07   ; y otros que piden sacar un numero
	ld b,002h		;4c0a
	call busca_la_casilla		;4c0c   ; en una lista de tres bytes
	push af			;4c0f
	call suma_los_dados		;4c10
	pop bc			;4c13
	cp b			;4c14   ; no ha llegado
	jr c,L_4C36		;4c15
	ld a,(0d0dbh)		;4c17   ; hacia donde va
	and 00fh		;4c1a
	srl a		;4c1c
	ld e,a			;4c1e
	ld d,000h		;4c1f
	ld hl,04d32h		;4c21   ; por donde se sigue si se ha sacado
	add hl,de			;4c24
	ld a,(hl)			;4c25
	ld bc,(04bd5h)		;4c26   ; los lados que tiene abiertos la casilla
	and b			;4c2a
	ld b,a			;4c2b
	ld a,(0d0dbh)		;4c2c   ; hacia donde va
	and 00fh		;4c2f
	cpl			;4c31   ; si no, se quita ese lado
	and b			;4c32
	ld (0d0dbh),a		;4c33   ; hacia donde va
L_4C36:
	call espera_un_poco		;4c36
	call borra_los_dados		;4c39   ; las seis fichas de los dados, a cero
	ld a,(04697h)		;4c3c   ; los pasos que quedaban
	ld (04696h),a		;4c3f   ; lo que ha salido, o los pasos que quedan
	ld bc,(04bd5h)		;4c42   ; los lados que tiene abiertos la casilla
	jp L_498F		;4c46
cruce_obligado:
	ld hl,04d37h		;4c49   ; los cruces en los que no se elige
	ld b,006h		;4c4c
	call busca_la_casilla		;4c4e   ; en una lista de tres bytes
	ret c			;4c51
	ld (0d0dbh),a		;4c52   ; hacia donde va
	pop hl			;4c55
	jp L_498F		;4c56
busca_la_casilla:		; En una lista de tres bytes: casilla y numero
	ld de,(0d0d9h)		;4c59   ; en que casilla esta
mira_una_casilla:
	ld a,e			;4c5d   ; la columna y la fila bajas
	cp (hl)			;4c5e   ; el byte bajo
	jr nz,la_siguiente_casilla		;4c5f
	inc hl			;4c61
	ld a,d			;4c62   ; y el byte alto
	cp (hl)			;4c63
	jr z,es_esa_casilla		;4c64
L_4C66:
	inc hl			;4c66
	inc hl			;4c67
	djnz mira_una_casilla		;4c68
	scf			;4c6a   ; no esta: con acarreo
	ret			;4c6b
la_siguiente_casilla:
	inc hl			;4c6c
	jr L_4C66		;4c6d
es_esa_casilla:
	inc hl			;4c6f
	xor a			;4c70
	ld a,(hl)			;4c71   ; su numero
	ret			;4c72
mira_quien_hay:
	ld iy,0d000h		;4c73   ; las fichas de los cuatro
	ld b,004h		;4c77
L_4C79:
	ld a,(0d0c0h)		;4c79   ; la ficha del que juega: su turno, de 1 a 4
	cp (iy+000h)		;4c7c   ; su turno
	jr z,L_4CAC		;4c7f
	bit 0,(iy+022h)		;4c81   ; si ese esta retenido
	jr z,L_4CAC		;4c85
	ld hl,(0d0d9h)		;4c87   ; en que casilla esta
	ld e,(iy+019h)		;4c8a   ; esta en la misma casilla
	ld d,(iy+01ah)		;4c8d   ; su casilla, el byte alto
	xor a			;4c90
	sbc hl,de		;4c91
	jr nz,L_4CAC		;4c93
	pop hl			;4c95   ; no se sigue andando
	pop hl			;4c96
	xor a			;4c97
	ld (04696h),a		;4c98   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4c9b   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4c9e   ; aviso 5: suceso ya visto
	ld l,(iy+023h)		;4ca0   ; lo mismo que le pasa a el
	ld h,(iy+024h)		;4ca3   ; la rutina, el byte alto
	call 0c869h		;4ca6   ; para llamar a la rutina que diga HL
	jp L_4126		;4ca9
L_4CAC:
	ld de,00030h		;4cac
	add iy,de		;4caf
	djnz L_4C79		;4cb1
	ld hl,05771h		;4cb3   ; las casillas de los jefes
	call busca_el_suceso		;4cb6   ; en la lista
	ret c			;4cb9
	ld hl,0d0e2h		;4cba   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4cbd   ; aviso 5: suceso ya visto
	ex de,hl			;4cbf
	xor a			;4cc0
	ld (0688fh),a		;4cc1   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call 0c869h		;4cc4   ; para llamar a la rutina que diga HL
	call 0c80fh		;4cc7   ; limpia el cuadro de texto
	xor a			;4cca
	ld (04696h),a		;4ccb   ; lo que ha salido, o los pasos que quedan
	ret			;4cce
pierde_por_enfermo:
	ld a,(0d0e2h)		;4ccf   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,a		;4cd2   ; bit 1: enfermo
	ret z			;4cd4
	ld hl,0d0c2h		;4cd5   ; sus hombres
	dec (hl)			;4cd8
	call pon_los_hombres		;4cd9
	ld a,(0d0c2h)		;4cdc   ; sus hombres
	or a			;4cdf
	ret nz			;4ce0
	xor a			;4ce1   ; sin hombres se acaba
	ld (04696h),a		;4ce2   ; lo que ha salido, o los pasos que quedan
	ld a,008h		;4ce5   ; musica de un golpe malo
	call 0c872h		;4ce7   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;4cea
	ld hl,0d0e2h		;4ced   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4cf0   ; aviso 5: suceso ya visto
	pop hl			;4cf2
	jp L_49BD		;4cf3
contesta_el_ordenador:		; Lo que hace ante un si o no
	call 0c86fh		;4cf6   ; un cuadro
	ld a,(05663h)		;4cf9   ; lo que contestara el ordenador
	bit 0,a		;4cfc   ; arriba
	jr nz,dice_que_si		;4cfe
	bit 1,a		;4d00   ; bit 1: que diga que no
	jr nz,dice_que_no		;4d02
	call 0c84eh		;4d04   ; un numero al azar de 0 a 255, en A
	and 07fh		;4d07   ; si no hay orden, a cara o cruz
	cp 03fh		;4d09
	jr c,dice_que_no		;4d0b
dice_que_si:
	jp 0c863h		;4d0d   ; da por contestado el si o no
dice_que_no:
	ld hl,0cfb1h		;4d10   ; la respuesta: 0 si, 1 no
	ld (hl),001h		;4d13
	ld a,013h		;4d15   ; ruido de mover la flecha
	call 0c872h		;4d17   ; toca lo que diga A y, si es musica, la apunta
	ld bc,02024h		;4d1a
	ld hl,0cfb2h		;4d1d   ; la flecha del SI
	ld (hl),b			;4d20
	ld a,c			;4d21
	ld (0cfb5h),a		;4d22   ; la flecha del NO
	ld de,09848h		;4d25
	call 0c854h		;4d28   ; escribe el texto de HL en la columna E y la linea D
	call 0c86fh		;4d2b   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c863h		;4d2e   ; da por contestado el si o no

; ----------------------------------------------------------------------
; DATOS a_quien_no_hay_que_pintar: A quien no hay que pintar
;   0x4d31..0x4d32  (1 bytes)
DATA_a_quien_no_hay_que_pintar:
	defb 000h	; 4d31

; ----------------------------------------------------------------------
; DATOS de_los_bits_de_la_direccion_al: De los bits de la direccion al otro
;   lado del cruce
;   0x4d32..0x4d37  (5 bytes)
DATA_de_los_bits_de_la_direccion_al:
	defb 00dh,00eh,007h,000h,00bh	; 4d32

; ----------------------------------------------------------------------
; DATOS los_cruces_en_los_que_no_se: Los cruces en los que no se elige
;   0x4d37..0x4d49  (18 bytes)
DATA_los_cruces_en_los_que_no_se:
	defb 03bh,007h,008h,056h,007h,008h,02ch,009h,004h,09ch,004h,001h,014h,001h,008h,088h	; 4d37  ;..V..,.........
	defb 001h,008h	; 4d47

; ----------------------------------------------------------------------
; DATOS los_cruces_que_piden_un_numero: Los cruces que piden un numero
;   0x4d49..0x4d4f  (6 bytes)
DATA_los_cruces_que_piden_un_numero:
	defb 0d2h,008h,004h,0adh,005h,003h	; 4d49

; ======================================================================
; CODIGO 0x4d4f..0x5650  (2305 bytes)
; ======================================================================


mira_la_casilla:		; Al pararse
	xor a			;4d4f
	ld (05663h),a		;4d50   ; lo que contestara el ordenador
	ld hl,056bdh		;4d53   ; que pasa en cada casilla
	call busca_el_suceso		;4d56   ; en la lista
	ret c			;4d59
	ld hl,0d0e2h		;4d5a   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4d5d   ; aviso 5: suceso ya visto
	ex de,hl			;4d5f
	jp (hl)			;4d60   ; salta ahi
busca_el_suceso:		; En la lista: cuantas casillas, la rutina y las casillas
	ld de,(0d0d9h)		;4d61   ; en que casilla esta
mira_una_rutina:
	ld a,(hl)			;4d65   ; 0: no hay mas
	or a			;4d66
	jr z,no_hay_suceso		;4d67
	inc hl			;4d69
	ld c,(hl)			;4d6a   ; la rutina
	inc hl			;4d6b
	ld b,(hl)			;4d6c
	inc hl			;4d6d
	push bc			;4d6e   ; cuantas casillas lleva
	ld b,a			;4d6f
compara_la_casilla:
	ld a,e			;4d70   ; la columna y la fila bajas
	cp (hl)			;4d71   ; el byte bajo
	jr nz,otra_casilla		;4d72
	inc hl			;4d74
	ld a,d			;4d75   ; y el alto
	cp (hl)			;4d76
	jr z,es_esta		;4d77
	inc hl			;4d79
	inc c			;4d7a
	djnz compara_la_casilla		;4d7b
	pop bc			;4d7d
	jr mira_una_rutina		;4d7e
otra_casilla:
	inc hl			;4d80
	inc hl			;4d81
	inc c			;4d82
	djnz compara_la_casilla		;4d83   ; cuantas quedan
	pop bc			;4d85
	jr mira_una_rutina		;4d86
no_hay_suceso:
	ld a,(0d0e2h)		;4d88   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 5,a		;4d8b   ; aviso 5: suceso ya visto
	jr nz,L_4D93		;4d8d
	bit 3,a		;4d8f   ; bit 3: alguien le ha preparado una emboscada
	jr nz,L_4D95		;4d91
L_4D93:
	scf			;4d93
	ret			;4d94
L_4D95:
	ld a,(04696h)		;4d95   ; lo que ha salido, o los pasos que quedan
	or a			;4d98
	jr nz,L_4D93		;4d99
	ld de,suceso_emboscada		;4d9b
	xor a			;4d9e
	ret			;4d9f
es_esta:
	dec hl			;4da0
	ld (05664h),hl		;4da1   ; para poder borrarla despues
	pop de			;4da4
	xor a			;4da5
	ret			;4da6
suceso_ciruelas:
	ld a,002h		;4da7   ; la escena 2 de esta historia
	ld bc,00002h		;4da9   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4dac
	call 0c85ah		;4daf   ; pasa el dibujo que hay preparado a la ventana grande
	xor a			;4db2   ; texto 00: Más adelante hay un bosque de ciruelos. «¡Oh! ¡Vamos a poder comer...
	call dice		;4db3   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4db6   ; el ordenador solo hace una pausa
	ld a,(0d0e2h)		;4db9   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 4,a		;4dbc   ; bit 4: el que tiene el libro de medicina. Nadie lo pone nunca
	jr nz,ciruelas_maduras		;4dbe
	call 0c84eh		;4dc0   ; un numero al azar de 0 a 255, en A
	and 003h		;4dc3   ; al azar, de 0 a 3
	jr z,L_4DCF		;4dc5
	cp 001h		;4dc7
	jr z,ciruelas_verdes		;4dc9
	cp 002h		;4dcb
	jr z,ciruelas_maduras		;4dcd
L_4DCF:
	ld a,003h		;4dcf   ; 0 y 3: los hombres comen y siguen
	call dice		;4dd1   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;4dd4   ; el ordenador solo hace una pausa
ciruelas_verdes:
	call dice		;4dd7   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;4dda   ; musica de un golpe malo
	call 0c872h		;4ddc   ; toca lo que diga A y, si es musica, la apunta
	ld a,001h		;4ddf   ; pierde un turno
	ld (0d0e0h),a		;4de1   ; turnos que descansa, y lo que gana
	jp espera_la_barra		;4de4   ; el ordenador solo hace una pausa
ciruelas_maduras:
	ld a,002h		;4de7   ; texto 02: «¡Bien! Dad ciruelas a los heridos.» Los soldados comen las ciruelas y...
	call dice		;4de9   ; escribe en el cuadro el texto A de la lista de A800
	ld a,007h		;4dec   ; musica de alegria
	call 0c872h		;4dee   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0dch)		;4df1   ; todos los hombres
	ld (0d0c2h),a		;4df4   ; sus hombres
	jp espera_la_barra		;4df7   ; el ordenador solo hace una pausa
suceso_rio:		; Hay que sacar un 1 o un 6
	xor a			;4dfa   ; la lamina 0
	ld bc,00000h		;4dfb   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4dfe
	call 0c85ah		;4e01   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;4e04   ; texto 04: El dios del río está de mal humor: baja revuelto y no parece que se...
	call dice		;4e06   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4e09   ; el ordenador solo hace una pausa
	ld a,001h		;4e0c   ; 1 dado
	call echa_los_dados		;4e0e
	call espera_los_dados		;4e11   ; hasta que se paren todos
	call 0c80fh		;4e14   ; limpia el cuadro de texto
	call suma_los_dados		;4e17
	cp 001h		;4e1a
	jr z,cruza_el_rio		;4e1c
	cp 006h		;4e1e
	jr z,cruza_el_rio		;4e20
	xor a			;4e22
	ld (04696h),a		;4e23   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4e26   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 0,(hl)		;4e29   ; bit 0: se queda aqui
	ld hl,suceso_rio		;4e2b   ; en el proximo turno, lo mismo
	ld (0d0e3h),hl		;4e2e   ; la rutina que lo retiene
	ld a,008h		;4e31   ; musica de un golpe malo
	call 0c872h		;4e33   ; toca lo que diga A y, si es musica, la apunta
	ld a,006h		;4e36   ; texto 06: «¡Nada! La oración no llega.» [héroe] tendrá que quedarse aquí un tiempo.
	call dice_y_espera		;4e38
	jp borra_los_dados		;4e3b   ; las seis fichas de los dados, a cero
cruza_el_rio:
	ld hl,056cbh		;4e3e   ; las once casillas de rio: la que se cruza deja de serlo
	ld b,006h		;4e41
	call borra_de_la_lista		;4e43
	call suelta_a_los_retenidos		;4e46   ; y suelta a los que esten esperando en ella
	ld a,002h		;4e49
	ld (04696h),a		;4e4b   ; y anda dos pasos
	ld a,005h		;4e4e   ; texto 05: «¡Bien! El río se ha calmado.» [héroe] construye balsas y cruza.
	call dice_y_espera		;4e50
	jp borra_los_dados		;4e53   ; las seis fichas de los dados, a cero
suceso_enfermedad:		; Un hombre menos por casilla, hasta curarse
	xor a			;4e56   ; la lamina 0
	ld bc,00001h		;4e57   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;4e5a
	call 0c85ah		;4e5d   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,0d0e2h		;4e60   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 1,(hl)		;4e63   ; bit 1: enfermo
	ld a,008h		;4e65   ; musica de un golpe malo
	call 0c872h		;4e67   ; toca lo que diga A y, si es musica, la apunta
	ld a,007h		;4e6a   ; texto 07: Uno cayó enfermo, y el mal se extiende entre los soldados en un abrir y...
	jp dice_y_espera		;4e6c
suceso_langostas:
	ld a,004h		;4e6f   ; la lamina 4
	ld bc,00000h		;4e71   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4e74
	call 0c85ah		;4e77   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,008h		;4e7a   ; musica de un golpe malo
	call 0c872h		;4e7c   ; toca lo que diga A y, si es musica, la apunta
	ld a,008h		;4e7f   ; texto 08: «¡Mirad eso!» Una nube de langostas que tapa el cielo se come todo lo...
	call dice		;4e81   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0c2h)		;4e84   ; sus hombres
	srl a		;4e87   ; la mitad de los hombres
	ld (0d0c2h),a		;4e89   ; sus hombres
	call pon_los_hombres		;4e8c
	call espera_la_barra		;4e8f   ; el ordenador solo hace una pausa
	jp mira_si_queda_alguien		;4e92
suceso_edicto:
	ld a,004h		;4e95   ; la lamina 4
	ld bc,00002h		;4e97   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4e9a
	call 0c85ah		;4e9d   ; pasa el dibujo que hay preparado a la ventana grande
	ld e,009h		;4ea0   ; +9: la fama
	call suma_una_cualidad		;4ea2
	ld a,009h		;4ea5   ; texto 09: «¿Ese que pasa es el ejército del general [héroe]?» «Así es, como...
	call dice_y_espera		;4ea7
	jp borra_el_suceso		;4eaa   ; cada casilla vale una vez
suceso_tigre:
	call 00f87h		;4ead   ; calla
	ld a,003h		;4eb0   ; la lamina 3
	ld bc,00000h		;4eb2   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4eb5
	call 0c85ah		;4eb8   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;4ebb   ; musica de los encargos
	call 0c872h		;4ebd   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0c2h)		;4ec0   ; el ordenador acepta con 25 hombres o mas
	cp 019h		;4ec3
	jr c,L_4ECC		;4ec5
	ld a,001h		;4ec7
	ld (05663h),a		;4ec9   ; lo que contestara el ordenador
L_4ECC:
	ld a,00ah		;4ecc   ; texto 0A: Al pasar por una aldea, los aldeanos acuden con una petición. «Os lo...
	call dice		;4ece   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4ed1   ; la respuesta: 0 si, 1 no
	or a			;4ed4
	jr z,lucha_con_el_tigre		;4ed5
	ld e,006h		;4ed7   ; +6: la virtud
	call resta_una_cualidad		;4ed9   ; no baja de 0
	ld a,00eh		;4edc   ; texto 0E: «Somos un ejército de voluntarios que quiere devolver la paz al mundo...
	call dice_y_espera		;4ede
	jp vuelve_la_musica_del_mapa		;4ee1
lucha_con_el_tigre:
	ld a,00bh		;4ee4   ; texto 0B: «Dejadlo de nuestra cuenta: ante mi ejército, un tigre no es nada que...
	call dice_y_espera		;4ee6
	ld a,01bh		;4ee9   ; contra Tigre devorador de hombres
	call combate		;4eeb
	ld a,(0688fh)		;4eee   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;4ef1   ; bit 2: ha perdido
	jr nz,L_4F05		;4ef3
	ld e,008h		;4ef5   ; +8: la fuerza
	call suma_una_cualidad		;4ef7
	ld a,00ch		;4efa   ; texto 0C: Tras un duro combate, [héroe] y los suyos matan al tigre. La fuerza de...
	call dice_y_espera		;4efc
	call vuelve_la_musica_del_mapa		;4eff
	jp borra_el_suceso		;4f02   ; cada casilla vale una vez
L_4F05:
	ld a,00dh		;4f05   ; texto 0D: «¡No hay quien pueda con ese monstruo!» Los soldados huyen a cuál más...
	call dice_y_espera		;4f07
	jp vuelve_la_musica_del_mapa		;4f0a
suceso_dique:
	call 00f87h		;4f0d   ; calla
	ld a,003h		;4f10   ; la lamina 3
	ld bc,00000h		;4f12   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4f15
	call 0c85ah		;4f18   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;4f1b   ; musica de los encargos
	call 0c872h		;4f1d   ; toca lo que diga A y, si es musica, la apunta
	call 0c86ch		;4f20   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_4F35		;4f23
	ld hl,(0d0cah)		;4f25   ; su dinero
	ld de,002bch		;4f28   ; el ordenador, con 700 monedas
	xor a			;4f2b
	sbc hl,de		;4f2c
	jr c,L_4F35		;4f2e
	ld a,001h		;4f30
	ld (05663h),a		;4f32   ; lo que contestara el ordenador
L_4F35:
	ld a,00fh		;4f35   ; texto 0F: A la orilla del gran río se acercan unos aldeanos. «¡E-esperad, por...
	call dice		;4f37   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4f3a   ; la respuesta: 0 si, 1 no
	or a			;4f3d
	jr nz,no_hay_dique		;4f3e
	ld hl,(0d0cah)		;4f40   ; su dinero
	ld de,001f4h		;4f43   ; las 500 que cuesta
	xor a			;4f46
	sbc hl,de		;4f47
	jr c,no_hay_dique		;4f49
	ld (0d0cah),hl		;4f4b   ; su dinero
	ld a,010h		;4f4e   ; texto 10: «Entendido. No puedo quedarme mirando las penas del pueblo. Os haré el...
	call dice		;4f50   ; escribe en el cuadro el texto A de la lista de A800
	ld e,007h		;4f53   ; +7: la inteligencia
	call suma_una_cualidad		;4f55
	call pon_el_dinero		;4f58
	call borra_el_suceso		;4f5b   ; cada casilla vale una vez
	call espera_la_barra		;4f5e   ; el ordenador solo hace una pausa
	jp vuelve_la_musica_del_mapa		;4f61
no_hay_dique:
	ld e,009h		;4f64   ; +9: la fama
	call resta_una_cualidad		;4f66   ; no baja de 0
	ld a,011h		;4f69   ; texto 11: «Hum... Me gustaría echaros una mano, pero tenemos prisa. Pedídselo...
	call dice_y_espera		;4f6b
	jp vuelve_la_musica_del_mapa		;4f6e
suceso_ermitano:
	ld a,002h		;4f71   ; la lamina 2
	ld bc,00001h		;4f73   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;4f76
	call 0c85ah		;4f79   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,012h		;4f7c   ; texto 12: Entre la niebla de las montañas aparece, no se sabe de dónde, un...
	call dice		;4f7e   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4f81   ; la respuesta: 0 si, 1 no
	or a			;4f84
	jr nz,lo_echa		;4f85
	ld a,012h		;4f87   ; dos turnos, y un punto
	ld (0d0e0h),a		;4f89   ; turnos que descansa, y lo que gana
	ld a,006h		;4f8c   ; en la cualidad 6: la virtud
	ld (0d0e1h),a		;4f8e   ; que cualidad gana
	ld a,013h		;4f91   ; texto 13: «Tenéis razón: quien quiere estar por encima de los hombres necesita la...
	call dice_y_espera		;4f93
	jp borra_el_suceso		;4f96   ; cada casilla vale una vez
lo_echa:
	ld e,007h		;4f99
	call resta_una_cualidad		;4f9b   ; no baja de 0
	ld a,014h		;4f9e   ; texto 14: «¡Déjate de bromas! ¿Quién va a ser discípulo de un hechicero? No me...
	jp dice_y_espera		;4fa0
suceso_nieve:		; Hay que sacar un 6
	ld a,001h		;4fa3   ; la lamina 1
	ld bc,00000h		;4fa5   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4fa8
	call 0c85ah		;4fab   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,015h		;4fae   ; texto 15: Una ventisca cierra el paso a [héroe]. «¡Maldita sea! Así no hay manera...
	call dice		;4fb0   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4fb3   ; el ordenador solo hace una pausa
	ld a,001h		;4fb6   ; 1 dado
	call echa_los_dados		;4fb8
	call espera_los_dados		;4fbb   ; hasta que se paren todos
	call 0c80fh		;4fbe   ; limpia el cuadro de texto
	call suma_los_dados		;4fc1   ; con otro numero, se queda
	cp 006h		;4fc4
	jr z,L_4FE4		;4fc6
	xor a			;4fc8
	ld (04696h),a		;4fc9   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4fcc   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 0,(hl)		;4fcf   ; bit 0: se queda aqui
	ld hl,suceso_nieve		;4fd1   ; en el proximo turno, lo mismo
	ld (0d0e3h),hl		;4fd4   ; la rutina que lo retiene
	ld a,008h		;4fd7   ; musica de un golpe malo
	call 0c872h		;4fd9   ; toca lo que diga A y, si es musica, la apunta
	ld a,017h		;4fdc   ; texto 17: «¡Hum! La ventisca va a más.» [héroe] tendrá que esperar aquí a que amaine.
	call dice_y_espera		;4fde
	jp borra_los_dados		;4fe1   ; las seis fichas de los dados, a cero
L_4FE4:
	ld hl,05742h		;4fe4   ; las casillas de nieve
	ld b,002h		;4fe7
	call borra_de_la_lista		;4fe9
	call suelta_a_los_retenidos		;4fec   ; A los que esten en esta misma casilla
	ld a,001h		;4fef
	ld (04696h),a		;4ff1   ; lo que ha salido, o los pasos que quedan
	ld a,016h		;4ff4   ; texto 16: «¡Oh! Ya nieva menos. ¡Todos deprisa, a cruzar la montaña!» [héroe]...
	call dice_y_espera		;4ff6
	jp borra_los_dados		;4ff9   ; las seis fichas de los dados, a cero
suceso_libro:		; Hua Tuo le da su libro de medicina. Lo dice, y no le da nada
	ld a,004h		;4ffc   ; la escena de Hua Tuo
	ld bc,00001h		;4ffe   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;5001
	call 0c85ah		;5004   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,018h		;5007   ; el texto 18
	call dice_y_espera		;5009
	jp borra_el_suceso		;500c   ; cada casilla vale una vez
suceso_campo_de_batalla:		; Los hombres ven un campo lleno de muertos y desertan: la decima parte de los hombres, por 1, 2 o 3
	ld a,001h		;500f   ; la lamina 1
	ld bc,00001h		;5011   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;5014
	call 0c85ah		;5017   ; pasa el dibujo que hay preparado a la ventana grande
	call pierde_unos_cuantos		;501a   ; los que caen
	ld a,019h		;501d   ; el texto 19
	call dice		;501f   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;5022   ; musica de un golpe malo
	call 0c872h		;5024   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_hombres		;5027   ; los que quedan
	call espera_la_barra		;502a   ; el ordenador solo hace una pausa
	jp mira_si_queda_alguien		;502d
suceso_emboscada:		; La que prepara otro jugador con el libro de Sun Wu
	ld hl,0d0e2h		;5030   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 3,(hl)		;5033   ; ya no hay emboscada
	xor a			;5035   ; la lamina 0
	ld bc,00002h		;5036   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;5039
	call 0c85ah		;503c   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,(0d0e5h)		;503f   ; los hombres que cuesta
	call numero_corto		;5042
	ld a,008h		;5045   ; musica de un golpe malo
	call 0c872h		;5047   ; toca lo que diga A y, si es musica, la apunta
	ld a,01ah		;504a   ; texto 1A: «¡Aaaah!» «¡E-e-es una emboscada! ¡Todos a luchar!» En el ataque por...
	call dice		;504c   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0c2h)		;504f   ; sus hombres
	ld hl,(0d0e5h)		;5052   ; los hombres que le costara la emboscada
	sub l			;5055
	jr nc,L_5059		;5056
	xor a			;5058   ; no baja de cero
L_5059:
	ld (0d0c2h),a		;5059   ; sus hombres
	xor a			;505c
	ld (0d0e5h),a		;505d   ; los hombres que le costara la emboscada
	call pon_los_hombres		;5060
	call espera_la_barra		;5063   ; el ordenador solo hace una pausa
mira_si_queda_alguien:
	ld a,(0d0c2h)		;5066   ; sus hombres
	or a			;5069   ; le quedan hombres
	ret nz			;506a
	xor a			;506b   ; los textos comunes
	call pon_los_textos		;506c
	ld a,008h		;506f   ; musica de un golpe malo
	call 0c872h		;5071   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;5074   ; vuelve a la ultima ciudad
	jp 0c80fh		;5077   ; limpia el cuadro de texto
suceso_voluntarios:		; Se le unen de 11 a 20 hombres, si caben
	call 00f87h		;507a   ; calla la musica
	ld a,001h		;507d   ; la lamina 1
	ld bc,00002h		;507f   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;5082
	call 0c85ah		;5085   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;5088   ; musica de encargo
	call 0c872h		;508a   ; toca lo que diga A y, si es musica, la apunta
	call 0c84eh		;508d   ; al azar
L_5090:
	sub 00ah		;5090   ; de 0 a 9
	jr nc,L_5090		;5092
	add a,00bh		;5094   ; mas once
	ld l,a			;5096
	ld h,000h		;5097
	ex de,hl			;5099
	ld hl,0d0dch		;509a   ; los hombres que puede llevar
	ld a,(0d0c2h)		;509d   ; sus hombres
	add a,e			;50a0   ; los que le caben
	cp (hl)			;50a1
	jr c,L_50A5		;50a2
	ld a,(hl)			;50a4
L_50A5:
	ld (0d0c2h),a		;50a5   ; no pasa de los que puede llevar
	ex de,hl			;50a8
	call numero		;50a9   ; HL en cinco letras, sin ceros delante
	ld a,01bh		;50ac   ; el texto 1B
	call dice		;50ae   ; escribe en el cuadro el texto A de la lista de A800
	call pon_los_hombres		;50b1
	call espera_la_barra		;50b4   ; el ordenador solo hace una pausa
	jp vuelve_la_musica_del_mapa		;50b7
suceso_rio_tan:		; Con el caballo Dilu lo pasa siempre; sin el, tiene que sacar 1, 3, 4 o 6
	ld a,009h		;50ba   ; la escena 9: el rio Tan
	ld bc,00100h		;50bc   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;50bf
	call 0c85ah		;50c2   ; pasa el dibujo que hay preparado a la ventana grande
	xor a			;50c5   ; texto 00: Una fuerte corriente corta el camino. «Con esta corriente podemos...
	call dice		;50c6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0e2h)		;50c9   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 2,a		;50cc   ; bit 2: lleva a Dilu
	jr nz,lo_pasa_con_dilu		;50ce
	ld a,002h		;50d0   ; texto 02: Tira el dado: con 1, 3, 4 o 6 se cruza sin problemas.
	call dice_y_espera		;50d2
	ld a,001h		;50d5   ; un dado
	call echa_los_dados		;50d7
	call espera_los_dados		;50da   ; hasta que se paren todos
	call 0c80fh		;50dd   ; limpia el cuadro de texto
	call suma_los_dados		;50e0
	cp 001h		;50e3   ; 1
	jr z,pasa_el_rio		;50e5
	cp 006h		;50e7   ; 6
	jr z,pasa_el_rio		;50e9
	cp 003h		;50eb   ; 3
	jr z,pasa_el_rio		;50ed
	cp 004h		;50ef   ; 4
	jr z,pasa_el_rio		;50f1
	jr se_lo_lleva_el_rio		;50f3
pasa_el_rio:
	ld a,003h		;50f5   ; texto 03: «Bien, hemos cruzado todos.» El ejército de [héroe] se reagrupa y...
	call dice_y_espera		;50f7
	call borra_los_dados		;50fa   ; las seis fichas de los dados, a cero
acaba_de_pasar:
	pop hl			;50fd   ; se salta la vuelta al paseo
	ld hl,056a5h		;50fe   ; dos casillas a la derecha, el solo
	call anda_solo		;5101
	ld hl,(0452ch)		;5104   ; donde ha llegado
	ld (0d0d9h),hl		;5107   ; en que casilla esta
	xor a			;510a
	ld (04696h),a		;510b   ; lo que ha salido, o los pasos que quedan
	ret			;510e
lo_pasa_con_dilu:
	ld a,001h		;510f   ; texto 01: «¡Dilu, solo cuento contigo! ¡Sálvame!» Agarrado a su querido caballo...
	call dice_y_espera		;5111
	call borra_los_dados		;5114   ; las seis fichas de los dados, a cero
	jr acaba_de_pasar		;5117
se_lo_lleva_el_rio:		; El rio lo deja en otra parte del mapa
	ld a,004h		;5119   ; texto 04: «¡Aaah! ¡Nos arrastra la corriente!» [héroe] y los suyos acaban, sin...
	call dice		;511b   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;511e   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;5121   ; las seis fichas de los dados, a cero
	ld hl,05696h		;5124   ; hay dos vados: cada uno lo deja en un sitio
	ld a,(0d0d9h)		;5127   ; la columna dice cual
	cp 06ah		;512a
	jr z,lo_arrastra		;512c
	ld hl,056a8h		;512e   ; por donde se lo lleva el rio, desde el otro vado
lo_arrastra:
	call anda_solo		;5131
	ld b,011h		;5134   ; hacia donde queda mirando
	ld a,(0d0d9h)		;5136   ; en que casilla esta
	cp 06ah		;5139
	jr z,y_mira_hacia		;513b
	ld b,044h		;513d
y_mira_hacia:
	ld a,b			;513f
	ld (0d0dbh),a		;5140   ; hacia donde va
	ld hl,(0452ch)		;5143   ; la casilla que se mira
	ld (0d0d9h),hl		;5146   ; en que casilla esta
	ret			;5149
anda_solo:		; HL = una lista de direccion y pasos, hasta un 00
	ld (056b9h),hl		;514a   ; por donde va la lista de tramos
	ld hl,(0d0d9h)		;514d   ; desde donde esta
	ld (0452ch),hl		;5150   ; la casilla que se mira
siguiente_tramo:
	ld hl,(056b9h)		;5153   ; por donde va la lista de tramos
	ld e,(hl)			;5156   ; hacia donde y cuantos pasos
	inc hl			;5157
	ld d,(hl)			;5158
	inc hl			;5159
	ld a,e			;515a
	or a			;515b
	ret z			;515c
	ld (056b9h),hl		;515d   ; por donde va la lista de tramos
	ld (056bbh),de		;5160   ; hacia donde y cuantos pasos
un_paso_solo:
	ld a,(056bbh)		;5164   ; los bits, como los de las flechas
	call mueve_la_vista		;5167   ; con acarreo si se ha movido
	ld (0452ch),hl		;516a   ; la casilla que se mira
	call pinta_donde_esta		;516d
	ld a,(0cf55h)		;5170   ; 1: sin animaciones (F2)
	or a			;5173
	jr nz,L_517B		;5174
	ld a,0feh		;5176   ; 2 cuadros
	call 0c839h		;5178   ; espera: A vale 256 menos los cuadros
L_517B:
	ld a,012h		;517b   ; con el ruido de los pasos
	call 0c872h		;517d   ; toca lo que diga A y, si es musica, la apunta
	ld hl,06f9ch		;5180   ; la orden que ensena la ventana
	call 0c806h		;5183   ; da al VDP la orden de 15 bytes de HL
	ld hl,056bch		;5186   ; los pasos que quedan
	dec (hl)			;5189
	jr nz,un_paso_solo		;518a
	jr siguiente_tramo		;518c
pinta_donde_esta:
	call 0c83fh		;518e   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;5191   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;5194   ; la ficha del que juega: su turno, de 1 a 4
	ld (04d31h),a		;5197   ; a quien no hay que pintar
	call pinta_a_los_demas		;519a   ; A cada uno, si cae dentro de la ventana
	ld bc,(0d0c0h)		;519d   ; la ficha del que juega: su turno, de 1 a 4
	jp pinta_su_muneco		;51a1
suceso_piedras:		; Caen rocas: de 1 a 10 hombres, y encima un combate
	ld a,009h		;51a4   ; la lamina 9
	ld bc,00101h		;51a6   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;51a9
	call 0c85ah		;51ac   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c84eh		;51af   ; al azar
L_51B2:
	sub 009h		;51b2   ; de 0 a 8
	jr nc,L_51B2		;51b4
	add a,009h		;51b6   ; mas uno... de 1 a 9
	inc a			;51b8
	ld l,a			;51b9
	ld a,(0d0c2h)		;51ba   ; sus hombres
	sub l			;51bd
	jr nc,L_51C1		;51be
	xor a			;51c0
L_51C1:
	ld (0d0c2h),a		;51c1   ; sus hombres
	ld h,000h		;51c4
	call numero		;51c6   ; HL en cinco letras, sin ceros delante
	ld a,005h		;51c9   ; texto 05: «¡Uah! ¿Un desprendimiento? ¡No! ¡Es una emboscada enemiga!» [héroe]...
	call dice_y_espera		;51cb
	call pon_los_hombres		;51ce
	ld a,(0d0c2h)		;51d1   ; sus hombres
	or a			;51d4   ; si no queda nadie, vuelve a la ciudad
	jr nz,pelea_en_el_barranco		;51d5
	jp mira_si_queda_alguien		;51d7
pelea_en_el_barranco:
	ld a,007h		;51da   ; el enemigo 7
	call combate		;51dc
	ret			;51df
premio_del_jefe:
	call dice		;51e0   ; escribe en el cuadro el texto A de la lista de A800
	ld a,00eh		;51e3   ; el texto 0E: un punto en cada cualidad
	call dice_y_espera		;51e5
	ld hl,0d0c6h		;51e8   ; su virtud
	ld b,004h		;51eb
	call sube_las_cuatro		;51ed   ; hasta 15
	call borra_el_suceso		;51f0   ; cada casilla vale una vez
	ret			;51f3
cabana_de_kongming:		; Hay que ir tres veces
	call 00f87h		;51f4   ; calla
	ld hl,0d0ech		;51f7   ; cuantas veces ha ido; empieza en 1
	inc (hl)			;51fa
	ld a,(hl)			;51fb
	cp 004h		;51fc   ; a la tercera
	jr z,kongming_en_casa		;51fe
	ld a,009h		;5200   ; la lamina 9
	ld bc,00102h		;5202   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;5205
	call 0c85ah		;5208   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;520b   ; musica de los encargos
	call 0c872h		;520d   ; toca lo que diga A y, si es musica, la apunta
	ld a,006h		;5210   ; no esta en casa
	call dice_y_espera		;5212
	jp vuelve_la_musica_del_mapa		;5215
kongming_en_casa:
	ld a,00ah		;5218   ; la lamina 10
	ld bc,00100h		;521a   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;521d
	call 0c85ah		;5220   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;5223   ; musica de los encargos
	call 0c872h		;5225   ; toca lo que diga A y, si es musica, la apunta
	ld a,007h		;5228   ; el texto 7: esta en casa
	call dice_y_espera		;522a
	ld a,001h		;522d   ; desde ahora el cruce de al lado va hacia arriba
	ld (04d39h),a		;522f
	call borra_el_suceso		;5232   ; cada casilla vale una vez
	ld a,008h		;5235   ; texto 08: «Hum... Vuestros ojos rebosan de la luz que de verdad puede llevar a la...
	call dice		;5237   ; escribe en el cuadro el texto A de la lista de A800
	ld a,055h		;523a   ; 55: Zhuge Liang, el 86 de la lista
se_une_un_general:		; A = cual
	ld (067a3h),a		;523c   ; que general es
	call carga_los_generales		;523f
	call lee_al_general		;5242   ; su nombre y lo que suma
	call entra_a_servir		;5245
	jp vuelve_la_musica_del_mapa		;5248
barranco_de_luofeng:		; El primer general de la lista muere en la emboscada
	ld a,(0d0e6h)		;524b   ; cuantos generales tiene
	or a			;524e   ; sin generales no pasa nada
	ret z			;524f
	ld a,001h		;5250   ; los textos de la historia
	call pon_los_textos		;5252
	ld a,009h		;5255   ; texto 09: «Qué sitio más siniestro.» «Mi señor, dicen que se llama la Cuesta de...
	call dice		;5257   ; escribe en el cuadro el texto A de la lista de A800
	ld a,00ah		;525a   ; la lamina 10
	ld bc,00102h		;525c   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;525f
	call 0c85ah		;5262   ; pasa el dibujo que hay preparado a la ventana grande
	call carga_los_generales		;5265
	call 00f87h		;5268   ; calla
	ld a,004h		;526b   ; musica de jefe
	call 0c872h		;526d   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0cch)		;5270   ; el primero de los cinco
	dec a			;5273
	ld (067a3h),a		;5274   ; que general es
	call lee_al_general		;5277   ; su nombre, lo que suma y lo que pide
	ld hl,0d0cch		;527a   ; sus cinco generales
	ld de,0675eh		;527d   ; los generales de la lista
	ld bc,00005h		;5280
	ldir		;5283   ; 5 bytes
	ld hl,0d0c0h		;5285   ; la ficha del que juega: su turno, de 1 a 4
	ld (0679ah),hl		;5288   ; la ficha del otro
	ld hl,0d0cch		;528b   ; sus cinco generales
	ld (0679ch),hl		;528e   ; los generales del otro
	ld hl,0d0cch		;5291   ; sus cinco generales
	xor a			;5294   ; el de arriba de la lista
	ld (067a2h),a		;5295   ; en que sitio de la lista esta
	call resta_al_general		;5298   ; deja de sumar
	call pinta_los_numeros		;529b
	call borra_el_suceso		;529e   ; cada casilla vale una vez
	ld a,00ah		;52a1   ; texto 0A: «¡Aaaah!» «¡[rival]!» [rival] pierde la vida en un ataque por sorpresa...
	call dice_y_espera		;52a3
	ret			;52a6
jefe_yang_huai:		; La entrada de Shu
	ld a,00ah		;52a7   ; la lamina 10
	ld bc,00101h		;52a9   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;52ac
	call 0c85ah		;52af   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00bh		;52b2   ; texto 0B: «Estamos ya a la entrada de Shu. ¡Que nadie se confíe!»
	call dice		;52b4   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;52b7   ; la lamina 8
	ld bc,00110h		;52b9   ; el dibujo 0 de los enemigos, con los textos de la historia
	call pon_la_escena		;52bc
	ld a,004h		;52bf   ; musica de combate
	call 0c872h		;52c1   ; toca lo que diga A y, si es musica, la apunta
	ld a,00ch		;52c4   ; texto 0C: «¡Ya estáis aquí, invasores! ¡Por la puerta de Shu, Yang Huai no dejará...
	call dice		;52c6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;52c9
	ld (0688fh),a		;52cb   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,015h		;52ce   ; contra Yang Huai
	call combate		;52d0
	ld a,(0688fh)		;52d3   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;52d6   ; ha perdido
	ret nz			;52d8
	ld a,001h		;52d9   ; los textos de la historia
	call pon_los_textos		;52db
	call 00f87h		;52de   ; calla
	ld a,003h		;52e1   ; musica del mapa
	call 0c872h		;52e3   ; toca lo que diga A y, si es musica, la apunta
	ld a,00dh		;52e6
	jp premio_del_jefe		;52e8
jefe_yan_yan:		; El castillo de Ba
	ld a,00bh		;52eb   ; la lamina 11
	ld bc,00100h		;52ed   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;52f0
	call 0c85ah		;52f3   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00fh		;52f6   ; texto 0F: «Si pasamos de aquí, de un tirón nos plantamos ante Luocheng.»
	call dice		;52f8   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;52fb   ; la lamina 8
	ld bc,00111h		;52fd   ; el dibujo 1 de los enemigos, con los textos de la historia
	call pon_la_escena		;5300
	ld a,004h		;5303   ; musica de combate
	call 0c872h		;5305   ; toca lo que diga A y, si es musica, la apunta
	ld a,010h		;5308   ; texto 10: «¡Ya habéis venido, mequetrefes! ¡Si queréis pasar por el castillo de...
	call dice		;530a   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;530d
	ld (0688fh),a		;530f   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,016h		;5312   ; contra Yan Yan
	call combate		;5314
	ld a,(0688fh)		;5317   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;531a   ; ha perdido
	ret nz			;531c
	ld a,001h		;531d   ; los textos de la historia
	call pon_los_textos		;531f
	call 00f87h		;5322   ; calla
	ld a,003h		;5325   ; musica del mapa
	call 0c872h		;5327   ; toca lo que diga A y, si es musica, la apunta
	ld a,011h		;532a
	jp premio_del_jefe		;532c
jefe_zhang_ren:		; Luocheng
	call 00f87h		;532f   ; calla
	ld a,00bh		;5332   ; la lamina 11
	ld bc,00101h		;5334   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5337
	call 0c85ah		;533a   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,008h		;533d   ; la lamina 8
	ld bc,00112h		;533f   ; el dibujo 2 de los enemigos, con los textos de la historia
	call pon_la_escena		;5342
	ld a,004h		;5345   ; musica de combate
	call 0c872h		;5347   ; toca lo que diga A y, si es musica, la apunta
	ld a,012h		;534a   ; texto 12: «Je, je, por fin. Zhang Ren no es como los que has vencido hasta ahora...
	call dice		;534c   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;534f
	ld (0688fh),a		;5351   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,017h		;5354   ; contra Zhang Ren
	call combate		;5356
	ld a,(0688fh)		;5359   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;535c   ; ha perdido
	ret nz			;535e
	ld a,00bh		;535f   ; la lamina 11
	ld bc,00102h		;5361   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;5364
	call 0c85ah		;5367   ; pasa el dibujo que hay preparado a la ventana grande
	call 00f87h		;536a   ; calla
	ld a,003h		;536d   ; musica del mapa
	call 0c872h		;536f   ; toca lo que diga A y, si es musica, la apunta
	ld a,013h		;5372
	jp premio_del_jefe		;5374
jefe_li_yan:		; Mianzhu: vencido, entra a servirle
	ld a,00ch		;5377   ; la lamina 12
	ld bc,00100h		;5379   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;537c
	call 0c85ah		;537f   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,014h		;5382   ; texto 14: «¡Mirad! Ese es el paso de Mianzhu, la garganta de Shu. Si cae, Chengdu...
	call dice		;5384   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;5387   ; la lamina 8
	ld bc,00113h		;5389   ; el dibujo 3 de los enemigos, con los textos de la historia
	call pon_la_escena		;538c
	call 00f87h		;538f   ; calla
	ld a,004h		;5392   ; musica de combate
	call 0c872h		;5394   ; toca lo que diga A y, si es musica, la apunta
	ld a,015h		;5397   ; texto 15: «Así que habéis llegado hasta aquí... Vencer a Zhang Ren tiene mérito...
	call dice		;5399   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;539c
	ld (0688fh),a		;539e   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,018h		;53a1   ; contra Li Yan
	call combate		;53a3
	ld a,(0688fh)		;53a6   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;53a9   ; ha perdido
	ret nz			;53ab
	call 00f87h		;53ac   ; calla
	ld a,001h		;53af   ; los textos de la historia
	call pon_los_textos		;53b1
	ld a,003h		;53b4   ; musica del mapa
	call 0c872h		;53b6   ; toca lo que diga A y, si es musica, la apunta
	ld a,016h		;53b9   ; texto 16: «Li Yan, ríndete ya.» «Q-qué vergüenza...» «Me duele perder tu talento...
	call dice		;53bb   ; escribe en el cuadro el texto A de la lista de A800
	call borra_el_suceso		;53be   ; la casilla se borra
	ld a,049h		;53c1   ; 49: Li Yan, el 74 de la lista
	jp se_une_un_general		;53c3
aviso_de_ma_chao:		; De Chengdu lo mandan al paso de Jiameng
	ld a,00ch		;53c6   ; la lamina 12
	ld bc,00101h		;53c8   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;53cb
	call 0c85ah		;53ce   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,017h		;53d1   ; texto 17: Al ejército de [héroe], camino de Chengdu, llega un jinete con noticias...
	call dice		;53d3   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,00168h		;53d6   ; lo deja en la columna 8, fila 11
	ld (0d0d9h),hl		;53d9   ; en que casilla esta
	ld a,011h		;53dc   ; mirando hacia arriba
	ld (0d0dbh),a		;53de   ; hacia donde va
	ret			;53e1
jefe_ma_chao:		; El paso de Jiameng: vencido, entra a servirle
	call 00f87h		;53e2   ; calla
	ld a,00ch		;53e5   ; la lamina 12
	ld bc,00102h		;53e7   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;53ea
	call 0c85ah		;53ed   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;53f0   ; musica de combate
	call 0c872h		;53f2   ; toca lo que diga A y, si es musica, la apunta
	ld a,018h		;53f5   ; texto 18: «¡Ma Chao, da la cara! ¡[héroe] ha venido!»
	call dice		;53f7   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;53fa   ; la lamina 8
	ld bc,00114h		;53fc   ; el dibujo 4 de los enemigos, con los textos de la historia
	call pon_la_escena		;53ff
	ld a,019h		;5402   ; texto 19: «¡Oh! Me he cansado de esperar. ¡Acabaré contigo y me quedaré con Shu!»
	call dice		;5404   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;5407
	ld (0688fh),a		;5409   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,019h		;540c   ; contra Ma Chao
	call combate		;540e
	ld a,(0688fh)		;5411   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5414   ; ha perdido
	ret nz			;5416
	ld hl,00000h		;5417   ; borra la casilla del aviso
	ld (05794h),hl		;541a   ; la casilla del aviso de Ma Chao
	call 00f87h		;541d   ; calla
	ld a,001h		;5420   ; los textos de la historia
	call pon_los_textos		;5422
	ld a,003h		;5425   ; musica del mapa
	call 0c872h		;5427   ; toca lo que diga A y, si es musica, la apunta
	ld a,01ah		;542a   ; texto 1A: «¡Se acabó, Ma Chao!» «¡Aagh! ¡M-mátame!» «¡Insensato! ¡No tires la...
	call dice		;542c   ; escribe en el cuadro el texto A de la lista de A800
	call borra_el_suceso		;542f   ; y la suya
	ld a,059h		;5432   ; 59: Ma Chao, el 90 de la lista
	jp se_une_un_general		;5434
jefe_liu_zhang:		; Chengdu: el ultimo combate
	call 00f87h		;5437   ; calla
	ld a,00dh		;543a   ; la lamina 13
	ld bc,00100h		;543c   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;543f
	call 0c85ah		;5442   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;5445   ; musica de combate
	call 0c872h		;5447   ; toca lo que diga A y, si es musica, la apunta
	ld a,01bh		;544a   ; texto 1B: «¡Liu Zhang! ¿Me oyes? Todos los castillos se han rendido ya a mi...
	call dice		;544c   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;544f   ; la lamina 8
	ld bc,00115h		;5451   ; el dibujo 5 de los enemigos, con los textos de la historia
	call pon_la_escena		;5454
	ld a,01ch		;5457   ; texto 1C: «¡D-déjate de bromas! Soy el rey de un país, al fin y al cabo. ¿Por qué...
	call dice		;5459   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0688fh		;545c   ; bit 6: el ultimo combate; bit 0: no se huye
	ld (hl),041h		;545f
	ld a,01ah		;5461   ; contra Liu Zhang
	call combate		;5463
	ld a,(0688fh)		;5466   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5469   ; ha perdido
	ret nz			;546b
	ld hl,00000h		;546c   ; ya no hay aviso de Ma Chao
	ld (05794h),hl		;546f   ; la casilla del aviso de Ma Chao
	ld a,001h		;5472   ; los textos de la historia
	call pon_los_textos		;5474
	call 00f87h		;5477   ; calla
	ld a,003h		;547a   ; musica del mapa
	call 0c872h		;547c   ; toca lo que diga A y, si es musica, la apunta
	ld a,01dh		;547f   ; texto 1D: «¡Aaah! ¡P-perdonadme la vida!» «Entonces, ¿ahora sí te rindes sin...
	call dice		;5481   ; escribe en el cuadro el texto A de la lista de A800
	call borra_el_suceso		;5484   ; cada casilla vale una vez
	ld a,0ffh		;5487   ; FF: ha ganado la partida
	ld (0688fh),a		;5489   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ret			;548c
suceso_dilu:		; El caballo de la frente blanca
	ld a,00dh		;548d   ; la lamina 13
	ld bc,00101h		;548f   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5492
	call 0c85ah		;5495   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,0d0e2h		;5498   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 2,(hl)		;549b   ; bit 2: ahora lo lleva
	ld a,01eh		;549d   ; texto 1E: Aparece un caballo con la frente blanca. «¡Oh, qué caballo magnífico!»...
	call dice_y_espera		;549f
	call borra_el_suceso		;54a2   ; cada casilla vale una vez
	ret			;54a5
sube_las_cuatro:		; Hasta 15
	ld a,(hl)			;54a6   ; 15 es lo mas que hay
	cp 00fh		;54a7
	jr z,L_54AC		;54a9
	inc (hl)			;54ab
L_54AC:
	inc hl			;54ac
	djnz sube_las_cuatro		;54ad
	ret			;54af
sube_una_cualquiera:		; Virtud, inteligencia o fuerza
	call 0c84eh		;54b0   ; un numero al azar de 0 a 255, en A
L_54B3:
	sub 003h		;54b3   ; al azar, entre tres
	jr nc,L_54B3		;54b5
	add a,009h		;54b7   ; +6, +7 o +8
	ld e,a			;54b9
	ld d,000h		;54ba   ; la ficha
	ld hl,0d0c0h		;54bc   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;54bf   ; el sitio de la cualidad
	ld a,(hl)			;54c0
	cp 00fh		;54c1   ; 15 es lo mas que hay
	ret z			;54c3
	inc (hl)			;54c4
	ret			;54c5
cuantos_se_van:
	ld h,00ah		;54c6   ; entre 10
	call 0c842h		;54c8   ; L entre H: queda el cociente en L y el resto en H
	push hl			;54cb
	call 0c84eh		;54cc   ; un numero al azar de 0 a 255, en A
	pop hl			;54cf   ; al azar: 1, 2 o 3 veces
	and 003h		;54d0   ; al azar, de 0 a 3
	jr z,L_54E7		;54d2
	cp 001h		;54d4
	jr z,L_54DE		;54d6
	cp 002h		;54d8
	jr z,L_54E3		;54da
	jr L_54E7		;54dc
L_54DE:
	ld a,l			;54de
	add a,l			;54df
	ld l,a			;54e0
	jr L_54E7		;54e1
L_54E3:
	ld a,l			;54e3
	add a,l			;54e4
	add a,l			;54e5
	ld l,a			;54e6
L_54E7:
	push hl			;54e7
	ld h,000h		;54e8
	call numero		;54ea   ; HL en cinco letras, sin ceros delante
	pop hl			;54ed
	ret			;54ee
pierde_unos_cuantos:
	ld hl,(0d0c2h)		;54ef   ; sus hombres
	call cuantos_se_van		;54f2
	ld a,(0d0c2h)		;54f5   ; sus hombres
	sub l			;54f8
	jr c,no_queda_nadie		;54f9   ; no baja de cero
	ld (0d0c2h),a		;54fb   ; sus hombres
	ret			;54fe
no_queda_nadie:
	xor a			;54ff
	ld (0d0c2h),a		;5500   ; sus hombres
	ret			;5503
dice_y_espera:
	call dice		;5504   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;5507   ; el ordenador solo hace una pausa
espera_la_barra:		; El ordenador solo hace una pausa
	call 0c86ch		;550a   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr c,L_551C		;550d
	call espera_un_cuadro		;550f
	ld a,(0cf49h)		;5512   ; lo que se acaba de apretar
	bit 4,a		;5515   ; la barra
	jr z,espera_la_barra		;5517
	jp 0c80fh		;5519   ; limpia el cuadro de texto
L_551C:
	call 0c86fh		;551c   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c80fh		;551f   ; limpia el cuadro de texto
suelta_a_los_retenidos:		; A los que esten en esta misma casilla
	ld iy,0d000h		;5522   ; las fichas de los cuatro
	ld b,004h		;5526
L_5528:
	bit 0,(iy+022h)		;5528   ; bit 0: retenido
	jr z,L_5540		;552c
	ld hl,(0d0d9h)		;552e   ; en que casilla esta
	ld e,(iy+019h)		;5531   ; esta en la misma casilla
	ld d,(iy+01ah)		;5534   ; su casilla, el byte alto
	xor a			;5537
	sbc hl,de		;5538
	jr nz,L_5540		;553a
	res 0,(iy+022h)		;553c   ; ya puede seguir
L_5540:
	ld de,00030h		;5540   ; 48 bytes por ficha
	add iy,de		;5543
	djnz L_5528		;5545
	ld hl,0d0e2h		;5547   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 0,(hl)		;554a   ; aviso 0: retenido
	ret			;554c
borra_el_suceso:		; Cada casilla vale una vez
	ld hl,(05664h)		;554d   ; la casilla del suceso en la lista
	ld (hl),000h		;5550
	inc hl			;5552
	ld (hl),000h		;5553
	ret			;5555
borra_de_la_lista:
	ld e,(hl)			;5556   ; la casilla de la lista
	inc hl			;5557
	ld d,(hl)			;5558
	inc hl			;5559
	push hl			;555a
	ld hl,(0d0d9h)		;555b   ; en que casilla esta
	xor a			;555e
	sbc hl,de		;555f   ; es donde esta?
	jr z,borra_esa		;5561
	pop hl			;5563
	djnz borra_de_la_lista		;5564
	ret			;5566
borra_esa:
	pop hl			;5567
	dec hl			;5568
	ld (hl),000h		;5569   ; el byte alto, a cero
	dec hl			;556b
	ld (hl),000h		;556c   ; y el bajo
	ret			;556e
pon_la_escena:		; A = que lamina; B = que textos; C = que dibujo, de 0 a 2
	ld hl,05650h		;556f   ; que lamina hay cargada
	cp (hl)			;5572   ; es la que esta puesta
	jr nz,carga_la_lamina		;5573
	ld a,b			;5575
	inc hl			;5576
	inc hl			;5577
	cp (hl)			;5578
	jr z,coloca_el_dibujo		;5579
	ld (05651h),bc		;557b   ; que dibujo de la lamina
	jr y_sus_textos		;557f
carga_la_lamina:
	ld (05650h),a		;5581   ; que lamina hay cargada
	ld (05651h),bc		;5584   ; que dibujo de la lamina
	ld l,a			;5588
	ld h,000h		;5589   ; tres bytes cada una: sector y cuantos
	ld e,a			;558b
	ld d,000h		;558c
	add hl,hl			;558e
	add hl,de			;558f
	ld de,05666h		;5590   ; los sectores de cada lamina
	add hl,de			;5593
	ld e,(hl)			;5594
	inc hl			;5595
	ld d,(hl)			;5596
	inc hl			;5597
	ld b,(hl)			;5598
	ex de,hl			;5599
	call 0c80ch		;559a   ; B sectores desde el HL, a 8000
	call 0c800h		;559d   ; quita la interrupcion de cuadro en R#1
	ld hl,08000h		;55a0   ; la lista de los nombres de los generales
	ld de,08000h		;55a3
	call 0c821h		;55a6   ; a la VRAM
	call 0c803h		;55a9   ; la vuelve a poner
	call espera_un_cuadro		;55ac
y_sus_textos:
	ld hl,00084h		;55af
	ld a,(05652h)		;55b2   ; que textos hay cargados
	or a			;55b5
	jr z,L_55BB		;55b6
	ld hl,001c0h		;55b8
L_55BB:
	call lee_los_textos		;55bb
	ld bc,(05651h)		;55be   ; que dibujo de la lamina
coloca_el_dibujo:
	ld a,c			;55c2   ; bit 4: es un enemigo
	bit 4,a		;55c3
	jr nz,coloca_al_enemigo		;55c5
	ld l,038h		;55c7   ; 56 lineas cada uno
	call 0c84bh		;55c9   ; A por L, en DE
	ld a,e			;55cc
	ld (05656h),a		;55cd
	xor a			;55d0
	ld (05654h),a		;55d1   ; la orden que coloca un dibujo de 112 por 112
	ld (0565ah),a		;55d4   ; la mitad de arriba o la de abajo
	ld hl,05654h		;55d7   ; la orden que coloca un dibujo de 112 por 112
	call 0c806h		;55da   ; la mitad de arriba
	ld a,070h		;55dd
	ld (05654h),a		;55df   ; la orden que coloca un dibujo de 112 por 112
	ld a,038h		;55e2
	ld (0565ah),a		;55e4   ; la mitad de arriba o la de abajo
	ld hl,05654h		;55e7   ; la orden que coloca un dibujo de 112 por 112
	jp 0c806h		;55ea   ; y la de abajo
coloca_al_enemigo:
	ld b,000h		;55ed
	bit 2,a		;55ef   ; bit 2: la segunda fila
	jr z,L_55F5		;55f1
	ld b,058h		;55f3
L_55F5:
	ld a,b			;55f5
	ld (06f80h),a		;55f6
	ld a,c			;55f9   ; 88 lineas cada fila
	and 003h		;55fa
	ld l,038h		;55fc
	call 0c84bh		;55fe   ; 56 puntos cada uno
	ld a,e			;5601
	ld (06f7eh),a		;5602   ; la columna del enemigo en la lamina
	ld hl,06f7eh		;5605   ; la columna del enemigo en la lamina
	jp 0c806h		;5608   ; da al VDP la orden de 15 bytes de HL
vuelve_la_musica_del_mapa:
	call 00f87h		;560b   ; calla
	ld a,003h		;560e   ; musica del mapa
	jp 00fc3h		;5610   ; toca lo que diga A
pon_los_textos:		; A = 0, los comunes; 1, los de la historia. Si no estan ya
	ld hl,05652h		;5613   ; que textos hay cargados
	cp (hl)			;5616
	ret z			;5617
	ld (hl),a			;5618
	ld hl,00084h		;5619
	or a			;561c
	jr z,lee_los_textos		;561d
	ld hl,001c0h		;561f
lee_los_textos:
	ld (0cfaeh),hl		;5622   ; el sector que se lee
	call 0c860h		;5625   ; vuelve a poner la BIOS
L_5628:
	ld hl,(0cfaeh)		;5628   ; el sector que se lee
	ld de,0a800h		;562b   ; a A800
	ld b,00ah		;562e   ; 10 sectores
	xor a			;5630
	call 0c103h		;5631   ; lee B sectores desde el HL en DE
	jr c,L_5628		;5634
	jp 0c85dh		;5636   ; pone la RAM donde esta la BIOS
suma_una_cualidad:		; E = cual. Hasta 15
	ld d,000h		;5639   ; la ficha
	ld hl,0d0c0h		;563b   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;563e   ; el sitio de la cualidad
	ld a,(hl)			;563f
	cp 00fh		;5640   ; 15 es lo mas que hay
	ret z			;5642
	inc (hl)			;5643
	ret			;5644
resta_una_cualidad:		; No baja de 0
	ld d,000h		;5645
	ld hl,0d0c0h		;5647   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;564a
	ld a,(hl)			;564b
	or a			;564c
	ret z			;564d
	dec (hl)			;564e
	ret			;564f

; ----------------------------------------------------------------------
; DATOS que_lamina_hay_cargada: Que lamina hay cargada
;   0x5650..0x5651  (1 bytes)
DATA_que_lamina_hay_cargada:
	defb 0ffh	; 5650

; ----------------------------------------------------------------------
; DATOS que_dibujo_de_la_lamina: Que dibujo de la lamina
;   0x5651..0x5652  (1 bytes)
DATA_que_dibujo_de_la_lamina:
	defb 000h	; 5651

; ----------------------------------------------------------------------
; DATOS que_textos_hay_cargados: Que textos hay cargados
;   0x5652..0x5653  (1 bytes)
DATA_que_textos_hay_cargados:
	defb 0ffh	; 5652

; ----------------------------------------------------------------------
; DATOS 1_en_8000_estan_los_generales_y: 1: en 8000 estan los generales y no
;   la ciudad
;   0x5653..0x5654  (1 bytes)
DATA_5653:
	defb 001h	; 5653

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_un_dibujo_de: La orden que coloca un dibujo de 112
;   por 112
;   0x5654..0x565a  (6 bytes)
DATA_la_orden_que_coloca_un_dibujo_de:
	defb 000h,000h,000h,001h,090h,000h	; 5654

; ----------------------------------------------------------------------
; DATOS la_mitad_de_arriba_o_la_de: La mitad de arriba o la de abajo
;   0x565a..0x5663  (9 bytes)
DATA_la_mitad_de_arriba_o_la_de:
	defb 000h,002h,070h,000h,038h,000h,000h,000h,0d0h	; 565a  ..p.8....

; ----------------------------------------------------------------------
; DATOS lo_que_contestara_el_ordenador: Lo que contestara el ordenador
;   0x5663..0x5664  (1 bytes)
DATA_lo_que_contestara_el_ordenador:
	defb 000h	; 5663

; ----------------------------------------------------------------------
; DATOS la_casilla_del_suceso_en_la_lista: La casilla del suceso en la lista
;   0x5664..0x5666  (2 bytes)
DATA_la_casilla_del_suceso_en_la_lista:
	defb 000h,000h	; 5664

; ----------------------------------------------------------------------
; DATOS los_sectores_de_cada_lamina: Los sectores de cada lamina
;   0x5666..0x5696  (48 bytes)
DATA_los_sectores_de_cada_lamina:
	defb 098h,000h,01dh,0b5h,000h,01dh,0d2h,000h,020h,0f2h,000h,00ah,011h,002h,01ah,0cch	; 5666  ........ .......
	defb 001h,01fh,0ebh,001h,015h,000h,002h,011h,02bh,002h,017h,042h,002h,01dh,05fh,002h	; 5676  ........+..B.._.
	defb 01dh,07ch,002h,01fh,09bh,002h,01eh,0b9h,002h,016h,042h,003h,013h,055h,003h,011h	; 5686  .|........B..U..

; ----------------------------------------------------------------------
; DATOS por_donde_se_lo_lleva_el_rio: Por donde se lo lleva el rio, desde el
;   vado de la columna 10
;   0x5696..0x56a5  (15 bytes)
DATA_por_donde_se_lo_lleva_el_rio:
	defb 008h,001h,002h,002h,004h,002h,002h,002h,004h,002h,002h,003h,004h,004h,000h	; 5696  ...............

; ----------------------------------------------------------------------
; DATOS dos_casillas_a_la_derecha: Dos casillas a la derecha
;   0x56a5..0x56a8  (3 bytes)
DATA_dos_casillas_a_la_derecha:
	defb 008h,002h,000h	; 56a5

; ----------------------------------------------------------------------
; DATOS por_donde_se_lo_lleva_el_rio_56A8: Por donde se lo lleva el rio, desde
;   el otro vado
;   0x56a8..0x56b9  (17 bytes)
DATA_por_donde_se_lo_lleva_el_rio_56A8:
	defb 008h,001h,002h,003h,004h,004h,002h,001h,004h,001h,002h,003h,004h,004h,002h,002h	; 56a8  ................
	defb 000h	; 56b8

; ----------------------------------------------------------------------
; DATOS por_donde_va_la_lista_de_tramos: Por donde va la lista de tramos
;   0x56b9..0x56bb  (2 bytes)
DATA_por_donde_va_la_lista_de_tramos:
	defb 096h,056h	; 56b9

; ----------------------------------------------------------------------
; DATOS hacia_donde_y_cuantos_pasos: Hacia donde y cuantos pasos
;   0x56bb..0x56bc  (1 bytes)
DATA_hacia_donde_y_cuantos_pasos:
	defb 000h	; 56bb

; ----------------------------------------------------------------------
; DATOS los_pasos_que_quedan: Los pasos que quedan
;   0x56bc..0x56bd  (1 bytes)
DATA_los_pasos_que_quedan:
	defb 000h	; 56bc

; ----------------------------------------------------------------------
; DATOS que_pasa_en_cada_casilla: Que pasa en cada casilla
;   0x56bd..0x56cb  (14 bytes)
DATA_que_pasa_en_cada_casilla:
	defb 004h,0a7h,04dh,0cdh,008h,00bh,003h,0d8h,004h,01ah,003h,006h,0fah,04dh	; 56bd  ..M..........M

; ----------------------------------------------------------------------
; DATOS las_casillas_de_rio: Las casillas de rio
;   0x56cb..0x5742  (119 bytes)
DATA_las_casillas_de_rio:
	defb 063h,009h,010h,008h,024h,006h,036h,002h,0abh,001h,0fbh,000h,003h,056h,04eh,032h	; 56cb  c...$.6......VN2
	defb 006h,072h,004h,023h,002h,005h,06fh,04eh,018h,008h,06fh,008h,083h,007h,0f4h,004h	; 56db  .r.#..oN..o.....
	defb 0fah,003h,008h,095h,04eh,052h,009h,087h,009h,024h,007h,06ch,006h,0d1h,004h,0bch	; 56eb  ....NR...$.l....
	defb 002h,0cfh,000h,079h,001h,008h,0adh,04eh,0c3h,008h,0e7h,007h,0b8h,006h,048h,005h	; 56fb  ...y...N......H.
	defb 0d1h,003h,0a5h,001h,0e3h,000h,0d8h,001h,00bh,00dh,04fh,023h,009h,06ch,008h,0d0h	; 570b  ..........O#.l..
	defb 007h,00dh,006h,0dch,005h,0fch,004h,026h,004h,011h,003h,034h,002h,0adh,001h,0aah	; 571b  .......&...4....
	defb 000h,008h,071h,04fh,079h,008h,065h,008h,033h,007h,0c5h,005h,036h,006h,06dh,005h	; 572b  ..qOy.e.3...6.m.
	defb 057h,003h,023h,001h,002h,0a3h,04fh	; 573b

; ----------------------------------------------------------------------
; DATOS las_casillas_de_nieve: Las casillas de nieve
;   0x5742..0x5771  (47 bytes)
DATA_las_casillas_de_nieve:
	defb 0b4h,006h,014h,004h,001h,0fch,04fh,05ch,005h,001h,00fh,050h,0c4h,004h,004h,07ah	; 5742  ......O\...P...z
	defb 050h,0cbh,007h,01bh,007h,02fh,006h,090h,002h,004h,04bh,052h,0a6h,004h,0a7h,004h	; 5752  P..../....KR....
	defb 0a8h,004h,0a9h,004h,001h,08dh,054h,0cfh,008h,001h,0a4h,051h,084h,008h,000h	; 5762  ......T....Q...

; ----------------------------------------------------------------------
; DATOS las_casillas_de_los_jefes: Las casillas de los jefes
;   0x5771..0x5794  (35 bytes)
DATA_las_casillas_de_los_jefes:
	defb 002h,0bah,050h,06ah,008h,00fh,003h,001h,0f4h,051h,039h,007h,001h,0a7h,052h,0e7h	; 5771  ..Pj.....Q9...R.
	defb 006h,001h,0ebh,052h,059h,006h,001h,02fh,053h,0c4h,003h,001h,077h,053h,0abh,002h	; 5781  ...RY../S...wS..
	defb 001h,0c6h,053h	; 5791

; ----------------------------------------------------------------------
; DATOS la_casilla_del_aviso_de_ma_chao: La casilla del aviso de Ma Chao
;   0x5794..0x57aa  (22 bytes)
DATA_la_casilla_del_aviso_de_ma_chao:
	defb 088h,001h,001h,0e2h,053h,0a6h,000h,001h,037h,054h,09bh,000h,000h,044h,041h,054h	; 5794  ....S...7T...DAT
	defb 041h,020h,045h,04eh,044h,021h	; 57a4

; ======================================================================
; CODIGO 0x57aa..0x5f3b  (1937 bytes)
; ======================================================================


combate:		; A = contra quien
	dec a			;57aa
	ld (068c9h),a		;57ab   ; que enemigo es
	ld e,a			;57ae   ; donde esta su dibujo
	ld hl,06955h		;57af   ; el dibujo de cada enemigo: lamina y sitio
	call byte_de_la_tabla		;57b2
	or a			;57b5
	jr z,L_57CA		;57b6
	ld e,a			;57b8   ; los cuatro bits de abajo: el sitio
	and 00fh		;57b9
	set 4,a		;57bb   ; bit 4: es un enemigo
	ld c,a			;57bd
	ld a,e			;57be   ; los de arriba: la lamina
	and 0f0h		;57bf
	rrca			;57c1
	rrca			;57c2
	rrca			;57c3
	rrca			;57c4
	ld b,000h		;57c5
	call pon_la_escena		;57c7
L_57CA:
	xor a			;57ca   ; los textos comunes
	call pon_los_textos		;57cb
	call trae_al_enemigo		;57ce   ; sus numeros
	ld a,(0d0c5h)		;57d1   ; su DF
	ld (06892h),a		;57d4   ; la DF de ahora: una tactica la sube solo para este combate
	call 00f87h		;57d7   ; calla
	ld a,006h		;57da   ; musica del ultimo combate
	ld hl,0688fh		;57dc   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 6,(hl)		;57df   ; el ultimo combate
	jr nz,L_57EB		;57e1
	ld a,004h		;57e3   ; musica de combate
	bit 0,(hl)		;57e5   ; contra un jefe
	jr z,L_57EB		;57e7
	ld a,005h		;57e9   ; musica de jefe
L_57EB:
	call 0c872h		;57eb   ; toca lo que diga A y, si es musica, la apunta
	ld bc,(0d0c1h)		;57ee   ; que heroe es
	ld a,001h		;57f2   ; cara de combate
	call pinta_la_cara		;57f4
	call 0c80fh		;57f7   ; limpia el cuadro de texto
	ld hl,06949h		;57fa   ; «Aparece n1»
	call 0c851h		;57fd   ; escribe el texto de HL en el cuadro
	call 0c86fh		;5800   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5803   ; limpia el cuadro de texto
	ld a,001h		;5806
	ld (06891h),a		;5808   ; a quien le toca pegar: 0 el jugador
	ld hl,0688fh		;580b   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 7,(hl)		;580e   ; dentro de un combate
siguiente_golpe:
	ld hl,0688fh		;5810   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	res 1,(hl)		;5813   ; vuelve a contar la DF del enemigo
	ld a,(06891h)		;5815   ; a quien le toca pegar: 0 el jugador
	xor 001h		;5818   ; uno cada vez
	ld (06891h),a		;581a   ; a quien le toca pegar: 0 el jugador
	jp nz,golpe_del_enemigo		;581d
tu_golpe:
	ld a,024h		;5820   ; texto 24: Luchar / Táctica / Objeto / Huir
	call dice		;5822   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,06900h		;5825   ; donde va la flecha de cada orden
L_5828:
	ld a,020h		;5828
	call abre_el_menu		;582a
elige_la_orden:
	call 0c86ch		;582d   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_583C		;5830
	call piensa_en_el_combate		;5832   ; que piense el ordenador
	ld a,014h		;5835   ; ruido de aceptar
	call 0c872h		;5837   ; toca lo que diga A y, si es musica, la apunta
	jr ha_elegido		;583a
L_583C:
	call mueve_y_mira		;583c
	ld a,(068fah)		;583f   ; 1: se ha dejado el menu
	or a			;5842
	jr nz,elige_la_orden		;5843
ha_elegido:
	call 0c80fh		;5845   ; limpia el cuadro de texto
	ld a,(068f9h)		;5848   ; la opcion senalada
	ld de,06893h		;584b   ; que hace cada orden del combate
	call 0c866h		;584e   ; HL = la entrada A de la lista de direcciones DE
	jp (hl)			;5851   ; salta ahi
orden_luchar:
	ld a,026h		;5852   ; texto 26: ¡[héroe] ataca!
	call dice		;5854   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5857   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,(0d0deh)		;585a   ; los dados del ataque
	ld de,(0d0dfh)		;585d   ; los puntos fijos de su ataque
	call escribe_los_dados		;5861   ; «nD+n =»
	ld a,(0d0dfh)		;5864   ; los puntos fijos de su ataque
	ld (068dah),a		;5867   ; los puntos fijos
	ld a,(0d0deh)		;586a   ; los dados de su ataque
golpe_al_enemigo:
	call echa_y_suma		;586d   ; los dados, mas los puntos fijos
	ld a,(06945h)		;5870   ; su DF
	ld hl,0688fh		;5873   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 1,(hl)		;5876   ; bit 1: las tacticas no miran la DF
	jr z,L_587B		;5878
	xor a			;587a   ; sin DF
L_587B:
	ld l,a			;587b
	ld (068cah),a		;587c   ; la DF que queda por quitar
	call numero_corto		;587f
	ld a,027h		;5882   ; texto 27: DF de [rival] = [n]
	ld de,09048h		;5884
	call dice_en		;5887
	call 0c86fh		;588a   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;588d   ; las seis fichas de los dados, a cero
	xor a			;5890
	ld (068cbh),a		;5891   ; los hombres que ha quitado
	call quita_de_uno_en_uno		;5894   ; primero la DF y luego los hombres
	call 0c80fh		;5897   ; limpia el cuadro de texto
	ld a,(06942h)		;589a   ; los hombres del enemigo
	or a			;589d   ; le quedan hombres
	jr z,has_ganado		;589e
	jp siguiente_golpe		;58a0
has_ganado:
	ld hl,0688fh		;58a3   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 1,(hl)		;58a6   ; sin contar la DF
	ld hl,(06946h)		;58a8   ; el dinero que da
	call numero		;58ab   ; el dinero, sin ceros delante
	ld hl,0482ah		;58ae   ; las cuatro ultimas cifras
	ld (0cfbfh),hl		;58b1   ; las cifras del numero
	ld a,02ch		;58b4   ; texto 2C: ¡[rival] ha caído! Consigues [n] monedas
	call dice		;58b6   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;58b9   ; calla
	ld a,018h		;58bc   ; musica de victoria
	call 0c872h		;58be   ; toca lo que diga A y, si es musica, la apunta
	ld bc,(0d0c1h)		;58c1   ; que heroe es
	ld a,002h		;58c5   ; cara contenta
	call pinta_la_cara		;58c7   ; cara contenta
	ld hl,0d0ebh		;58ca   ; los combates que lleva ganados
	inc (hl)			;58cd
	ld a,(hl)			;58ce
	cp 003h		;58cf   ; cada tres, un punto mas en una cualidad
	jr nz,L_58D8		;58d1
	ld (hl),000h		;58d3
	call sube_una_cualquiera		;58d5   ; virtud, inteligencia o fuerza
L_58D8:
	ld hl,0482ch		;58d8   ; las dos ultimas cifras
	ld (0cfbfh),hl		;58db   ; las cifras del numero
	ld hl,(06946h)		;58de   ; el dinero que da
	ld de,(0d0cah)		;58e1   ; su dinero
	add hl,de			;58e5
	ex de,hl			;58e6   ; nunca mas de 9999
	ld hl,02706h		;58e7
	xor a			;58ea
	sbc hl,de		;58eb
	jr nc,L_58F2		;58ed
	ld de,02706h		;58ef
L_58F2:
	ld (0d0cah),de		;58f2   ; su dinero
	call pon_el_dinero		;58f6
cierra_el_combate:
	ld hl,068eah		;58f9   ; la orden que borra la ventana de la derecha
	call 0c806h		;58fc   ; da al VDP la orden de 15 bytes de HL
	call espera_un_poco		;58ff
	call 0c86fh		;5902   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06892h)		;5905   ; la DF, como estaba
	ld (0d0c5h),a		;5908   ; su DF
	call pon_la_df		;590b
	xor a			;590e
	ld (04696h),a		;590f   ; lo que ha salido, o los pasos que quedan
	jp 0c80fh		;5912   ; limpia el cuadro de texto
echa_y_suma:		; Los dados, mas los puntos fijos
	call echa_los_dados		;5915
	call espera_los_dados		;5918   ; hasta que se paren todos
	call suma_los_dados		;591b
	ld hl,068dah		;591e   ; lo que se suma aparte
	add a,(hl)			;5921
	ld (04696h),a		;5922   ; lo que ha salido, o los pasos que quedan
	ld l,a			;5925
	call numero_corto		;5926
	ld hl,0482ch		;5929   ; las dos ultimas cifras
	ld de,08870h		;592c
	jp 0c854h		;592f   ; escribe el texto de HL en la columna E y la linea D
quita_de_uno_en_uno:		; Primero la DF y luego los hombres
	call 0c86ch		;5932   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_593D		;5935
	ld a,(0cf55h)		;5937   ; 1: sin animaciones (F2)
	or a			;593a
	jr nz,L_5947		;593b
L_593D:
	ld a,0fdh		;593d   ; tres cuadros por punto
	call 0c839h		;593f   ; espera: A vale 256 menos los cuadros
	ld a,011h		;5942   ; un ruido por punto
	call 0c872h		;5944   ; toca lo que diga A y, si es musica, la apunta
L_5947:
	ld hl,04696h		;5947   ; lo que ha salido, o los pasos que quedan
	ld a,(hl)			;594a
	or a			;594b
	jr z,dice_lo_que_quito		;594c
	dec (hl)			;594e   ; un punto menos de golpe
	ld l,(hl)			;594f
	ld de,08870h		;5950
	call pon_dos_cifras		;5953
	ld hl,068cah		;5956   ; la DF que queda por quitar
	ld a,(hl)			;5959
	or a			;595a
	jr z,quita_un_hombre		;595b
	dec (hl)			;595d   ; un punto menos de golpe
	ld l,(hl)			;595e
	ld de,(0cfabh)		;595f   ; la columna donde se ha escrito el numero
	ld d,090h		;5963
	call pon_dos_cifras		;5965
	jr quita_de_uno_en_uno		;5968
quita_un_hombre:
	ld hl,06942h		;596a   ; los hombres del enemigo
	ld de,070e0h		;596d
	ld a,(06891h)		;5970   ; a quien le toca
	or a			;5973
	jr z,L_597C		;5974
	ld hl,0d0c2h		;5976   ; sus hombres
	ld de,l5828h		;5979
L_597C:
	ld a,(hl)			;597c
	or a			;597d
	jr z,dice_lo_que_quito		;597e
	dec (hl)			;5980
	ld l,(hl)			;5981
	call pon_tres_cifras		;5982
	ld hl,068cbh		;5985   ; los hombres que ha quitado
	inc (hl)			;5988
	jr quita_de_uno_en_uno		;5989
dice_lo_que_quito:
	ld hl,(068cbh)		;598b   ; los hombres que ha quitado
	ld a,l			;598e
	or a			;598f
	jr z,no_le_dio		;5990
	call numero_corto		;5992
	ld b,029h		;5995
	ld a,(06891h)		;5997   ; a quien le toca pegar: 0 el jugador
	or a			;599a
	jr z,L_599F		;599b
	ld b,02ah		;599d
L_599F:
	ld a,b			;599f
	ld de,09848h		;59a0
	call dice_en		;59a3
	jp 0c86fh		;59a6   ; los 30 cuadros que el ordenador espera antes de contestar
no_le_dio:
	ld b,02bh		;59a9
	jr L_599F		;59ab
orden_tacticas:
	call 0c80fh		;59ad   ; limpia el cuadro de texto
	ld a,(0688fh)		;59b0   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;59b3
	jp z,tacticas_del_mapa		;59b4   ; dentro del combate hay siete
	ld a,025h		;59b7   ; texto 25: Viento Divino / Fuego / Dragón de Agua / Minas / Rito de las Siete...
	call dice		;59b9   ; escribe en el cuadro el texto A de la lista de A800
	ld a,0ffh		;59bc   ; ninguna elegida todavia
	ld (0689bh),a		;59be   ; la tactica elegida
	ld de,098d0h		;59c1
	ld hl,068d0h		;59c4   ; «MP:»
	call 0c854h		;59c7   ; escribe el texto de HL en la columna E y la linea D
	ld a,006h		;59ca   ; con seis filas
	ld (0690bh),a		;59cc   ; cuantas tacticas
	ld hl,0690ah		;59cf   ; menu de las tacticas
	ld a,020h		;59d2
	call abre_el_menu		;59d4
	call 0c86ch		;59d7   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp nc,elige_tactica		;59da   ; el ordenador elige la suya
	jp elige_su_tactica		;59dd
tacticas_del_mapa:		; Fuera del combate solo hay dos
	ld hl,068adh		;59e0   ; las dos tacticas del mapa
	call 0c851h		;59e3   ; escribe el texto de HL en el cuadro
	ld de,098d0h		;59e6
	ld hl,068d0h		;59e9   ; «MP:»
	call 0c854h		;59ec   ; escribe el texto de HL en la columna E y la linea D
	ld l,00fh		;59ef   ; la primera cuesta 15
	ld de,098e8h		;59f1
	call pon_dos_cifras		;59f4
	ld a,001h		;59f7
	ld (0690bh),a		;59f9   ; cuantas tacticas
	ld hl,0690ah		;59fc   ; donde va la flecha de cada orden
	ld a,020h		;59ff
	call abre_el_menu		;5a01
	call 0c86ch		;5a04   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_tactica_del_mapa		;5a07
	call 0c86fh		;5a09   ; que piense el ordenador
	ld a,(06890h)		;5a0c   ; lo que quiere hacer el ordenador
	bit 0,a		;5a0f   ; con pocos hombres, la que cura
	jr z,la_da_por_buena		;5a11
	ld a,001h		;5a13
	call pon_la_flecha_en		;5a15
	call 0c86fh		;5a18   ; los 30 cuadros que el ordenador espera antes de contestar
la_da_por_buena:
	ld a,014h		;5a1b   ; ruido de aceptar
	call 0c872h		;5a1d   ; toca lo que diga A y, si es musica, la apunta
	jr gasta_los_mp		;5a20
elige_tactica_del_mapa:
	call espera_un_cuadro		;5a22
	call mueve_la_flecha		;5a25
	call pon_el_precio		;5a28
	ld a,(0cf49h)		;5a2b   ; lo que se acaba de apretar
	bit 5,a		;5a2e   ; SHIFT: fuera
	jp nz,deja_el_menu_de_ordenes		;5a30
	bit 4,a		;5a33   ; la barra: tira
	jr nz,gasta_los_mp		;5a35
	jr elige_tactica_del_mapa		;5a37
gasta_los_mp:
	ld de,(068f9h)		;5a39   ; la opcion senalada
	ld hl,068abh		;5a3d   ; los MP de las dos tacticas del mapa
	call byte_de_la_tabla		;5a40   ; lo que cuesta
	ld c,a			;5a43
	ld a,(0d0c3h)		;5a44   ; sus MP
	sub c			;5a47
	jr nc,L_5A51		;5a48
	ld a,015h		;5a4a   ; no llega
	call 0c872h		;5a4c   ; toca lo que diga A y, si es musica, la apunta
	jr elige_tactica_del_mapa		;5a4f
L_5A51:
	ld (0d0c3h),a		;5a51   ; sus MP
	ld a,014h		;5a54   ; ruido de aceptar
	call 0c872h		;5a56   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_mp		;5a59
	ld hl,068c2h		;5a5c   ; «Tactica del Atajo»
	ld a,(068f9h)		;5a5f   ; la opcion senalada
	or a			;5a62
	jr z,L_5A68		;5a63
	ld hl,068b9h		;5a65   ; «Tactica de los Siete Astros»
L_5A68:
	ld (0cfa7h),hl		;5a68   ; el nombre de la tactica
	call 0c80fh		;5a6b   ; limpia el cuadro de texto
	ld a,02dh		;5a6e   ; texto 2D: ¡¡[táctica]!!
	call dice		;5a70   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5a73   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(068f9h)		;5a76   ; la opcion senalada
	or a			;5a79
	jp nz,cura_50		;5a7a
	call 0c80fh		;5a7d   ; limpia el cuadro de texto
	ld a,001h		;5a80   ; 1 dado
	call echa_los_dados		;5a82
	call espera_los_dados		;5a85   ; hasta que se paren todos
	call suma_los_dados		;5a88
	ld a,(04696h)		;5a8b   ; lo que salga, por dos
	add a,a			;5a8e
	ld (04696h),a		;5a8f   ; lo que ha salido, o los pasos que quedan
	jp anda_lo_que_salga		;5a92
elige_tactica:
	call espera_un_cuadro		;5a95
	call mueve_la_flecha		;5a98
	call pon_el_precio		;5a9b
	ld a,(0cf49h)		;5a9e   ; la barra
	bit 4,a		;5aa1   ; la barra
	jr nz,lanza_la_tactica		;5aa3
	bit 5,a		;5aa5   ; SHIFT
	jr nz,deja_las_tacticas		;5aa7
	jr elige_tactica		;5aa9
deja_las_tacticas:
	ld a,015h		;5aab   ; ruido de no
	call 0c872h		;5aad   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;5ab0   ; limpia el cuadro de texto
	jp tu_golpe		;5ab3
lanza_la_tactica:
	ld de,(0689bh)		;5ab6   ; la tactica elegida
	ld hl,0689ch		;5aba   ; los MP que cuesta cada tactica
	call byte_de_la_tabla		;5abd   ; lo que cuesta cada una
	ld e,a			;5ac0
	ld a,(0d0c3h)		;5ac1   ; sus MP
	sub e			;5ac4
	jr nc,L_5ACE		;5ac5
	ld a,015h		;5ac7   ; no le llega
	call 0c872h		;5ac9   ; toca lo que diga A y, si es musica, la apunta
	jr elige_tactica		;5acc
L_5ACE:
	ld (0d0c3h),a		;5ace   ; sus MP
	ld a,014h		;5ad1   ; ruido de aceptar
	call 0c872h		;5ad3   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_mp		;5ad6
	call 0c80fh		;5ad9   ; limpia el cuadro de texto
	ld de,(0a802h)		;5adc   ; la lista de las tacticas
	ld a,(0689bh)		;5ae0   ; la tactica elegida
	call 0c866h		;5ae3   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfa7h),hl		;5ae6   ; el nombre de la tactica
	ld a,02dh		;5ae9   ; texto 2D: ¡¡[táctica]!!
	call dice		;5aeb   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0689bh)		;5aee   ; la tactica elegida
	cp 004h		;5af1   ; la quinta cura
	jp z,cura_50		;5af3
	cp 006h		;5af6   ; la septima sube la DF
	jp z,sube_la_df		;5af8   ; solo hasta que acabe el combate
	ld de,(0689bh)		;5afb   ; la tactica elegida
	ld hl,068a3h		;5aff   ; cuantos dados tira cada una
	call byte_de_la_tabla		;5b02
	push af			;5b05
	ld l,a			;5b06
	ld e,000h		;5b07
	call escribe_los_dados		;5b09   ; «nD+n =»
	xor a			;5b0c
	ld (068dah),a		;5b0d   ; los puntos fijos
	ld hl,0688fh		;5b10   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 1,(hl)		;5b13   ; sin contar la DF
	pop af			;5b15
	jp golpe_al_enemigo		;5b16
cura_50:
	ld b,032h		;5b19   ; cincuenta hombres
	call suma_hombres		;5b1b
	jr c,no_hace_falta		;5b1e
	ld (0d0c2h),a		;5b20   ; sus hombres
	ld l,b			;5b23
	call numero_corto		;5b24
	ld a,02eh		;5b27   ; texto 2E: ¡Se recuperan [n] soldados!
	ld de,08848h		;5b29
	call dice_en		;5b2c
	call pon_los_hombres		;5b2f
L_5B32:
	call 0c86fh		;5b32   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5b35   ; limpia el cuadro de texto
	call borra_los_dados		;5b38   ; las seis fichas de los dados, a cero
	call espera_un_cuadro		;5b3b
	ld a,(0688fh)		;5b3e   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5b41   ; bit 7: dentro de un combate
	jp nz,siguiente_golpe		;5b43
	ld hl,068eah		;5b46   ; la orden que borra la ventana de la derecha
	call 0c806h		;5b49   ; da al VDP la orden de 15 bytes de HL
	jp acaba_el_turno		;5b4c
no_hace_falta:
	ld a,033h		;5b4f   ; texto 33: Pero no pasa nada.
	ld de,08848h		;5b51
	call dice_en		;5b54
	ld a,(0688fh)		;5b57   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5b5a   ; dentro de un combate
	jr nz,L_5B32		;5b5c
	call 0c86fh		;5b5e   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5b61   ; limpia el cuadro de texto
	jp pide_el_dado		;5b64
suma_hombres:		; B = cuantos. Con acarreo si ya estaban todos
	ld a,(0d0c2h)		;5b67   ; sus hombres
	ld hl,0d0dch		;5b6a   ; los que caben
	cp (hl)			;5b6d
	jr z,L_5B7F		;5b6e
	add a,b			;5b70
	jr c,L_5B76		;5b71
	cp (hl)			;5b73
	jr c,L_5B7C		;5b74
L_5B76:
	sub b			;5b76   ; no mas de los que caben
	ld b,a			;5b77
	ld a,(hl)			;5b78
	sub b			;5b79   ; los que faltaban
	ld b,a			;5b7a
	ld a,(hl)			;5b7b
L_5B7C:
	scf			;5b7c
	ccf			;5b7d
	ret			;5b7e
L_5B7F:
	scf			;5b7f
	ret			;5b80
sube_la_df:		; Solo hasta que acabe el combate
	ld hl,0d0c5h		;5b81   ; su DF
	ld a,(hl)			;5b84
	cp 0ffh		;5b85
	jr z,L_5B32		;5b87
	inc (hl)			;5b89
	call pon_la_df		;5b8a
	jr L_5B32		;5b8d
pon_el_precio:
	ld hl,0689bh		;5b8f   ; la tactica elegida
	ld a,(0688fh)		;5b92   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;5b95
	jr nz,L_5B9B		;5b96
	ld hl,068aah		;5b98   ; las dos del mapa
L_5B9B:
	ld a,(068f9h)		;5b9b   ; la opcion senalada
	cp (hl)			;5b9e
	ret z			;5b9f
	ld (hl),a			;5ba0
	ld e,a			;5ba1
	inc hl			;5ba2
	call byte_de_la_tabla		;5ba3
	ld l,a			;5ba6
	ld de,098e8h		;5ba7
	jp pon_dos_cifras		;5baa
orden_huir:
	ld a,030h		;5bad   ; texto 30: ¡[héroe] huye!
	call dice		;5baf   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5bb2   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(0688fh)		;5bb5   ; contra un jefe no se puede
	bit 0,a		;5bb8   ; contra un jefe
	jr nz,no_se_puede_huir		;5bba
	call 0c84eh		;5bbc   ; una de las siete, al azar, menos la que cura
	and 0ffh		;5bbf
	srl a		;5bc1   ; al azar, de 0 a 127
	ld hl,(06943h)		;5bc3   ; su ataque: dados y puntos
	cp l			;5bc6   ; tiene que ser mas que el ataque del enemigo
	jp nc,pierde_una_cualidad		;5bc7   ; al huir y al caer
no_se_puede_huir:
	ld a,031h		;5bca   ; texto 31: ¡Pero [rival] le corta el paso!
	ld de,08848h		;5bcc
	call dice_en		;5bcf
	jp L_5B32		;5bd2
pierde_una_cualidad:		; Al huir y al caer: una de las tres, un punto menos
	ld hl,0688fh		;5bd5   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 2,(hl)		;5bd8   ; ha perdido
	call 0c84eh		;5bda   ; un numero al azar de 0 a 255, en A
L_5BDD:
	sub 003h		;5bdd   ; virtud, inteligencia o fuerza
	jr nc,L_5BDD		;5bdf
	add a,009h		;5be1   ; +6, +7 o +8
	ld e,a			;5be3
	ld d,000h		;5be4
	ld hl,0d0c0h		;5be6   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;5be9
	ld a,(hl)			;5bea
	or a			;5beb
	jr z,L_5BEF		;5bec
	dec (hl)			;5bee
L_5BEF:
	jp cierra_el_combate		;5bef
mueve_y_mira:
	call espera_un_cuadro		;5bf2
	call mueve_la_flecha		;5bf5
	ld a,(0cf49h)		;5bf8   ; la barra
	bit 4,a		;5bfb   ; la barra
	jr nz,elige_esta		;5bfd
	bit 5,a		;5bff   ; SHIFT
	jr nz,deja_el_menu		;5c01
	jr mueve_y_mira		;5c03
deja_el_menu:
	ld a,001h		;5c05
	ld (068fah),a		;5c07   ; 1: se ha dejado el menu
	ld a,015h		;5c0a   ; ruido de no
	jp 0c872h		;5c0c   ; toca lo que diga A y, si es musica, la apunta
elige_esta:
	xor a			;5c0f
	ld (068fah),a		;5c10   ; 1: se ha dejado el menu
	ld a,014h		;5c13   ; ruido de aceptar
	jp 0c872h		;5c15   ; toca lo que diga A y, si es musica, la apunta
mueve_la_flecha:
	ld a,(0cf49h)		;5c18   ; lo que se acaba de apretar
	bit 0,a		;5c1b   ; arriba
	jr nz,L_5C2C		;5c1d
	bit 1,a		;5c1f   ; abajo
	jr nz,L_5C36		;5c21
	bit 2,a		;5c23   ; izquierda: la opcion de antes
	jr nz,L_5C44		;5c25
	bit 3,a		;5c27   ; derecha
	jr nz,L_5C4C		;5c29
	ret			;5c2b
L_5C2C:
	ld a,(068f9h)		;5c2c   ; la fila de arriba
	ld hl,(068fch)		;5c2f   ; las opciones del menu
	sub (hl)			;5c32
	jr nc,pon_la_flecha_en		;5c33
	ret			;5c35
L_5C36:
	ld a,(068f9h)		;5c36   ; la fila de abajo
	ld hl,(068fch)		;5c39   ; las opciones del menu
	add a,(hl)			;5c3c
	inc hl			;5c3d
	cp (hl)			;5c3e
	jr c,pon_la_flecha_en		;5c3f
	ld a,(hl)			;5c41   ; no pasa de la ultima
	jr pon_la_flecha_en		;5c42
L_5C44:
	ld a,(068f9h)		;5c44   ; la opcion senalada
	sub 001h		;5c47
	jr nc,pon_la_flecha_en		;5c49
	ret			;5c4b
L_5C4C:
	ld a,(068f9h)		;5c4c   ; la opcion senalada
	add a,001h		;5c4f
	ld hl,(068fch)		;5c51   ; las opciones del menu
	inc hl			;5c54
	cp (hl)			;5c55
	jr c,pon_la_flecha_en		;5c56
	ld a,(hl)			;5c58
pon_la_flecha_en:		; A = la opcion
	ld hl,068f9h		;5c59   ; la opcion senalada
	cp (hl)			;5c5c
	jr z,L_5C65		;5c5d
	ld (hl),a			;5c5f
	ld a,013h		;5c60   ; ruido de mover la flecha
	call 0c872h		;5c62   ; toca lo que diga A y, si es musica, la apunta
L_5C65:
	call borra_la_flecha		;5c65
	ld a,(068f9h)		;5c68   ; la opcion senalada
	ld de,(068feh)		;5c6b   ; donde va la flecha en cada opcion
	call 0c866h		;5c6f   ; HL = la entrada A de la lista de direcciones DE
	ld a,l			;5c72
	ld (068dfh),a		;5c73   ; la columna de la flecha
	ld a,h			;5c76
	ld (068e1h),a		;5c77   ; la linea de la flecha
	ld a,0d0h		;5c7a
	jr pinta_la_flecha		;5c7c
borra_la_flecha:
	ld a,0c0h		;5c7e
pinta_la_flecha:
	ld (068e9h),a		;5c80   ; si se pinta o se borra
	ld hl,068dbh		;5c83   ; la orden que pinta la flecha
	jp 0c806h		;5c86   ; da al VDP la orden de 15 bytes de HL
abre_el_menu:		; HL = de cuanto en cuanto salta, cuantas opciones y donde va la flecha en cada una
	ld (068dbh),a		;5c89   ; la orden que pinta la flecha
	ld (068fch),hl		;5c8c   ; las opciones del menu
	inc hl			;5c8f
	inc hl			;5c90
	ld (068feh),hl		;5c91   ; donde va la flecha en cada opcion
	ld a,(hl)			;5c94
	ld (068dfh),a		;5c95   ; la columna de la flecha
	inc hl			;5c98
	ld a,(hl)			;5c99
	ld (068e1h),a		;5c9a   ; la linea de la flecha
	ld hl,00000h		;5c9d
	ld (068f9h),hl		;5ca0   ; la opcion senalada
	ret			;5ca3
trae_al_enemigo:
	ld a,(068c9h)		;5ca4   ; que enemigo es
	ld de,(0a806h)		;5ca7   ; su nombre
	call 0c866h		;5cab   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;5cae   ; el nombre del otro
	ld a,(068c9h)		;5cb1   ; que enemigo es
	ld l,007h		;5cb4   ; siete bytes cada uno
	call 0c84bh		;5cb6   ; A por L, en DE
	ld hl,(0a808h)		;5cb9   ; los numeros de los enemigos
	add hl,de			;5cbc
	ld de,06942h		;5cbd   ; los hombres del enemigo
	ld bc,00007h		;5cc0
	ldir		;5cc3   ; 7 bytes
	ld de,068c0h		;5cc5
	ld hl,(0cfbbh)		;5cc8   ; el nombre del otro
	call 0c854h		;5ccb   ; escribe el texto de HL en la columna E y la linea D
	ld de,070c0h		;5cce
	ld hl,068cch		;5cd1   ; su nombre, a la derecha
	call 0c854h		;5cd4   ; escribe el texto de HL en la columna E y la linea D
	ld de,070e0h		;5cd7
	ld hl,(06942h)		;5cda   ; los hombres del enemigo
	jp pon_tres_cifras		;5cdd
escribe_los_dados:		; «nD+n =»
	push de			;5ce0
	call numero_corto		;5ce1
	ld a,(0482dh)		;5ce4   ; la ultima cifra
	ld (068d4h),a		;5ce7   ; «nD+n =»
	pop hl			;5cea
	call numero_corto		;5ceb
	ld a,(0482dh)		;5cee   ; la ultima cifra
	ld (068d7h),a		;5cf1   ; los puntos fijos, en letras
	ld hl,068d4h		;5cf4   ; «nD+n =»
	ld de,08848h		;5cf7
	jp 0c854h		;5cfa   ; escribe el texto de HL en la columna E y la linea D
piensa_en_el_combate:
	call 0c86fh		;5cfd   ; los 30 cuadros que el ordenador espera antes de contestar
	xor a			;5d00
	ld (06890h),a		;5d01   ; lo que quiere hacer el ordenador
	ld a,(0d0deh)		;5d04   ; los dados de su ataque
	ld l,003h		;5d07   ; el minimo que quita: un dado por tres
	call 0c84bh		;5d09   ; A por L, en DE
	ld a,(0d0dfh)		;5d0c   ; los puntos fijos de su ataque
	add a,e			;5d0f
	ld e,a			;5d10
	ld a,(06942h)		;5d11   ; si con eso cae, que pegue
	cp e			;5d14
	ret z			;5d15
	ret c			;5d16
	ld hl,(0d0dch)		;5d17   ; los hombres que puede llevar
	srl l		;5d1a
	srl l		;5d1c   ; la cuarta parte de sus hombres
	ld a,(0d0c2h)		;5d1e   ; sus hombres
	cp l			;5d21
	jr c,se_cura_en_el_combate		;5d22
	jr z,se_cura_en_el_combate		;5d24
	srl e		;5d26
	ld a,(06945h)		;5d28   ; su DF
	cp e			;5d2b
	jr c,L_5D38		;5d2c
	call 0c84eh		;5d2e   ; un numero al azar de 0 a 255, en A
	and 07fh		;5d31   ; a veces, una tactica
	cp 03fh		;5d33
	ret nc			;5d35
	jr L_5D42		;5d36
L_5D38:
	call 0c84eh		;5d38   ; un numero al azar de 0 a 255, en A
	and 07fh		;5d3b
	cp 018h		;5d3d
	ret nc			;5d3f
	jr L_5D42		;5d40
L_5D42:
	ld a,(0d0c3h)		;5d42   ; sus MP
	cp 008h		;5d45
	ret c			;5d47
	ld a,001h		;5d48
	jp elige_por_el		;5d4a
se_cura_en_el_combate:
	ld hl,06890h		;5d4d   ; lo que quiere hacer el ordenador
	set 0,(hl)		;5d50   ; que se cure con un objeto
	ld hl,0d0d2h		;5d52   ; sus siete objetos
	ld b,007h		;5d55
	ld c,001h		;5d57
busca_una_pildora:
	ld a,(hl)			;5d59   ; un hechizo o una pildora
	or a			;5d5a
	jr z,L_5D61		;5d5b
	cp 004h		;5d5d
	jr c,abre_los_objetos		;5d5f
L_5D61:
	inc hl			;5d61   ; el hueco siguiente
	inc c			;5d62
	djnz busca_una_pildora		;5d63
	ld a,(0d0c3h)		;5d65   ; sus MP
	cp 028h		;5d68   ; 40 MP para la que cura; pero solo la usa si tiene 40 justos
	jr z,abre_las_tacticas		;5d6a
	ld a,(0688fh)		;5d6c   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 0,a		;5d6f   ; contra un jefe
	jr z,huye		;5d71
	ld a,(0d0c3h)		;5d73   ; sus MP
	cp 008h		;5d76
	ret c			;5d78
	call 0c84eh		;5d79   ; un numero al azar de 0 a 255, en A
	and 07fh		;5d7c
	cp 018h		;5d7e
	ret nc			;5d80
	xor a			;5d81
	ld (06890h),a		;5d82   ; lo que quiere hacer el ordenador
	ld a,001h		;5d85
	jr elige_por_el		;5d87
abre_los_objetos:
	ld a,002h		;5d89
	jr elige_por_el		;5d8b
abre_las_tacticas:
	ld a,001h		;5d8d
	jr elige_por_el		;5d8f
huye:
	call 0c84eh		;5d91   ; un numero al azar de 0 a 255, en A
	and 07fh		;5d94   ; la mitad de las veces, se queda
	cp 03fh		;5d96
	ret c			;5d98
	ld a,003h		;5d99
	jr elige_por_el		;5d9b
elige_por_el:
	call pon_la_flecha_en		;5d9d
	jp 0c86fh		;5da0   ; los 30 cuadros que el ordenador espera antes de contestar
elige_su_tactica:
	call pon_el_precio		;5da3
	call 0c86fh		;5da6   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06890h)		;5da9   ; contra un jefe no se puede
	bit 0,a		;5dac   ; que se cure con un objeto
	jr nz,la_que_cura		;5dae
L_5DB0:
	call 0c84eh		;5db0   ; una de las siete, al azar, menos la que cura
	and 007h		;5db3
	cp 004h		;5db5
	jr z,L_5DB0		;5db7
	cp 007h		;5db9
	jr nz,L_5DBE		;5dbb
	xor a			;5dbd
L_5DBE:
	ld e,a			;5dbe
	ld c,a			;5dbf
	ld hl,0689ch		;5dc0   ; los MP que cuesta cada tactica
	call byte_de_la_tabla		;5dc3
	ld e,a			;5dc6   ; lo que cuesta
	ld a,(0d0c3h)		;5dc7   ; sus MP
	sub e			;5dca   ; si no le llega, otra
	jr c,L_5DB0		;5dcb
	ld a,c			;5dcd
L_5DCE:
	call pon_la_flecha_en		;5dce
	call pon_el_precio		;5dd1
	call 0c86fh		;5dd4   ; los 30 cuadros que el ordenador espera antes de contestar
	jp lanza_la_tactica		;5dd7
la_que_cura:
	ld a,004h		;5dda
	jr L_5DCE		;5ddc
encuentro:		; Al acabar el turno: una de cada ocho veces, un enemigo
	call 0c84eh		;5dde   ; un numero al azar de 0 a 255, en A
	cp 020h		;5de1   ; 32 de 256
	jp nc,quizas_un_general		;5de3
L_5DE6:
	call 0c84eh		;5de6   ; cual de los cinco de la zona
	and 03fh		;5de9
L_5DEB:
	sub 005h		;5deb
	jr nc,L_5DEB		;5ded
	add a,005h		;5def
	inc a			;5df1
	cp 006h		;5df2
	jr nc,L_5DE6		;5df4
	ld c,a			;5df6
	ld b,003h		;5df7
	ld de,00600h		;5df9   ; cuatro zonas, segun la fila
L_5DFC:
	ld hl,(0d0d9h)		;5dfc   ; en que casilla esta
	xor a			;5dff
	sbc hl,de		;5e00
	jr nc,sale_un_enemigo		;5e02
	ex de,hl			;5e04
	ld de,0fd80h		;5e05
	add hl,de			;5e08
	ex de,hl			;5e09
	ld a,c			;5e0a   ; 16 filas mas arriba
	add a,005h		;5e0b
	ld c,a			;5e0d   ; los cinco de la siguiente
	djnz L_5DFC		;5e0e
sale_un_enemigo:
	ld a,c			;5e10
	call combate		;5e11
	ret			;5e14
quizas_un_general:
	call 0c84eh		;5e15   ; un numero al azar de 0 a 255, en A
	cp 024h		;5e18   ; 36 de 256
	ret nc			;5e1a
	ld bc,00300h		;5e1b
	ld de,00600h		;5e1e   ; empieza por la zona de abajo
L_5E21:
	ld hl,(0d0d9h)		;5e21   ; en que casilla esta
	xor a			;5e24
	sbc hl,de		;5e25
	jr nc,sale_un_general		;5e27
	ex de,hl			;5e29
	ld de,0fe00h		;5e2a
	add hl,de			;5e2d
	ex de,hl			;5e2e
	inc c			;5e2f   ; en la zona del norte llega a 3, y la lista solo tiene tres entradas, de la 0 a la 2
	djnz L_5E21		;5e30
sale_un_general:
	ld a,c			;5e32
	ld de,05f3bh		;5e33   ; los generales de cada zona
	call 0c866h		;5e36   ; HL = la entrada A de la lista de direcciones DE
	push hl			;5e39
	call 0c84eh		;5e3a   ; un numero al azar de 0 a 255, en A
	pop hl			;5e3d
	ld c,(hl)			;5e3e
	inc hl			;5e3f
L_5E40:
	sub c			;5e40   ; uno al azar
	jr nc,L_5E40		;5e41
	add a,c			;5e43
	ld e,a			;5e44
	call byte_de_la_tabla		;5e45
	cp 05dh		;5e48   ; los dos ultimos, Lu Bu y Jiang Wei, no salen asi
	jr c,L_5E4E		;5e4a
	ld a,001h		;5e4c
L_5E4E:
	ld hl,0d0f2h		;5e4e   ; los que ya estan con alguien
	ld bc,00014h		;5e51
lleva_alguien:		; Igual que en la primera historia
	cpir		;5e54
	ret z			;5e56
	ld hl,0d00ch		;5e57   ; ni los que lleve cualquiera de los cuatro
	ld b,004h		;5e5a
mira_los_cinco_de_uno:
	push hl			;5e5c
	push bc			;5e5d
	ld bc,00005h		;5e5e
	cpir		;5e61   ; los cinco de este jugador
	pop bc			;5e63
	pop hl			;5e64
	ret z			;5e65   ; ya lo tiene alguien
	ld de,00030h		;5e66
	add hl,de			;5e69   ; la ficha siguiente
	djnz mira_los_cinco_de_uno		;5e6a
	dec a			;5e6c
	ld (067a3h),a		;5e6d   ; que general es
	ld a,002h		;5e70   ; la lamina 2
	ld bc,00000h		;5e72   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;5e75
	call 0c85ah		;5e78   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c86ch		;5e7b   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_5E8E		;5e7e
	ld a,(0d0e6h)		;5e80   ; cuantos generales tiene
	cp 005h		;5e83   ; si ya lleva cinco, el ordenador lo deja
	jr nz,L_5E89		;5e85
	jr L_5E8E		;5e87
L_5E89:
	ld a,001h		;5e89   ; si no, dice que si
	ld (05663h),a		;5e8b   ; lo que contestara el ordenador
L_5E8E:
	ld a,01ch		;5e8e   ; texto 1C: Tienes delante a alguien que parece un guerrero sin señor. ¿Le saludas?
	call dice		;5e90   ; escribe en el cuadro el texto A de la lista de A800
	call 0c80fh		;5e93   ; limpia el cuadro de texto
	ld a,(0cfb1h)		;5e96   ; la respuesta: 0 si, 1 no
	or a			;5e99
	ret nz			;5e9a
	call carga_los_generales		;5e9b   ; los generales, a 8000
	call lee_al_general		;5e9e   ; su nombre, lo que suma y lo que pide
	ld a,01dh		;5ea1   ; texto 1D: «¿No sois el señor [héroe]? Me llamo [rival] y vivo por aquí. No...
	call dice		;5ea3   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;5ea6   ; el ordenador solo hace una pausa
	call cumple_lo_que_pide		;5ea9   ; con acarreo si basta una de las cuatro cualidades
	jr c,acepta		;5eac
	ld a,01fh		;5eae   ; «debo servir a otro»
	call dice		;5eb0   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;5eb3   ; el ordenador solo hace una pausa
acepta:
	ld a,01eh		;5eb6   ; texto 1E: «¡Que me toméis a mí, tan torpe como soy...! Yo, [rival], daré la vida...
	call dice		;5eb8   ; escribe en el cuadro el texto A de la lista de A800
entra_a_servir:
	ld hl,067a3h		;5ebb   ; que general es
	inc (hl)			;5ebe
	ld a,(0d0e6h)		;5ebf   ; cuantos generales tiene
	cp 005h		;5ec2
	jr z,echa_a_uno		;5ec4   ; con cinco hay que echar a uno
	call suma_al_general		;5ec6   ; sus hombres, AT, DF y MP, a los del heroe
	ld hl,0d0e6h		;5ec9   ; cuantos generales tiene
	inc (hl)			;5ecc
	jp espera_la_barra		;5ecd   ; el ordenador solo hace una pausa
echa_a_uno:
	xor a			;5ed0   ; los textos comunes
	call pon_los_textos		;5ed1
	ld a,001h		;5ed4   ; ventana de los generales
	ld (0688fh),a		;5ed6   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call a_quien_echa		;5ed9
	xor a			;5edc
	ld (0688fh),a		;5edd   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ret			;5ee0
lee_al_general:		; Su nombre, lo que suma y lo que pide
	ld a,(067a3h)		;5ee1   ; que general es
	ld de,(08000h)		;5ee4   ; la lista de los nombres de los generales
	call 0c866h		;5ee8   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;5eeb   ; el nombre del otro
	ld (067a4h),hl		;5eee   ; su nombre
	ld a,(067a3h)		;5ef1   ; que general es
	ld l,008h		;5ef4   ; ocho bytes cada uno
	call 0c84bh		;5ef6   ; A por L, en DE
	ld hl,(08002h)		;5ef9   ; los numeros de los generales
	add hl,de			;5efc
	ld (06790h),hl		;5efd   ; los numeros del general
	ld de,00004h		;5f00   ; los cuatro ultimos: lo que pide
	add hl,de			;5f03
	ld de,0675eh		;5f04   ; los generales de la lista
	ld bc,00004h		;5f07
	ldir		;5f0a   ; 4 bytes
	ld hl,(0675fh)		;5f0c   ; dos de lo que pide el general
	ld a,l			;5f0f
	ld h,l			;5f10
	ld h,a			;5f11
	ld (0675fh),hl		;5f12   ; el orden de los dos del medio va cambiado
	ret			;5f15
cumple_lo_que_pide:		; Con acarreo si basta una de las cuatro cualidades
	ld hl,0675eh		;5f16   ; los generales de la lista
	ld de,0d0c6h		;5f19   ; su virtud
	ld b,004h		;5f1c   ; las cuatro
mira_lo_que_pide:
	ld a,(hl)			;5f1e   ; 0: eso le da igual
	or a			;5f1f   ; 0: eso le da igual
	jr z,L_5F26		;5f20
	ld a,(de)			;5f22
	cp (hl)			;5f23   ; le llega
	jr nc,cumple		;5f24
L_5F26:
	inc hl			;5f26
	inc de			;5f27
	djnz mira_lo_que_pide		;5f28
	xor a			;5f2a
	ret			;5f2b
cumple:
	scf			;5f2c
	ret			;5f2d
carga_los_generales:
	ld a,001h		;5f2e
	ld (05653h),a		;5f30   ; 1: en 8000 estan los generales y no la ciudad
	ld hl,0008eh		;5f33   ; sector 08E
	ld b,004h		;5f36   ; 4 sectores
	jp 0c80ch		;5f38   ; B sectores desde el HL, a 8000

; ----------------------------------------------------------------------
; DATOS los_generales_de_cada_zona: Los generales de cada zona
;   0x5f3b..0x5f83  (72 bytes)
DATA_los_generales_de_cada_zona:
	defb 041h,05fh,056h,05fh,078h,05fh,013h,001h,002h,003h,004h,005h,006h,009h,00ah,00bh	; 5f3b  A_V_x_..........
	defb 00dh,00eh,00fh,010h,014h,015h,019h,01ah,01bh,01ch,01dh,020h,01fh,021h,023h,024h	; 5f4b  ........... .!#$
	defb 025h,026h,027h,028h,029h,02ah,02bh,02dh,02eh,02fh,031h,032h,033h,034h,035h,038h	; 5f5b  %&'()*+-./123458
	defb 039h,03ah,03bh,03dh,03fh,040h,044h,047h,048h,04bh,04ch,04dh,04fh,009h,050h,051h	; 5f6b  9:;=?@DGHKLMO.PQ
	defb 052h,053h,054h,055h,057h,058h,059h,05bh	; 5f7b  RSTUWXY[

; ======================================================================
; CODIGO 0x5f83..0x6229  (678 bytes)
; ======================================================================


menu_de_ordenes:		; SHIFT: tacticas, objetos, generales y mapa
	call 0c80fh		;5f83   ; limpia el cuadro de texto
	ld a,03dh		;5f86   ; texto 3D: Objeto / Táctica / Ver los vasallos / Ver el mapa
	call dice		;5f88   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,06938h		;5f8b   ; donde va la flecha de cada orden
	ld a,020h		;5f8e
	call abre_el_menu		;5f90
	call 0c86ch		;5f93   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_en_el_menu		;5f96
	call 0c86fh		;5f98   ; que piense el ordenador
	ld a,014h		;5f9b   ; ruido de aceptar
	call 0c872h		;5f9d   ; toca lo que diga A y, si es musica, la apunta
	ld a,(06890h)		;5fa0   ; lo que quiere hacer el ordenador
	bit 3,a		;5fa3   ; que use la tactica que cura
	jp z,orden_objetos		;5fa5
	ld a,001h		;5fa8   ; la segunda opcion
	call pon_la_flecha_en		;5faa
	call 0c86fh		;5fad   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;5fb0   ; ruido de aceptar
	call 0c872h		;5fb2   ; toca lo que diga A y, si es musica, la apunta
	jp orden_tacticas		;5fb5
elige_en_el_menu:
	call mueve_y_mira		;5fb8
	ld a,(068fah)		;5fbb   ; 1: se ha dejado el menu
	or a			;5fbe
	jr nz,deja_el_menu_de_ordenes		;5fbf
	ld a,(068f9h)		;5fc1   ; la opcion senalada
	or a			;5fc4
	jr z,orden_objetos		;5fc5
	cp 001h		;5fc7
	jp z,orden_tacticas		;5fc9
	cp 002h		;5fcc
	jp z,orden_generales		;5fce
	jp mira_el_mapa		;5fd1   ; con las flechas se pasea por todo el mapa
deja_el_menu_de_ordenes:
	call 0c80fh		;5fd4   ; limpia el cuadro de texto
	ld a,015h		;5fd7   ; ruido de no
	call 0c872h		;5fd9   ; toca lo que diga A y, si es musica, la apunta
	jp pide_el_dado		;5fdc
orden_objetos:
	ld hl,0691ah		;5fdf   ; menu de los objetos
	ld a,028h		;5fe2
	call abre_el_menu		;5fe4
	call 0c80fh		;5fe7   ; limpia el cuadro de texto
	ld a,0d0h		;5fea
	call pinta_la_flecha		;5fec
	ld hl,0ff00h		;5fef
	ld (067c3h),hl		;5ff2   ; ninguno elegido
	call 0c86ch		;5ff5   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_objeto		;5ff8
	jp elige_por_el_el_objeto		;5ffa
elige_objeto:
	call espera_un_cuadro		;5ffd
	call mueve_la_flecha		;6000
	call nombra_el_objeto		;6003
	ld a,(0cf49h)		;6006   ; la barra
	bit 4,a		;6009   ; la barra
	jr nz,usa_el_objeto		;600b
	bit 5,a		;600d   ; SHIFT
	jp nz,deja_los_objetos		;600f
	jr elige_objeto		;6012
usa_el_objeto:
	ld a,(067c3h)		;6014   ; que objeto es
	or a			;6017
	jr z,L_6025		;6018
	ld hl,0688fh		;601a   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,(hl)		;601d   ; en combate solo valen los tres primeros
	jr z,L_602C		;601f
	cp 004h		;6021
	jr c,L_602C		;6023
L_6025:
	ld a,015h		;6025   ; ruido de no
	call 0c872h		;6027   ; toca lo que diga A y, si es musica, la apunta
	jr elige_objeto		;602a
L_602C:
	cp 004h		;602c   ; el cuarto es para guardarlo
	jr z,L_6025		;602e
	cp 008h		;6030   ; las armas tampoco se usan
	jr nc,L_6025		;6032
lo_usa:
	ld a,014h		;6034   ; ruido de aceptar
	call 0c872h		;6036   ; toca lo que diga A y, si es musica, la apunta
	call borra_la_flecha		;6039
	ld hl,067a6h		;603c   ; la orden que borra la descripcion
	call 0c806h		;603f   ; da al VDP la orden de 15 bytes de HL
	ld a,(067c3h)		;6042   ; que objeto es
	dec a			;6045
	ld de,(0a804h)		;6046   ; su nombre
	call 0c866h		;604a   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfa5h),hl		;604d   ; el nombre del objeto
	ld a,034h		;6050   ; texto 34: ¡[héroe] usa [objeto]!
	call dice		;6052   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;6055   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(067c3h)		;6058   ; que objeto es
	dec a			;605b
	ld de,067b5h		;605c   ; que hace cada objeto
	call 0c866h		;605f   ; HL = la entrada A de la lista de direcciones DE
	jp (hl)			;6062   ; salta ahi
deja_los_objetos:
	call borra_la_flecha		;6063
L_6066:
	ld a,015h		;6066   ; ruido de no
	call 0c872h		;6068   ; toca lo que diga A y, si es musica, la apunta
	ld hl,067a6h		;606b   ; la orden que borra la descripcion
	call 0c806h		;606e   ; da al VDP la orden de 15 bytes de HL
	ld a,(0688fh)		;6071   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;6074   ; dentro de un combate
	jp nz,tu_golpe		;6076
	jp pide_el_dado		;6079
pildora_de_oro:
	ld b,064h		;607c   ; cien hombres
	jr toma_la_pildora		;607e
pildora_de_plata:
	ld b,032h		;6080   ; cincuenta
	jr toma_la_pildora		;6082
pildora_roja:
	ld b,014h		;6084   ; veinte
toma_la_pildora:
	call suma_hombres		;6086
	jp c,no_hacia_falta		;6089
	ld (0d0c2h),a		;608c   ; sus hombres
	ld l,b			;608f
	call numero_corto		;6090
	ld hl,(0cfbfh)		;6093   ; las cifras del numero
	dec hl			;6096
	ld (0cfbfh),hl		;6097   ; las cifras del numero
	ld a,02eh		;609a   ; texto 2E: ¡Se recuperan [n] soldados!
	ld de,08848h		;609c
	call dice_en		;609f
	call pon_los_hombres		;60a2
	ld hl,(0cfbfh)		;60a5   ; las cifras del numero
	inc hl			;60a8
	ld (0cfbfh),hl		;60a9   ; las cifras del numero
lo_gasta:
	call quita_el_objeto		;60ac   ; los de detras se corren un sitio
	call pinta_los_objetos		;60af   ; los ocho huecos, en dos filas de cuatro
	jp L_5B32		;60b2
no_hacia_falta:
	ld a,(067c3h)		;60b5   ; que objeto es
	cp 003h		;60b8   ; la roja no quita la enfermedad
	jp nc,no_hace_falta		;60ba
	ld hl,0d0e2h		;60bd   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,(hl)		;60c0   ; bit 1: enfermo
	jp z,no_hace_falta		;60c2
	res 1,(hl)		;60c5   ; curado
	ld hl,067c5h		;60c7   ; «La enfermedad se ha curado»
	ld de,08848h		;60ca
	call 0c854h		;60cd   ; escribe el texto de HL en la columna E y la linea D
	jr lo_gasta		;60d0
a_quien:		; La carta secreta y el libro de Sun Wu: contra que jugador
	ld a,(068f9h)		;60d2   ; la opcion senalada
	ld (068fbh),a		;60d5   ; que objeto era
	ld a,035h		;60d8   ; texto 35: Elige un general.
	ld de,08848h		;60da
	call dice_en		;60dd
	ld a,0c0h		;60e0
	ld (0494eh),a		;60e2   ; la columna de la cara
	ld (0495dh),a		;60e5
	add a,020h		;60e8
	ld (0496ch),a		;60ea
	ld hl,0cf55h		;60ed   ; 1: sin animaciones (F2)
	ld a,(hl)			;60f0
	ld (hl),001h		;60f1
	inc hl			;60f3
	ld (hl),a			;60f4
	jp empieza_por_otro		;60f5
elige_a_quien:
	call espera_un_cuadro		;60f8
	ld a,(0cf49h)		;60fb   ; lo que se acaba de apretar
	bit 2,a		;60fe   ; izquierda
	jr nz,el_de_antes		;6100
	bit 3,a		;6102   ; derecha
	jr nz,el_siguiente		;6104
	bit 4,a		;6106   ; la barra
	jr nz,este_mismo		;6108
	bit 5,a		;610a   ; SHIFT
	jr nz,lo_deja		;610c
	jr elige_a_quien		;610e
lo_deja:
	ld hl,(0d0d9h)		;6110   ; en que casilla esta
	call 0c83fh		;6113   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;6116   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;6119   ; la ficha del que juega: su turno, de 1 a 4
	ld (04d31h),a		;611c   ; a quien no hay que pintar
	ld bc,(0d0c0h)		;611f   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;6123
	call 0c85ah		;6126   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c80fh		;6129   ; limpia el cuadro de texto
	ld hl,068eah		;612c   ; la orden que borra la ventana de la derecha
	call 0c806h		;612f   ; da al VDP la orden de 15 bytes de HL
	ld a,(0cf56h)		;6132   ; como estaba la F2
	ld (0cf55h),a		;6135   ; 1: sin animaciones (F2)
	jp L_6066		;6138
el_de_antes:
	ld hl,06b0bh		;613b   ; cuantos quedan
	ld a,(hl)			;613e
	or a			;613f
	jr z,L_6153		;6140
	dec (hl)			;6142   ; el de la izquierda
L_6143:
	ld e,(hl)			;6143
	ld hl,06229h		;6144   ; el orden de los cuatro
	call byte_de_la_tabla		;6147
	ld b,(hl)			;614a
	ld a,(0d0c0h)		;614b   ; se salta a si mismo
	cp b			;614e
	jr z,el_de_antes		;614f
	jr ensena_al_elegido		;6151   ; a si mismo no
L_6153:
	ld (hl),003h		;6153
	jr L_6143		;6155
el_siguiente:
	ld hl,06b0bh		;6157   ; cuantos quedan
	ld a,(hl)			;615a
	cp 003h		;615b
	jr z,L_6170		;615d
	inc (hl)			;615f   ; el de la derecha
L_6160:
	ld e,(hl)			;6160
	ld hl,06229h		;6161   ; el orden de los cuatro
	call byte_de_la_tabla		;6164
	ld b,(hl)			;6167
	ld a,(0d0c0h)		;6168   ; se salta a si mismo
	cp b			;616b
	jr z,el_siguiente		;616c
	jr ensena_al_elegido		;616e
L_6170:
	ld (hl),000h		;6170
	jr L_6160		;6172
este_mismo:
	ld a,(0cf56h)		;6174   ; como estaba la F2
	ld (0cf55h),a		;6177   ; 1: sin animaciones (F2)
	ld a,(067c3h)		;617a   ; que objeto es
	cp 005h		;617d   ; 5: la carta secreta
	jp z,roba_un_general		;617f   ; la carta secreta
	ld a,014h		;6182   ; ruido de aceptar
	call 0c872h		;6184   ; toca lo que diga A y, si es musica, la apunta
	push ix		;6187
	ld a,001h		;6189   ; un dado
	call echa_los_dados		;618b
	call espera_los_dados		;618e   ; hasta que se paren todos
	call suma_los_dados		;6191
	ld l,005h		;6194   ; por cinco
	call 0c84bh		;6196   ; A por L, en DE
	pop ix		;6199
	ld a,(ix+025h)		;619b   ; los hombres que le costara la emboscada
	add a,e			;619e   ; se suma a lo que ya le esperase
	jr nc,L_61A3		;619f
	ld a,0ffh		;61a1
L_61A3:
	ld (ix+025h),a		;61a3   ; bit 3: tiene una emboscada
	set 3,(ix+022h)		;61a6   ; aviso 3: le espera una emboscada
	ex de,hl			;61aa
	call numero		;61ab   ; HL en cinco letras, sin ceros delante
	ld de,09048h		;61ae
	ld hl,0482ch		;61b1   ; las dos ultimas cifras
	call 0c854h		;61b4   ; escribe el texto de HL en la columna E y la linea D
	call quita_el_objeto		;61b7   ; los de detras se corren un sitio
	call pinta_los_objetos		;61ba   ; los ocho huecos, en dos filas de cuatro
	jp L_5B32		;61bd
ensena_al_elegido:
	ld a,(06b0bh)		;61c0   ; cuantos quedan
	ld l,030h		;61c3   ; su ficha
	call 0c84bh		;61c5   ; A por L, en DE
	ld ix,0d000h		;61c8   ; las fichas de los cuatro
	add ix,de		;61cc
L_61CE:
	ld a,(ix+000h)		;61ce   ; su turno
	ld (04d31h),a		;61d1   ; a quien no hay que pintar
	ld l,(ix+019h)		;61d4   ; en que casilla esta
	ld h,(ix+01ah)		;61d7   ; donde esta
	call 0c83fh		;61da   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;61dd   ; pinta las 7 por 7 baldosas de D6B0
	call pinta_a_los_demas		;61e0   ; A cada uno, si cae dentro de la ventana
	ld b,(ix+001h)		;61e3   ; que heroe es
	call pinta_su_muneco		;61e6
	call 0c85ah		;61e9   ; pasa el dibujo que hay preparado a la ventana grande
	ld c,(ix+001h)		;61ec   ; que heroe es
	xor a			;61ef
	call pinta_la_cara		;61f0
	ld a,(ix+001h)		;61f3   ; que heroe es
	call pinta_su_nombre		;61f6
	call 0c86ch		;61f9   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp nc,elige_a_quien		;61fc
	ld a,(06890h)		;61ff   ; lo que quiere hacer el ordenador
	bit 4,a		;6202   ; ya tiene a quien
	jp nz,este_mismo		;6204
	jp elige_a_quien_por_el		;6207   ; al que vaya mas adelantado
empieza_por_otro:
	ld ix,0d000h		;620a   ; las fichas de los cuatro
	ld de,00030h		;620e
	ld bc,00400h		;6211
	ld a,(0d0c1h)		;6214   ; que heroe es
L_6217:
	cp (ix+001h)		;6217   ; que heroe es
	jr nz,L_6222		;621a
	add ix,de		;621c
	inc c			;621e
	djnz L_6217		;621f
	ret			;6221
L_6222:
	ld a,c			;6222
	ld (06b0bh),a		;6223   ; cuantos quedan
	jp ensena_al_elegido		;6226

; ----------------------------------------------------------------------
; DATOS el_orden_de_los_cuatro: El orden de los cuatro
;   0x6229..0x622d  (4 bytes)
DATA_el_orden_de_los_cuatro:
	defb 000h,000h,000h,000h	; 6229

; ======================================================================
; CODIGO 0x622d..0x675d  (1328 bytes)
; ======================================================================


caballo_veloz:
	call quita_el_objeto		;622d   ; los de detras se corren un sitio
	call pinta_los_objetos		;6230   ; los ocho huecos, en dos filas de cuatro
	call 0c86fh		;6233   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;6236   ; limpia el cuadro de texto
	ld a,002h		;6239   ; dos dados
	call echa_los_dados		;623b
	jp L_416D		;623e
quita_el_objeto:		; Los de detras se corren un sitio
	ld hl,0d0c0h		;6241   ; la ficha del que juega: su turno, de 1 a 4
	ld b,007h		;6244
	ld a,(068f9h)		;6246   ; la opcion senalada
	add a,011h		;6249
	cp 018h		;624b
	jr nz,cierra_el_hueco		;624d
	ld hl,0d0d8h		;624f   ; el ultimo de sus objetos
	jr borra_el_ultimo		;6252
cierra_el_hueco:
	ld e,a			;6254
	ld d,000h		;6255
	add hl,de			;6257   ; el hueco
	ex de,hl			;6258
	push de			;6259
	pop hl			;625a
	inc hl			;625b   ; desde el de despues
	ld a,b			;625c
	ld bc,(068f9h)		;625d   ; la opcion senalada
	sub c			;6261   ; cuantos hay detras
	ld c,a			;6262
	ld b,000h		;6263
	ldir		;6265   ; todos un sitio
	dec hl			;6267
borra_el_ultimo:
	ld (hl),000h		;6268
	ret			;626a
nombra_el_objeto:
	ld a,(068f9h)		;626b   ; la opcion senalada
	ld hl,067c4h		;626e   ; cual se ha descrito
	cp (hl)			;6271
	ret z			;6272
	ld (hl),a			;6273
	ld e,a			;6274
	ld hl,0d0d1h		;6275   ; su arma
	call byte_de_la_tabla		;6278
	or a			;627b   ; 0: hueco vacio
	jr z,hueco_vacio		;627c
	ld (067c3h),a		;627e   ; que objeto es
	ld hl,067a6h		;6281   ; la orden que borra la descripcion
	call 0c806h		;6284   ; da al VDP la orden de 15 bytes de HL
	ld a,(067c3h)		;6287   ; que objeto es
	dec a			;628a
	ld de,(0a804h)		;628b   ; su nombre
	call 0c866h		;628f   ; HL = la entrada A de la lista de direcciones DE
	jp 0c851h		;6292   ; escribe el texto de HL en el cuadro
hueco_vacio:
	ld (067c3h),a		;6295   ; que objeto es
	ld hl,067a6h		;6298   ; la orden que borra la descripcion
	jp 0c806h		;629b   ; da al VDP la orden de 15 bytes de HL
elige_por_el_el_objeto:
	call nombra_el_objeto		;629e
	call 0c86fh		;62a1   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,06890h		;62a4   ; lo que quiere hacer el ordenador
	ld a,(hl)			;62a7
	cp 003h		;62a8   ; 3: la carta secreta
	jr z,la_carta		;62aa
	bit 0,(hl)		;62ac   ; que se cure con un objeto
	jr z,el_que_toque		;62ae
	ld hl,0d0d1h		;62b0   ; su arma
	ld bc,00800h		;62b3
	ld a,(0d0e2h)		;62b6   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,a		;62b9   ; aviso 1: enfermo
	jp nz,busca_para_la_enfermedad		;62bb
L_62BE:
	ld a,(hl)			;62be   ; un hechizo o una pildora
	or a			;62bf
	jr z,L_62C6		;62c0
	cp 004h		;62c2
	jr c,ya_lo_tiene		;62c4
L_62C6:
	inc hl			;62c6   ; el hueco siguiente
	inc c			;62c7
	djnz L_62BE		;62c8
ya_lo_tiene:
	ld a,c			;62ca
	call pon_la_flecha_en		;62cb
	call nombra_el_objeto		;62ce
	call 0c86fh		;62d1   ; los 30 cuadros que el ordenador espera antes de contestar
	jp lo_usa		;62d4
el_que_toque:
	ld a,006h		;62d7
	bit 1,(hl)		;62d9
	jr nz,L_62DF		;62db
	ld a,007h		;62dd
L_62DF:
	ld hl,0d0d1h		;62df   ; su arma
	ld bc,00800h		;62e2
busca_el_objeto:
	cp (hl)			;62e5   ; es el que busca
	jr z,ya_lo_tiene		;62e6
	inc hl			;62e8   ; el hueco siguiente
	inc c			;62e9
	djnz busca_el_objeto		;62ea
	jp ya_lo_tiene		;62ec   ; no lo tiene: usa el que caiga
la_carta:
	ld hl,0d0d1h		;62ef   ; su arma
	ld bc,00800h		;62f2
	ld a,005h		;62f5
	jr busca_el_objeto		;62f7
busca_para_la_enfermedad:
	ld a,(hl)			;62f9
	or a			;62fa
	jr z,L_6301		;62fb
	cp 003h		;62fd
	jr c,ya_lo_tiene		;62ff
L_6301:
	inc hl			;6301
	inc c			;6302
	djnz busca_para_la_enfermedad		;6303
	ld hl,0d0d1h		;6305   ; su arma
	ld bc,00800h		;6308
	jr L_62BE		;630b
elige_a_quien_por_el:		; Al que vaya mas adelantado
	ld hl,06890h		;630d   ; lo que quiere hacer el ordenador
	set 4,(hl)		;6310   ; ya tiene a quien
	ld b,004h		;6312
	ld ix,0d000h		;6314   ; las fichas de los cuatro
	ld de,(0d0d9h)		;6318   ; en que casilla esta
	ld a,e			;631c
	and 0e0h		;631d
	ld e,a			;631f
L_6320:
	ld a,(0d0c0h)		;6320   ; la ficha del que juega: su turno, de 1 a 4
	cp (ix+000h)		;6323   ; su turno
	jr z,L_6341		;6326
	ld a,(06890h)		;6328   ; lo que quiere hacer el ordenador
	cp 003h		;632b
	jr nz,L_6335		;632d
	ld a,(ix+026h)		;632f   ; cuantos generales tiene
	or a			;6332
	jr z,L_6341		;6333
L_6335:
	ld l,(ix+019h)		;6335   ; lee dos veces el mismo byte: la fila sale mal
	ld h,(ix+019h)		;6338   ; en que casilla esta
	xor a			;633b
	sbc hl,de		;633c
	jp c,L_61CE		;633e   ; si no va mas adelantado, el siguiente
L_6341:
	push de			;6341
	ld de,00030h		;6342   ; la ficha siguiente
	add ix,de		;6345
	pop de			;6347
	djnz L_6320		;6348
al_azar:
	call 0c84eh		;634a   ; un numero al azar de 0 a 255, en A
	and 003h		;634d   ; uno de los cuatro
	ld (06b0bh),a		;634f   ; cuantos quedan
	ld l,030h		;6352
	call 0c84bh		;6354   ; A por L, en DE
	ld hl,0d000h		;6357   ; las fichas de los cuatro
	add hl,de			;635a
	ld a,(0d0c0h)		;635b   ; la ficha del que juega: su turno, de 1 a 4
	cp (hl)			;635e
	jr z,al_azar		;635f
	ld a,(06890h)		;6361   ; lo que quiere hacer el ordenador
	cp 003h		;6364
	jp nz,ensena_al_elegido		;6366
	ld de,00026h		;6369
	add hl,de			;636c
	ld a,(hl)			;636d
	or a			;636e
	jr z,al_azar		;636f
	jp ensena_al_elegido		;6371
orden_generales:
	ld a,(0d0e6h)		;6374   ; cuantos generales tiene
	or a			;6377
	jp nz,ensena_los_generales		;6378
	call 0c80fh		;637b   ; limpia el cuadro de texto
	ld a,015h		;637e   ; ruido de no
	call 0c872h		;6380   ; toca lo que diga A y, si es musica, la apunta
	ld a,036h		;6383   ; texto 36: No tienes vasallos.
	call dice		;6385   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;6388   ; los 30 cuadros que el ordenador espera antes de contestar
	jp menu_de_ordenes		;638b   ; SHIFT
ensena_los_generales:
	call carga_los_generales		;638e
	ld a,008h		;6391   ; bit 3: solo mirar
	ld (0688fh),a		;6393   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call 0c803h		;6396   ; la vuelve a poner
	call ventana_de_generales		;6399
	call 0c80fh		;639c   ; limpia el cuadro de texto
	xor a			;639f
	ld (0688fh),a		;63a0   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	jp L_4096		;63a3
roba_un_general:		; La carta secreta
	ld a,(ix+026h)		;63a6   ; cuantos generales tiene
	or a			;63a9
	jr nz,escoge_general		;63aa
	ld a,001h		;63ac
	ld (0cf55h),a		;63ae   ; 1: sin animaciones (F2)
	ld a,015h		;63b1   ; ruido de no
	call 0c872h		;63b3   ; toca lo que diga A y, si es musica, la apunta
	ld a,036h		;63b6   ; texto 36: No tienes vasallos.
	ld de,09048h		;63b8
	call dice_en		;63bb
	call 0c86fh		;63be   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,090h		;63c1
	ld (0cf9ah),a		;63c3   ; la linea del cuadro
	ld a,010h		;63c6
	ld (0cf9eh),a		;63c8   ; el alto del cuadro
	call 0c80fh		;63cb   ; limpia el cuadro de texto
	ld a,080h		;63ce
	ld (0cf9ah),a		;63d0   ; la linea del cuadro
	ld a,020h		;63d3
	ld (0cf9eh),a		;63d5   ; el alto del cuadro
	jp elige_a_quien		;63d8
escoge_general:
	ld (0675dh),a		;63db   ; cuantos generales hay en la lista
	push ix		;63de
	ld a,014h		;63e0   ; ruido de aceptar
	call 0c872h		;63e2   ; toca lo que diga A y, si es musica, la apunta
	pop ix		;63e5
	ld (0679ah),ix		;63e7   ; la ficha del otro
	ld de,0000ch		;63eb
	add ix,de		;63ee
	ld (0679ch),ix		;63f0   ; los generales del otro
	ld hl,(0679ch)		;63f4   ; los generales del otro
	ld de,0675eh		;63f7   ; los generales de la lista
	ld bc,00005h		;63fa   ; sus cinco
	ldir		;63fd   ; 5 bytes
	call 0c857h		;63ff   ; pasa la ventana de la derecha, columna a columna
	call 0c80fh		;6402   ; limpia el cuadro de texto
	ld a,037h		;6405   ; texto 37: ¿A quién te quieres llevar?
	call dice		;6407   ; escribe en el cuadro el texto A de la lista de A800
	call carga_los_generales		;640a
	call lista_de_generales		;640d
	xor a			;6410
	ld (06768h),a		;6411   ; el general que se mira
	call ensena_al_general		;6414   ; la cara y los numeros
	call elige_general		;6417
	jr nc,lo_intenta		;641a
	ld a,015h		;641c   ; ruido de no
	call 0c872h		;641e   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;6421   ; limpia el cuadro de texto
	ld a,001h		;6424
	ld (0cf55h),a		;6426   ; 1: sin animaciones (F2)
	call 0c857h		;6429   ; pasa la ventana de la derecha, columna a columna
	ld a,034h		;642c   ; texto 34: ¡[héroe] usa [objeto]!
	call dice		;642e   ; escribe en el cuadro el texto A de la lista de A800
	ld a,035h		;6431   ; texto 35: Elige un general.
	ld de,08848h		;6433
	call dice_en		;6436
	jp ensena_al_elegido		;6439
lo_intenta:
	ld hl,(0cfbbh)		;643c   ; el nombre del otro
	ld (067a4h),hl		;643f   ; su nombre
	ld a,(068f9h)		;6442   ; la opcion senalada
	ld (067a2h),a		;6445   ; en que sitio de la lista esta
	call cual_es_este		;6448
	inc a			;644b
	ld (067a3h),a		;644c   ; que general es
	ld a,(068fbh)		;644f   ; el objeto que se usa
	ld (068f9h),a		;6452   ; la opcion senalada
	call quita_el_objeto		;6455   ; los de detras se corren un sitio
	call pinta_los_objetos		;6458   ; los ocho huecos, en dos filas de cuatro
	ld a,038h		;645b   ; texto 38: [héroe] envía a [rival]: [objeto].
	ld de,08848h		;645d
	call dice_en		;6460
	call 0c84eh		;6463   ; tres de cada ocho veces, acepta
	and 007h		;6466
	cp 003h		;6468
	jr c,se_viene		;646a
	ld a,039h		;646c   ; texto 39: [rival] no acepta cambiar de señor.
	call dice		;646e   ; escribe en el cuadro el texto A de la lista de A800
	jp L_5B32		;6471
se_viene:
	call resta_al_general		;6474
	ld l,030h		;6477
	ld a,(ix+000h)		;6479   ; su turno
	dec a			;647c
	call 0c84bh		;647d   ; A por L, en DE
	ld a,e			;6480
	add a,050h		;6481
	ld e,a			;6483
	ld d,0b0h		;6484
	ld l,(ix+01ch)		;6486   ; los hombres que puede llevar
	call pon_tres_cifras		;6489
	ld a,03ah		;648c   ; texto 3A: [rival] entra al servicio de [héroe].
	call dice		;648e   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e6h		;6491   ; cuantos generales tiene
	ld a,(hl)			;6494
	cp 005h		;6495
	jr z,sin_sitio		;6497
	inc (hl)			;6499
L_649A:
	call suma_al_general		;649a   ; sus hombres, AT, DF y MP, a los del heroe
	call pinta_los_numeros		;649d
	ld a,(0688fh)		;64a0   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;64a3
	ret nz			;64a4
	jp L_5B32		;64a5
sin_sitio:
	ld hl,(0679ah)		;64a8   ; la ficha del otro
	ld (0679eh),hl		;64ab   ; el otro, guardado
	ld hl,(0679ch)		;64ae   ; los generales del otro
	ld (067a0h),hl		;64b1   ; sus generales, guardado
a_quien_echa:
	call 0c80fh		;64b4   ; limpia el cuadro de texto
	ld a,03bh		;64b7   ; texto 3B: [héroe] ya no puede tener más vasallos. ¿A quién despides?
	call dice		;64b9   ; escribe en el cuadro el texto A de la lista de A800
ventana_de_generales:
	call 0c857h		;64bc   ; pasa la ventana de la derecha, columna a columna
	ld ix,0d0c0h		;64bf   ; la ficha del que juega: su turno, de 1 a 4
	ld a,(0d0e6h)		;64c3   ; cuantos generales tiene
	ld (0675dh),a		;64c6   ; cuantos generales hay en la lista
	ld hl,0d0cch		;64c9   ; las casillas de sucesos van con la partida
	ld de,0675eh		;64cc   ; los generales de la lista
	ld bc,00005h		;64cf
	ldir		;64d2   ; 5 bytes
	call lista_de_generales		;64d4
	xor a			;64d7
	ld (06768h),a		;64d8   ; el general que se mira
	call ensena_al_general		;64db   ; la cara y los numeros
	call elige_general		;64de
	jr c,no_echa_a_nadie		;64e1
	ld a,(068f9h)		;64e3   ; la opcion senalada
	ld (067a2h),a		;64e6   ; en que sitio de la lista esta
	ld hl,0d0c0h		;64e9   ; la ficha del que juega: su turno, de 1 a 4
	ld (0679ah),hl		;64ec   ; la ficha del otro
	ld hl,0d0cch		;64ef   ; sus cinco generales
	ld (0679ch),hl		;64f2   ; los generales del otro
	call resta_al_general		;64f5
	ld a,(067a3h)		;64f8   ; que general es
	dec a			;64fb
	ld l,008h		;64fc
	call 0c84bh		;64fe   ; A por L, en DE
	ld hl,(08002h)		;6501   ; los numeros de los generales
	add hl,de			;6504
	ld (06790h),hl		;6505   ; los numeros del general
	ld hl,0d0e6h		;6508   ; cuantos generales tiene
	inc (hl)			;650b
	jp L_649A		;650c
no_echa_a_nadie:
	ld hl,0688fh		;650f   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 3,(hl)		;6512   ; solo mira a sus generales
	ret nz			;6514
	call 0c80fh		;6515   ; limpia el cuadro de texto
	ld hl,(067a4h)		;6518   ; su nombre
	ld (0cfbbh),hl		;651b   ; el nombre del otro
	ld a,03ch		;651e   ; texto 3C: ¿Dejas sin contratar a [rival]?
	call dice		;6520   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;6523   ; la respuesta: 0 si, 1 no
	or a			;6526
	jp z,L_652D		;6527
	jp a_quien_echa		;652a
L_652D:
	ld a,(0688fh)		;652d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;6530
	ret nz			;6531
	jp L_5B32		;6532
elige_general:
	ld a,(0675dh)		;6535   ; cuantos generales hay en la lista
	dec a			;6538
	ld (0692dh),a		;6539   ; cuantos generales
	ld hl,0692ch		;653c   ; menu de los generales
	ld a,020h		;653f
	call abre_el_menu		;6541
	ld a,0d0h		;6544
	call pinta_la_flecha		;6546
	call 0c86ch		;6549   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr c,elige_el_peor		;654c
L_654E:
	call espera_un_cuadro		;654e
	call mueve_la_flecha		;6551
	call cambia_de_general		;6554
	ld a,(0cf49h)		;6557   ; la barra
	bit 4,a		;655a   ; la barra
	jr nz,L_6566		;655c
	bit 5,a		;655e   ; SHIFT
	jr nz,L_6564		;6560
	jr L_654E		;6562
L_6564:
	scf			;6564
	ret			;6565
L_6566:
	ld hl,0688fh		;6566   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 3,(hl)		;6569   ; solo mira a sus generales
	jr nz,L_654E		;656b
	xor a			;656d
	ret			;656e
cambia_de_general:
	ld a,(068f9h)		;656f   ; la opcion senalada
	ld hl,06768h		;6572   ; el general que se mira
	cp (hl)			;6575
	ret z			;6576
	ld (hl),a			;6577
	jp ensena_al_general		;6578   ; la cara y los numeros
elige_el_peor:		; El ordenador echa al del numero mas bajo
	call 0c86fh		;657b   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,0675eh		;657e   ; los generales de la lista
	ld bc,(l675ch)		;6581
	ld e,0ffh		;6585
	ld a,(hl)			;6587
	inc hl			;6588
L_6589:
	inc e			;6589
	cp (hl)			;658a
	jr c,L_658E		;658b
	ld a,(hl)			;658d
L_658E:
	inc hl			;658e   ; el mas bajo hasta ahora
	djnz L_6589		;658f
	ld a,e			;6591
	ld (068f9h),a		;6592   ; la opcion senalada
	call pon_la_flecha_en		;6595
	call cambia_de_general		;6598
	call 0c86fh		;659b   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;659e   ; ruido de aceptar
	call 0c872h		;65a0   ; toca lo que diga A y, si es musica, la apunta
	xor a			;65a3
	ret			;65a4
suma_al_general:		; Sus hombres, AT, DF y MP, a los del heroe
	ld iy,(06790h)		;65a5   ; los numeros del general
	ld b,004h		;65a9
	ld hl,06792h		;65ab   ; a que casillas de la ficha se suman
L_65AE:
	ld e,(hl)			;65ae   ; a que casilla de la ficha
	inc hl			;65af
	ld d,(hl)			;65b0
	inc hl			;65b1
	ld a,(de)			;65b2   ; se suma
	add a,(iy+000h)		;65b3
	ld (de),a			;65b6
	inc iy		;65b7
	djnz L_65AE		;65b9
	ld hl,(0d0c4h)		;65bb   ; su ataque
	ld h,006h		;65be   ; el ataque, entre 6: los dados
	call 0c842h		;65c0   ; L entre H: queda el cociente en L y el resto en H
	ld a,l			;65c3
	or a			;65c4
	jr nz,L_65C8		;65c5
	inc a			;65c7
L_65C8:
	cp 007h		;65c8
	jr c,L_65CE		;65ca   ; no mas de 6 dados
	ld a,006h		;65cc
L_65CE:
	ld (0d0deh),a		;65ce   ; los dados de su ataque
	ld a,(0d0e7h)		;65d1   ; lo que sobra, mas lo del arma
	add a,h			;65d4
	cp 00ah		;65d5
	jr c,L_65DB		;65d7
	ld a,009h		;65d9   ; no mas de 9
L_65DB:
	ld (0d0dfh),a		;65db   ; los puntos fijos de su ataque
	call pinta_los_numeros		;65de
	ld hl,0d0cch		;65e1   ; en su ficha, el primer sitio libre
	ld bc,00005h		;65e4
	xor a			;65e7
	cpir		;65e8
	ret nz			;65ea
	dec hl			;65eb
	ld a,(067a3h)		;65ec   ; que general es
	ld (hl),a			;65ef
	ld hl,0d0f2h		;65f0   ; y en la lista de los que ya no salen
	ld bc,00014h		;65f3
	xor a			;65f6
	cpir		;65f7
	ret nz			;65f9
	dec hl			;65fa
	ld a,(067a3h)		;65fb   ; que general es
	ld (hl),a			;65fe
	ret			;65ff
resta_al_general:
	ld hl,0675eh		;6600   ; los generales de la lista
	ld de,(067a2h)		;6603   ; en que sitio de la lista esta
	call byte_de_la_tabla		;6607
	ld hl,0d0f2h		;660a   ; vuelve a poder salir
	ld bc,00014h		;660d
	cpir		;6610
	jr nz,L_6617		;6612
	dec hl			;6614
	ld (hl),000h		;6615
L_6617:
	ld hl,0675eh		;6617   ; los generales de la lista
	ld b,004h		;661a
	ld a,(067a2h)		;661c   ; en que sitio de la lista esta
	ld (068f9h),a		;661f   ; la opcion senalada
	cp 004h		;6622
	jr nz,L_662E		;6624
	ld hl,06762h		;6626   ; el ultimo general de la lista
	call borra_el_ultimo		;6629
	jr L_6631		;662c
L_662E:
	call cierra_el_hueco		;662e
L_6631:
	ld hl,0675eh		;6631   ; los generales de la lista
	ld de,(0679ch)		;6634   ; los generales del otro
	ld bc,00005h		;6638   ; lo que sumaba, fuera
	ldir		;663b   ; 5 bytes
	ld ix,(0679ah)		;663d   ; la ficha del otro
	dec (ix+026h)		;6641   ; un general menos
	ld hl,(06790h)		;6644   ; los numeros del general
	ld a,(ix+01ch)		;6647   ; los hombres que puede llevar
	sub (hl)			;664a
	inc hl			;664b
	ld (ix+01ch),a		;664c   ; los hombres que puede llevar
	ld a,(ix+004h)		;664f   ; su ataque
	sub (hl)			;6652
	inc hl			;6653
	ld (ix+004h),a		;6654   ; su ataque
	ld a,(ix+005h)		;6657   ; su DF
	sub (hl)			;665a
	inc hl			;665b
	ld (ix+005h),a		;665c   ; su DF
	ld a,(ix+01dh)		;665f   ; los MP que puede llevar
	sub (hl)			;6662
	ld (ix+01dh),a		;6663   ; los MP que puede llevar
	ld l,(ix+004h)		;6666   ; su ataque
	ld h,006h		;6669   ; el ataque, entre 6: los dados
	call 0c842h		;666b   ; L entre H: queda el cociente en L y el resto en H
	ld a,l			;666e
	or a			;666f
	jr nz,L_6673		;6670
	inc a			;6672
L_6673:
	ld (ix+01eh),a		;6673   ; los dados de su ataque
	ld a,h			;6676
	add a,(ix+027h)		;6677   ; lo que suma su arma
	cp 00ah		;667a
	jr c,L_6680		;667c
	ld a,009h		;667e
L_6680:
	ld (ix+01fh),a		;6680   ; los puntos fijos de su ataque
	ld a,(ix+01ch)		;6683   ; los hombres no pasan de los que caben
	cp (ix+002h)		;6686   ; sus hombres
	jr nc,L_668E		;6689
	ld (ix+002h),a		;668b   ; sus hombres
L_668E:
	ld a,(ix+01dh)		;668e   ; los MP que puede llevar
	cp (ix+003h)		;6691   ; sus MP
	ret nc			;6694
	ld (ix+003h),a		;6695   ; sus MP
	ret			;6698
lista_de_generales:
	ld bc,(l675ch)		;6699
	ld ix,0675eh		;669d   ; los generales de la lista
	ld a,031h		;66a1
	ld (06763h),a		;66a3   ; el numero que va delante del nombre
	ld a,050h		;66a6
	ld (06769h),a		;66a8   ; la linea del nombre
L_66AB:
	push bc			;66ab   ; su nombre, en la lista
	ld a,(ix+000h)		;66ac   ; su turno
	dec a			;66af
	ld de,(08000h)		;66b0   ; la lista de los nombres de los generales
	call 0c866h		;66b4   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;66b7   ; el nombre del otro
	ld hl,06763h		;66ba   ; el numero que va delante del nombre
	ld de,(06768h)		;66bd   ; el general que se mira
	ld e,058h		;66c1
	call 0c854h		;66c3   ; escribe el texto de HL en la columna E y la linea D
	ld hl,06769h		;66c6   ; ocho lineas mas abajo
	ld a,(hl)			;66c9
	add a,008h		;66ca
	ld (hl),a			;66cc   ; el numero siguiente
	ld hl,06763h		;66cd   ; el numero que va delante del nombre
	inc (hl)			;66d0
	inc ix		;66d1
	pop bc			;66d3
	djnz L_66AB		;66d4
	ret			;66d6
ensena_al_general:		; La cara y los numeros
	ld hl,06782h		;66d7   ; «NAME»
	ld de,01050h		;66da
	call 0c854h		;66dd   ; escribe el texto de HL en la columna E y la linea D
	call cual_es_este		;66e0
	ld de,(08000h)		;66e3   ; la lista de los nombres de los generales
	call 0c866h		;66e7   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;66ea   ; el nombre del otro
	ld de,01078h		;66ed
	call 0c854h		;66f0   ; escribe el texto de HL en la columna E y la linea D
	call cual_es_este		;66f3
	ld l,a			;66f6
	ld h,000h		;66f7
	add hl,hl			;66f9   ; cuatro piezas por cara
	add hl,hl			;66fa
	ld de,(08004h)		;66fb   ; las caras de los generales
	add hl,de			;66ff
	ex de,hl			;6700
	call pinta_una_cara		;6701   ; la cara de un general son cuatro piezas
	call cual_es_este		;6704
	ld l,008h		;6707
	call 0c84bh		;6709   ; A por L, en DE
	ld hl,(08002h)		;670c   ; los numeros de los generales
	add hl,de			;670f
	ld (06790h),hl		;6710   ; los numeros del general
	ld iy,(06790h)		;6713   ; los numeros del general
	ld l,(iy+000h)		;6717
	ld de,0676dh		;671a   ; sus hombres, en letras
	call dos_cifras		;671d
	ld l,(iy+003h)		;6720
	ld de,06773h		;6723   ; sus MP, en letras
	call dos_cifras		;6726
	ld l,(iy+001h)		;6729
	ld de,06779h		;672c   ; su ataque, en letras
	call dos_cifras		;672f
	ld l,(iy+002h)		;6732
	ld de,0677fh		;6735   ; su DF, en letras
	call dos_cifras		;6738
	ld hl,0676ah		;673b   ; los cuatro numeros del general
	ld de,02078h		;673e
	jp 0c854h		;6741   ; escribe el texto de HL en la columna E y la linea D
dos_cifras:
	push de			;6744
	call numero_corto		;6745
	pop hl			;6748
	ld de,(0482ch)		;6749   ; las dos ultimas cifras
	ld (hl),e			;674d
	inc hl			;674e
	ld (hl),d			;674f
	ret			;6750
cual_es_este:
	ld de,(06768h)		;6751   ; el general que se mira
	ld hl,0675eh		;6755   ; los generales de la lista
	call byte_de_la_tabla		;6758
	dec a			;675b
L_675C:
	ret			;675c

; ----------------------------------------------------------------------
; DATOS cuantos_generales_hay_en_la_lista: Cuantos generales hay en la lista
;   0x675d..0x675e  (1 bytes)
DATA_cuantos_generales_hay_en_la_lista:
	defb 000h	; 675d

; ----------------------------------------------------------------------
; DATOS los_generales_de_la_lista: Los generales de la lista
;   0x675e..0x675f  (1 bytes)
DATA_los_generales_de_la_lista:
	defb 000h	; 675e

; ----------------------------------------------------------------------
; DATOS dos_de_lo_que_pide_el_general: Dos de lo que pide el general
;   0x675f..0x6762  (3 bytes)
DATA_dos_de_lo_que_pide_el_general:
	defb 000h,000h,000h	; 675f

; ----------------------------------------------------------------------
; DATOS el_ultimo_general_de_la_lista: El ultimo general de la lista
;   0x6762..0x6763  (1 bytes)
DATA_el_ultimo_general_de_la_lista:
	defb 000h	; 6762

; ----------------------------------------------------------------------
; DATOS el_numero_que_va_delante_del_nombre: El numero que va delante del
;   nombre
;   0x6763..0x6768  (5 bytes)
DATA_el_numero_que_va_delante_del_nombre:
	defb 031h,03ah,06eh,031h,0ffh	; 6763

; ----------------------------------------------------------------------
; DATOS el_general_que_se_mira: El general que se mira
;   0x6768..0x6769  (1 bytes)
DATA_el_general_que_se_mira:
	defb 000h	; 6768

; ----------------------------------------------------------------------
; DATOS la_linea_del_nombre: La linea del nombre
;   0x6769..0x676a  (1 bytes)
DATA_la_linea_del_nombre:
	defb 000h	; 6769

; ----------------------------------------------------------------------
; DATOS los_cuatro_numeros_del_general: Los cuatro numeros del general
;   0x676a..0x676d  (3 bytes)
DATA_los_cuatro_numeros_del_general:
	defb 048h,050h,03ah	; 676a

; ----------------------------------------------------------------------
; DATOS sus_hombres_en_letras: Sus hombres, en letras
;   0x676d..0x6773  (6 bytes)
DATA_sus_hombres_en_letras:
	defb 030h,030h,040h,04dh,050h,03ah	; 676d

; ----------------------------------------------------------------------
; DATOS sus_mp_en_letras: Sus MP, en letras
;   0x6773..0x6779  (6 bytes)
DATA_sus_mp_en_letras:
	defb 030h,030h,040h,041h,054h,03ah	; 6773

; ----------------------------------------------------------------------
; DATOS su_ataque_en_letras: Su ataque, en letras
;   0x6779..0x677f  (6 bytes)
DATA_su_ataque_en_letras:
	defb 030h,030h,040h,044h,046h,03ah	; 6779

; ----------------------------------------------------------------------
; DATOS su_df_en_letras: Su DF, en letras
;   0x677f..0x6782  (3 bytes)
DATA_su_df_en_letras:
	defb 030h,030h,0ffh	; 677f

; ----------------------------------------------------------------------
; DATOS name: «NAME»
;   0x6782..0x6790  (14 bytes)
DATA_name:
	defb 04eh,041h,04dh,045h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 6782  NAME         .

; ----------------------------------------------------------------------
; DATOS los_numeros_del_general: Los numeros del general
;   0x6790..0x6792  (2 bytes)
DATA_los_numeros_del_general:
	defb 000h,000h	; 6790

; ----------------------------------------------------------------------
; DATOS a_que_casillas_de_la_ficha_se: A que casillas de la ficha se suman
;   0x6792..0x679a  (8 bytes)
DATA_a_que_casillas_de_la_ficha_se:
	defb 0dch,0d0h,0c4h,0d0h,0c5h,0d0h,0ddh,0d0h	; 6792  ........

; ----------------------------------------------------------------------
; DATOS la_ficha_del_otro: La ficha del otro
;   0x679a..0x679c  (2 bytes)
DATA_la_ficha_del_otro:
	defb 000h,000h	; 679a

; ----------------------------------------------------------------------
; DATOS los_generales_del_otro: Los generales del otro
;   0x679c..0x679e  (2 bytes)
DATA_los_generales_del_otro:
	defb 000h,000h	; 679c

; ----------------------------------------------------------------------
; DATOS el_otro_guardado: El otro, guardado
;   0x679e..0x67a0  (2 bytes)
DATA_el_otro_guardado:
	defb 000h,000h	; 679e

; ----------------------------------------------------------------------
; DATOS sus_generales_guardado: Sus generales, guardado
;   0x67a0..0x67a2  (2 bytes)
DATA_sus_generales_guardado:
	defb 000h,000h	; 67a0

; ----------------------------------------------------------------------
; DATOS en_que_sitio_de_la_lista_esta: En que sitio de la lista esta
;   0x67a2..0x67a3  (1 bytes)
DATA_en_que_sitio_de_la_lista_esta:
	defb 000h	; 67a2

; ----------------------------------------------------------------------
; DATOS que_general_es: Que general es
;   0x67a3..0x67a4  (1 bytes)
DATA_que_general_es:
	defb 000h	; 67a3

; ----------------------------------------------------------------------
; DATOS su_nombre: Su nombre
;   0x67a4..0x67a6  (2 bytes)
DATA_su_nombre:
	defb 000h,000h	; 67a4

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_descripcion: La orden que borra la descripcion
;   0x67a6..0x67b5  (15 bytes)
DATA_la_orden_que_borra_la_descripcion:
	defb 000h,000h,000h,000h,048h,000h,080h,000h,040h,000h,008h,000h,000h,000h,0c0h	; 67a6  ....H...@......

; ----------------------------------------------------------------------
; DATOS que_hace_cada_objeto: Que hace cada objeto
;   0x67b5..0x67c3  (14 bytes)
DATA_que_hace_cada_objeto:
	defb 07ch,060h,080h,060h,084h,060h,07ch,060h,0d2h,060h,02dh,062h,0d2h,060h	; 67b5  |`.`.`|`.`-b.`

; ----------------------------------------------------------------------
; DATOS que_objeto_es: Que objeto es
;   0x67c3..0x67c4  (1 bytes)
DATA_que_objeto_es:
	defb 000h	; 67c3

; ----------------------------------------------------------------------
; DATOS cual_se_ha_descrito: Cual se ha descrito
;   0x67c4..0x67c5  (1 bytes)
DATA_cual_se_ha_descrito:
	defb 000h	; 67c4

; ----------------------------------------------------------------------
; DATOS la_enfermedad_se_ha_curado: «La enfermedad se ha curado»
;   0x67c5..0x67da  (21 bytes)
DATA_la_enfermedad_se_ha_curado:
	defb 0edh,092h,09ch,0e0h,0e1h,0e9h,020h,0ebh,0deh,08eh,093h,097h,096h,0deh,020h,0e5h	; 67c5  ...... ....... .
	defb 095h,08fh,0e0h,021h,0ffh	; 67d5

; ======================================================================
; CODIGO 0x67da..0x688f  (181 bytes)
; ======================================================================


golpe_del_enemigo:
	ld a,001h		;67da
	ld (06891h),a		;67dc   ; a quien le toca pegar: 0 el jugador
	ld a,032h		;67df   ; texto 32: ¡[rival] ataca!
	call dice		;67e1   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;67e4   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06944h)		;67e7   ; los dados de su hechizo
	or a			;67ea
	jr z,el_ataque_del_enemigo		;67eb
	call 0c84eh		;67ed   ; un numero al azar de 0 a 255, en A
	and 03fh		;67f0   ; al azar, de 0 a 63
	ld b,a			;67f2
	ld a,(06948h)		;67f3   ; cada cuanto usa el hechizo
	srl a		;67f6
	cp b			;67f8
	jr c,el_ataque_del_enemigo		;67f9
	ld a,(06944h)		;67fb   ; los dados del hechizo; pero lo siguiente que hace es cargar otra cosa encima
el_ataque_del_enemigo:
	ld a,(06943h)		;67fe   ; siempre el ataque normal: el hechizo no llega a usarse nunca
	ld b,a			;6801
	and 0f0h		;6802   ; los dados, en los cuatro bits de arriba
	rrca			;6804
	rrca			;6805
	rrca			;6806
	rrca			;6807
	ld l,a			;6808
	ld (04695h),a		;6809   ; cuantos dados
	ld a,b			;680c
	and 00fh		;680d   ; y los puntos, en los de abajo
	ld e,a			;680f
	ld (068dah),a		;6810   ; los puntos fijos
	call escribe_los_dados		;6813   ; «nD+n =»
	ld a,(04695h)		;6816   ; cuantos dados
	call echa_y_suma		;6819   ; los dados, mas los puntos fijos
	ld hl,(0d0c5h)		;681c   ; su DF
	ld a,l			;681f
	ld (068cah),a		;6820   ; la DF que queda por quitar
	call numero_corto		;6823
	ld a,028h		;6826   ; texto 28: DF de [héroe] = [n]
	ld de,09048h		;6828
	call dice_en		;682b
	call 0c86fh		;682e   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;6831   ; las seis fichas de los dados, a cero
	xor a			;6834
	ld (068cbh),a		;6835   ; los hombres que ha quitado
	call quita_de_uno_en_uno		;6838   ; primero la DF y luego los hombres
	call 0c80fh		;683b   ; limpia el cuadro de texto
	ld a,(0d0c2h)		;683e   ; sus hombres
	or a			;6841   ; le quedan hombres
	jp nz,siguiente_golpe		;6842
	ld hl,0688fh		;6845   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 2,(hl)		;6848   ; ha perdido
	call 00f87h		;684a   ; calla
	ld a,008h		;684d   ; musica de un golpe malo
	call 0c872h		;684f   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;6852
	jp pierde_una_cualidad		;6855   ; al huir y al caer
derrota:
	xor a			;6858   ; los textos comunes
	call pon_los_textos		;6859
	ld bc,(0d0c1h)		;685c   ; que heroe es
	ld a,003h		;6860   ; cara de vencido
	call pinta_la_cara		;6862
	ld a,03eh		;6865   ; texto 3E: [héroe] cae sin haber cumplido su sueño.
	call dice		;6867   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e2h		;686a   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 1,(hl)		;686d   ; bits 0 y 1: ni retenido ni enfermo
	res 0,(hl)		;686f   ; aviso 0: retenido
	ld a,0c4h		;6871   ; sesenta cuadros
	call 0c839h		;6873   ; espera: A vale 256 menos los cuadros
	ld hl,(0d0e8h)		;6876   ; donde esta la ultima ciudad
	ld (0d0d9h),hl		;6879   ; en que casilla esta
	ld a,(0d0eah)		;687c   ; por donde llego a ella
	ld (0d0dbh),a		;687f   ; hacia donde va
	ld a,(0d0dch)		;6882   ; los hombres que puede llevar
	ld (0d0c2h),a		;6885   ; sus hombres
	ld a,(0d0ddh)		;6888   ; todos los hombres
	ld (0d0c3h),a		;688b   ; sus MP
	ret			;688e

; ----------------------------------------------------------------------
; DATOS como_va_el_combate_0_jefe_1: Como va el combate: 0 jefe, 1 sin DF, 2
;   perdido, 3 solo mirar, 6 el ultimo, 7 en combate
;   0x688f..0x6890  (1 bytes)
DATA_como_va_el_combate_0_jefe_1:
	defb 000h	; 688f

; ----------------------------------------------------------------------
; DATOS lo_que_quiere_hacer_el_ordenador: Lo que quiere hacer el ordenador
;   0x6890..0x6891  (1 bytes)
DATA_lo_que_quiere_hacer_el_ordenador:
	defb 000h	; 6890

; ----------------------------------------------------------------------
; DATOS a_quien_le_toca_pegar_0_el: A quien le toca pegar: 0 el jugador
;   0x6891..0x6892  (1 bytes)
DATA_a_quien_le_toca_pegar_0_el:
	defb 000h	; 6891

; ----------------------------------------------------------------------
; DATOS la_df_que_tenia: La DF que tenia
;   0x6892..0x6893  (1 bytes)
DATA_la_df_que_tenia:
	defb 000h	; 6892

; ----------------------------------------------------------------------
; DATOS que_hace_cada_orden_del_combate: Que hace cada orden del combate
;   0x6893..0x689b  (8 bytes)
DATA_que_hace_cada_orden_del_combate:
	defb 052h,058h,0adh,059h,0dfh,05fh,0adh,05bh	; 6893  RX.Y._.[

; ----------------------------------------------------------------------
; DATOS la_tactica_elegida: La tactica elegida
;   0x689b..0x689c  (1 bytes)
DATA_la_tactica_elegida:
	defb 000h	; 689b

; ----------------------------------------------------------------------
; DATOS los_mp_que_cuesta_cada_tactica: Los MP que cuesta cada tactica
;   0x689c..0x68a3  (7 bytes)
DATA_los_mp_que_cuesta_cada_tactica:
	defb 008h,00dh,014h,023h,028h,032h,00ch	; 689c

; ----------------------------------------------------------------------
; DATOS los_dados_que_tira_cada_tactica: Los dados que tira cada tactica
;   0x68a3..0x68aa  (7 bytes)
DATA_los_dados_que_tira_cada_tactica:
	defb 001h,002h,003h,004h,000h,005h,001h	; 68a3

; ----------------------------------------------------------------------
; DATOS la_tactica_del_mapa_elegida: La tactica del mapa elegida
;   0x68aa..0x68ab  (1 bytes)
DATA_la_tactica_del_mapa_elegida:
	defb 000h	; 68aa

; ----------------------------------------------------------------------
; DATOS los_mp_de_las_dos_tacticas_del: Los MP de las dos tacticas del mapa
;   0x68ab..0x68ad  (2 bytes)
DATA_los_mp_de_las_dos_tacticas_del:
	defb 00fh,028h	; 68ab

; ----------------------------------------------------------------------
; DATOS las_dos_tacticas_del_mapa: Las dos tacticas del mapa
;   0x68ad..0x68b9  (12 bytes)
DATA_las_dos_tacticas_del_mapa:
	defb 024h,09ch,08dh,098h,0e1h,0eeh,093h,020h,020h,020h,020h,020h	; 68ad  $......     

; ----------------------------------------------------------------------
; DATOS tactica_de_los_siete_astros: «Tactica de los Siete Astros»
;   0x68b9..0x68c2  (9 bytes)
DATA_tactica_de_los_siete_astros:
	defb 09ch,0e1h,09eh,092h,0e8h,0fdh,0eeh,093h,0ffh	; 68b9  .........

; ----------------------------------------------------------------------
; DATOS tactica_del_atajo: «Tactica del Atajo»
;   0x68c2..0x68c9  (7 bytes)
DATA_tactica_del_atajo:
	defb 09ch,08dh,098h,0e1h,0eeh,093h,0ffh	; 68c2

; ----------------------------------------------------------------------
; DATOS que_enemigo_es: Que enemigo es
;   0x68c9..0x68ca  (1 bytes)
DATA_que_enemigo_es:
	defb 000h	; 68c9

; ----------------------------------------------------------------------
; DATOS la_df_que_queda_por_quitar: La DF que queda por quitar
;   0x68ca..0x68cb  (1 bytes)
DATA_la_df_que_queda_por_quitar:
	defb 000h	; 68ca

; ----------------------------------------------------------------------
; DATOS los_hombres_que_ha_quitado: Los hombres que ha quitado
;   0x68cb..0x68cc  (1 bytes)
DATA_los_hombres_que_ha_quitado:
	defb 000h	; 68cb

; ----------------------------------------------------------------------
; DATOS hp: «HP:»
;   0x68cc..0x68d0  (4 bytes)
DATA_hp:
	defb 048h,050h,03ah,0ffh	; 68cc

; ----------------------------------------------------------------------
; DATOS mp: «MP:»
;   0x68d0..0x68d4  (4 bytes)
DATA_mp:
	defb 04dh,050h,03ah,0ffh	; 68d0

; ----------------------------------------------------------------------
; DATOS nd_n: «nD+n =»
;   0x68d4..0x68d7  (3 bytes)
DATA_nd_n:
	defb 020h,044h,02bh	; 68d4

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos_en_letras: Los puntos fijos, en letras
;   0x68d7..0x68da  (3 bytes)
DATA_los_puntos_fijos_en_letras:
	defb 020h,03dh,0ffh	; 68d7

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos: Los puntos fijos
;   0x68da..0x68db  (1 bytes)
DATA_los_puntos_fijos:
	defb 000h	; 68da

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha: La orden que pinta la flecha
;   0x68db..0x68df  (4 bytes)
DATA_la_orden_que_pinta_la_flecha:
	defb 020h,000h,0c0h,000h	; 68db

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_flecha: La columna de la flecha
;   0x68df..0x68e1  (2 bytes)
DATA_la_columna_de_la_flecha:
	defb 000h,000h	; 68df

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_flecha: La linea de la flecha
;   0x68e1..0x68e9  (8 bytes)
DATA_la_linea_de_la_flecha:
	defb 000h,000h,008h,000h,008h,000h,000h,000h	; 68e1  ........

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra: Si se pinta o se borra
;   0x68e9..0x68ea  (1 bytes)
DATA_si_se_pinta_o_se_borra:
	defb 0d0h	; 68e9

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_ventana_de: La orden que borra la ventana de la
;   derecha
;   0x68ea..0x68f9  (15 bytes)
DATA_la_orden_que_borra_la_ventana_de:
	defb 000h,000h,000h,000h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0c0h	; 68ea  ........8.p....

; ----------------------------------------------------------------------
; DATOS la_opcion_senalada: La opcion senalada
;   0x68f9..0x68fa  (1 bytes)
DATA_la_opcion_senalada:
	defb 000h	; 68f9

; ----------------------------------------------------------------------
; DATOS 1_se_ha_dejado_el_menu: 1: se ha dejado el menu
;   0x68fa..0x68fb  (1 bytes)
DATA_68FA:
	defb 000h	; 68fa

; ----------------------------------------------------------------------
; DATOS el_objeto_que_se_usa: El objeto que se usa
;   0x68fb..0x68fc  (1 bytes)
DATA_el_objeto_que_se_usa:
	defb 000h	; 68fb

; ----------------------------------------------------------------------
; DATOS las_opciones_del_menu: Las opciones del menu
;   0x68fc..0x68fe  (2 bytes)
DATA_las_opciones_del_menu:
	defb 000h,000h	; 68fc

; ----------------------------------------------------------------------
; DATOS donde_va_la_flecha_en_cada_opcion: Donde va la flecha en cada opcion
;   0x68fe..0x6900  (2 bytes)
DATA_donde_va_la_flecha_en_cada_opcion:
	defb 000h,000h	; 68fe

; ----------------------------------------------------------------------
; DATOS menu_del_combate: Menu del combate
;   0x6900..0x690a  (10 bytes)
DATA_menu_del_combate:
	defb 002h,003h,048h,080h,080h,080h,048h,090h,080h,090h	; 6900  ..H...H...

; ----------------------------------------------------------------------
; DATOS menu_de_las_tacticas: Menu de las tacticas
;   0x690a..0x690b  (1 bytes)
DATA_menu_de_las_tacticas:
	defb 002h	; 690a

; ----------------------------------------------------------------------
; DATOS cuantas_tacticas: Cuantas tacticas
;   0x690b..0x691a  (15 bytes)
DATA_cuantas_tacticas:
	defb 006h,048h,080h,0a0h,080h,048h,088h,0a0h,088h,048h,090h,0a0h,090h,048h,098h	; 690b  .H...H...H...H.

; ----------------------------------------------------------------------
; DATOS menu_de_los_objetos: Menu de los objetos
;   0x691a..0x692c  (18 bytes)
DATA_menu_de_los_objetos:
	defb 004h,007h,008h,080h,018h,080h,028h,080h,038h,080h,008h,090h,018h,090h,028h,090h	; 691a  ......(.8.....(.
	defb 038h,090h	; 692a

; ----------------------------------------------------------------------
; DATOS menu_de_los_generales: Menu de los generales
;   0x692c..0x692d  (1 bytes)
DATA_menu_de_los_generales:
	defb 001h	; 692c

; ----------------------------------------------------------------------
; DATOS cuantos_generales: Cuantos generales
;   0x692d..0x6938  (11 bytes)
DATA_cuantos_generales:
	defb 004h,050h,050h,050h,058h,050h,060h,050h,068h,050h,070h	; 692d  .PPPXP`PhPp

; ----------------------------------------------------------------------
; DATOS menu_de_ordenes: Menu de ordenes
;   0x6938..0x6942  (10 bytes)
DATA_menu_de_ordenes:
	defb 002h,003h,048h,080h,078h,080h,048h,090h,078h,090h	; 6938  ..H.x.H.x.

; ----------------------------------------------------------------------
; DATOS los_hombres_del_enemigo: Los hombres del enemigo
;   0x6942..0x6943  (1 bytes)
DATA_los_hombres_del_enemigo:
	defb 000h	; 6942

; ----------------------------------------------------------------------
; DATOS su_ataque_dados_y_puntos: Su ataque: dados y puntos
;   0x6943..0x6944  (1 bytes)
DATA_su_ataque_dados_y_puntos:
	defb 000h	; 6943

; ----------------------------------------------------------------------
; DATOS los_dados_de_su_hechizo: Los dados de su hechizo
;   0x6944..0x6945  (1 bytes)
DATA_los_dados_de_su_hechizo:
	defb 000h	; 6944

; ----------------------------------------------------------------------
; DATOS su_df: Su DF
;   0x6945..0x6946  (1 bytes)
DATA_su_df:
	defb 000h	; 6945

; ----------------------------------------------------------------------
; DATOS el_dinero_que_da: El dinero que da
;   0x6946..0x6948  (2 bytes)
DATA_el_dinero_que_da:
	defb 000h,000h	; 6946

; ----------------------------------------------------------------------
; DATOS cada_cuanto_usa_el_hechizo: Cada cuanto usa el hechizo
;   0x6948..0x6949  (1 bytes)
DATA_cada_cuanto_usa_el_hechizo:
	defb 000h	; 6948

; ----------------------------------------------------------------------
; DATOS aparece_n1: «Aparece n1»
;   0x6949..0x6955  (12 bytes)
DATA_aparece_n1:
	defb 06eh,031h,096h,0deh,020h,091h,0f7h,0fch,0fah,0e0h,021h,0ffh	; 6949  n1.. .....!.

; ----------------------------------------------------------------------
; DATOS el_dibujo_de_cada_enemigo_lamina_y: El dibujo de cada enemigo: lamina
;   y sitio
;   0x6955..0x6970  (27 bytes)
DATA_el_dibujo_de_cada_enemigo_lamina_y:
	defb 071h,074h,061h,066h,060h,062h,067h,063h,070h,065h,054h,053h,050h,055h,064h,051h	; 6955  qtaf`bgcpeTSPUdQ
	defb 056h,057h,072h,052h,080h,081h,082h,083h,084h,085h,073h	; 6965  VWrR......s

; ======================================================================
; CODIGO 0x6970..0x6a89  (281 bytes)
; ======================================================================


mueve_los_dados:
	ld a,001h		;6970
	ld (06a93h),a		;6972   ; 1: aun no ha sonado
	ld hl,0d200h		;6975   ; las fichas de los dados o de las estrellas
	ld a,006h		;6978   ; las seis fichas
	ld (06b0bh),a		;697a   ; cuantos quedan
L_697D:
	bit 0,(hl)		;697d   ; bit 0: rueda
	jr z,L_6993		;697f
	call mueve_un_dado		;6981
	ld hl,0d260h		;6984   ; el dado que se mueve
	ld de,(06a91h)		;6987   ; la ficha del dado que toca
	ld bc,00010h		;698b   ; dieciseis bytes de ficha
	ldir		;698e   ; 16 bytes
	ld hl,(06a91h)		;6990   ; la ficha del dado que toca
L_6993:
	ld de,00010h		;6993   ; la ficha siguiente
	add hl,de			;6996
	ex de,hl			;6997
	ld hl,06b0bh		;6998   ; cuantos quedan
	dec (hl)			;699b
	ex de,hl			;699c
	jr nz,L_697D		;699d
	ld a,001h		;699f
	ld (06b1fh),a		;69a1   ; 1: hay dados que pintar
	ret			;69a4
mueve_un_dado:
	ld (06a91h),hl		;69a5   ; la ficha del dado que toca
	ld de,0d260h		;69a8   ; el dado que se mueve
	ld bc,00010h		;69ab
	ldir		;69ae   ; 16 bytes
	call anda_de_lado		;69b0
	call cae		;69b3
	call cambia_de_cara		;69b6
	ld hl,0d266h		;69b9   ; su velocidad de lado
	ld a,(hl)			;69bc   ; sigue moviendose?
	inc hl			;69bd
	or (hl)			;69be
	ld c,a			;69bf
	inc hl			;69c0
	ld a,(hl)			;69c1
	inc hl			;69c2
	or (hl)			;69c3
	or c			;69c4
	jr nz,mira_el_suelo		;69c5
	ld a,002h		;69c7   ; 2: parado
	ld (0d260h),a		;69c9   ; el dado que se mueve
	call 0c84eh		;69cc   ; un numero al azar de 0 a 255, en A
	and 07fh		;69cf
L_69D1:
	sub 00ch		;69d1   ; una de las doce caras
	jr nc,L_69D1		;69d3
	add a,00ch		;69d5
	ld (0d261h),a		;69d7   ; la cara del dado
	ld hl,06a93h		;69da   ; 1: aun no ha sonado
	dec (hl)			;69dd
	ret nz			;69de
	ld (hl),001h		;69df
	ld a,01ah		;69e1   ; ruido del dado que bota
	jp 0c872h		;69e3   ; toca lo que diga A y, si es musica, la apunta
mira_el_suelo:
	ld a,(0d26ch)		;69e6   ; cuantos botes lleva
	bit 1,a		;69e9
	ret nz			;69eb
	ld a,(0d269h)		;69ec   ; si cae o sube
	bit 7,a		;69ef
	ret nz			;69f1
	ld a,(0d265h)		;69f2   ; su linea, el byte alto
	ld hl,0d26ah		;69f5   ; si aun no toca el suelo
	cp (hl)			;69f8
	ret c			;69f9
	ld a,01ah		;69fa   ; ruido del rebote
	call 0c872h		;69fc   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d26ch)		;69ff   ; cuantos botes lleva
	bit 0,a		;6a02
	jr nz,ya_no_bota		;6a04
	ld a,(0d26ah)		;6a06   ; la linea del suelo
	sub 020h		;6a09
	ld (0d26ah),a		;6a0b   ; la linea del suelo
	call 0c84eh		;6a0e   ; un numero al azar de 0 a 255, en A
	and 003h		;6a11
	ld de,06a89h		;6a13   ; con que fuerza, al azar
	call 0c866h		;6a16   ; HL = la entrada A de la lista de direcciones DE
	ld (0d268h),hl		;6a19   ; su velocidad hacia abajo
	ld a,001h		;6a1c
	ld (0d26ch),a		;6a1e   ; cuantos botes lleva
	ret			;6a21
ya_no_bota:
	ld a,002h		;6a22
	ld (0d26ch),a		;6a24   ; cuantos botes lleva
	ld hl,0fee0h		;6a27
	ld (0d268h),hl		;6a2a   ; su velocidad hacia abajo
	ret			;6a2d
cambia_el_signo:		; Nadie la llama
	dec hl			;6a2e   ; uno menos
	ld a,l			;6a2f
	cpl			;6a30   ; y del reves, los dos bytes
	ld l,a			;6a31
	ld a,h			;6a32
	cpl			;6a33
	ld h,a			;6a34
	ret			;6a35
anda_de_lado:
	ld de,(0d266h)		;6a36   ; su velocidad de lado
	ld a,e			;6a3a
	or d			;6a3b
	ret z			;6a3c
	ld hl,(0d262h)		;6a3d   ; la columna, mas la velocidad
	add hl,de			;6a40
	ld (0d262h),hl		;6a41   ; la columna del dado
	ld a,(0d26ch)		;6a44   ; cuantos botes lleva
	bit 1,a		;6a47
	ret z			;6a49
	ex de,hl			;6a4a
	ld de,00020h		;6a4b   ; pierde fuerza
	add hl,de			;6a4e
	jr c,L_6A55		;6a4f
L_6A51:
	ld (0d266h),hl		;6a51   ; su velocidad de lado
	ret			;6a54
L_6A55:
	ld hl,00000h		;6a55
	jr L_6A51		;6a58
cae:
	ld de,(0d268h)		;6a5a   ; su velocidad hacia abajo
	ld a,e			;6a5e
	or d			;6a5f
	ret z			;6a60
	ld hl,(0d264h)		;6a61   ; la columna, mas la velocidad
	add hl,de			;6a64
	ld (0d264h),hl		;6a65   ; la linea del dado
	ex de,hl			;6a68
	ld de,0002fh		;6a69   ; la gravedad
	ld a,(0d26ch)		;6a6c   ; cuantos botes lleva
	bit 1,a		;6a6f
	jr nz,L_6A78		;6a71
	add hl,de			;6a73   ; cada vez cae mas deprisa
L_6A74:
	ld (0d268h),hl		;6a74   ; su velocidad hacia abajo
	ret			;6a77
L_6A78:
	add hl,de			;6a78
	jr nc,L_6A74		;6a79
	ld hl,00000h		;6a7b
	jr L_6A74		;6a7e
cambia_de_cara:
	call 0c84eh		;6a80   ; un numero al azar de 0 a 255, en A
	and 00fh		;6a83
	ld (0d261h),a		;6a85   ; la cara del dado
	ret			;6a88

; ----------------------------------------------------------------------
; DATOS la_fuerza_del_rebote: La fuerza del rebote
;   0x6a89..0x6a91  (8 bytes)
DATA_la_fuerza_del_rebote:
	defb 080h,0fch,040h,0fch,000h,0fch,0c0h,0fbh	; 6a89  ..@.....

; ----------------------------------------------------------------------
; DATOS la_ficha_del_dado_que_toca: La ficha del dado que toca
;   0x6a91..0x6a93  (2 bytes)
DATA_la_ficha_del_dado_que_toca:
	defb 000h,000h	; 6a91

; ----------------------------------------------------------------------
; DATOS 1_aun_no_ha_sonado: 1: aun no ha sonado
;   0x6a93..0x6a94  (1 bytes)
DATA_6A93:
	defb 001h	; 6a93

; ======================================================================
; CODIGO 0x6a94..0x6b0b  (119 bytes)
; ======================================================================


pinta_los_dados:		; La llama la interrupcion
	xor a			;6a94
	ld (06b1fh),a		;6a95   ; 1: hay dados que pintar
	ld ix,0d200h		;6a98   ; las fichas de los dados o de las estrellas
	ld a,006h		;6a9c
	ld hl,06d97h		;6a9e   ; 1: son estrellas y no dados
	bit 0,(hl)		;6aa1
	jr z,L_6AA7		;6aa3
	ld a,010h		;6aa5
L_6AA7:
	ld (06b0bh),a		;6aa7   ; seis dados
	ld a,004h		;6aaa
	ld (0cf38h),a		;6aac   ; que mitad de la VRAM
	ld hl,0fa00h		;6aaf   ; la tabla de sprites
	call 0c827h		;6ab2   ; la tabla de sprites
mira_si_se_ve:
	ld a,(ix+000h)		;6ab5   ; 0 no hay, 1 en marcha, 2 parado
	or a			;6ab8
	jr nz,pinta_un_dado		;6ab9   ; hay algo que pintar
L_6ABB:
	ld de,00010h		;6abb   ; la ficha siguiente
	add ix,de		;6abe
	ld hl,06b0bh		;6ac0   ; cuantos quedan
	dec (hl)			;6ac3
	jr nz,mira_si_se_ve		;6ac4
	ld a,0d8h		;6ac6   ; D8: de aqui en adelante, nada
	di			;6ac8
	out (c),a		;6ac9
	ei			;6acb
	ret			;6acc
pinta_un_dado:
	ld a,(ix+001h)		;6acd   ; que dibujo ensena
	ld e,a			;6ad0
	ld d,000h		;6ad1
	ld hl,06b0dh		;6ad3   ; que dibujo lleva cada cara
	add hl,de			;6ad6
	ld e,(hl)			;6ad7
	ld a,(ix+005h)		;6ad8   ; la linea
	sub 008h		;6adb
	ld l,a			;6add
	di			;6ade   ; la linea
	out (c),a		;6adf
	ld a,(ix+003h)		;6ae1   ; la columna
	sub 008h		;6ae4
	ld h,a			;6ae6
	out (c),a		;6ae7
	ld a,e			;6ae9
	add a,a			;6aea
	add a,a			;6aeb
	ld e,a			;6aec   ; cuatro dibujos por sprite
	out (c),a		;6aed
	xor a			;6aef   ; el color va aparte
	out (c),a		;6af0
	ld a,(06d97h)		;6af2   ; 1: son estrellas y no dados
	or a			;6af5
	jp nz,L_6ABB		;6af6
	ld a,l			;6af9
	out (c),a		;6afa
	ld a,h			;6afc
	out (c),a		;6afd
	ld a,e			;6aff
	add a,004h		;6b00   ; otro sprite encima, para los puntos
	out (c),a		;6b02
	xor a			;6b04
	out (c),a		;6b05
	ei			;6b07
	jp L_6ABB		;6b08

; ----------------------------------------------------------------------
; DATOS cuantos_quedan: Cuantos quedan
;   0x6b0b..0x6b0c  (1 bytes)
DATA_cuantos_quedan:
	defb 000h	; 6b0b

; ----------------------------------------------------------------------
; DATOS cuantos_lleva: Cuantos lleva
;   0x6b0c..0x6b0d  (1 bytes)
DATA_cuantos_lleva:
	defb 000h	; 6b0c

; ----------------------------------------------------------------------
; DATOS el_dibujo_de_cada_cara_del_dado: El dibujo de cada cara del dado
;   0x6b0d..0x6b1f  (18 bytes)
DATA_el_dibujo_de_cada_cara_del_dado:
	defb 000h,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh	; 6b0d  ................
	defb 000h,001h	; 6b1d

; ----------------------------------------------------------------------
; DATOS 1_hay_dados_que_pintar: 1: hay dados que pintar
;   0x6b1f..0x6b20  (1 bytes)
DATA_6B1F:
	defb 000h	; 6b1f

; ======================================================================
; CODIGO 0x6b20..0x6d97  (631 bytes)
; ======================================================================


final:		; El dibujo, las estrellas y el texto, que va subiendo
	ld hl,06f1fh		;6b20   ; los colores de la partida
	call 0c82dh		;6b23   ; baja los colores de HL hasta el negro
	call 00f87h		;6b26   ; los chips que ha encontrado
	ld hl,06fd7h		;6b29   ; los dibujos de las estrellas, para los sprites
	ld de,0f000h		;6b2c
	ld bc,00040h		;6b2f
	call 0c815h		;6b32   ; igual, a la segunda mitad (10000 en adelante)
	ld de,07017h		;6b35   ; y sus colores
	ld b,004h		;6b38
	call colores_de_las_estrellas		;6b3a   ; prepara los colores de los sprites
	ld hl,06daah		;6b3d   ; la orden que borra la pantalla
	call 0c806h		;6b40   ; da al VDP la orden de 15 bytes de HL
	ld a,(0d0c1h)		;6b43   ; que heroe es
	ld de,06ddeh		;6b46   ; el dibujo del final de cada heroe
	call 0c866h		;6b49   ; HL = la entrada A de la lista de direcciones DE
	ld a,l			;6b4c
	ld c,h			;6b4d
	ld b,001h		;6b4e
	call pon_la_escena		;6b50
	ld a,001h		;6b53
	ld (0cf55h),a		;6b55   ; 1: sin animaciones (F2)
	call 0c85ah		;6b58   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,06d9bh		;6b5b   ; colores, poco a poco
	call 0c806h		;6b5e   ; da al VDP la orden de 15 bytes de HL
	ld a,001h		;6b61   ; dieciseis sprites en vez de seis
	ld (06d97h),a		;6b63   ; 1: son estrellas y no dados
	call prepara_las_estrellas		;6b66
	ld a,(0d0c1h)		;6b69   ; el texto 1F y siguientes
	add a,01fh		;6b6c
	ld de,(0a800h)		;6b6e   ; los textos: primero, la lista
	call 0c866h		;6b72   ; HL = la entrada A de la lista de direcciones DE
	call escribe_el_final		;6b75
	ld a,(0d0c1h)		;6b78   ; que heroe es
	ld e,a			;6b7b
	ld hl,06ddah		;6b7c   ; hasta donde sube cada texto
	call byte_de_la_tabla		;6b7f
	ld (06dd9h),a		;6b82   ; hasta donde sube este
	ld bc,(00007h)		;6b85   ; puerto de escritura del VDP
	inc c			;6b89
	di			;6b8a
	ld a,080h		;6b8b   ; registro 0: modo de pantalla
	out (c),a		;6b8d
	ld a,093h		;6b8f   ; registro 19: en que linea salta el aviso
	out (c),a		;6b91
	ei			;6b93
	call 0c86ch		;6b94   ; con acarreo si el que juega ahora lo lleva el ordenador
	ld a,00dh		;6b97   ; el final malo, si ha ganado el ordenador
	jr nc,L_6B9D		;6b99
	ld a,00ch		;6b9b   ; el final malo, si ha ganado el ordenador
L_6B9D:
	call 0c872h		;6b9d   ; toca lo que diga A y, si es musica, la apunta
	ld a,001h		;6ba0   ; que la interrupcion parta la pantalla
	ld (06d98h),a		;6ba2   ; 1: la interrupcion parte la pantalla
	ld hl,06f1fh		;6ba5   ; los colores de la partida
	call prepara_el_fundido		;6ba8   ; los colores, poco a poco
el_texto_sube:
	call espera_un_cuadro		;6bab
	call mueve_las_estrellas		;6bae   ; las estrellas
	ld a,(0cf4fh)		;6bb1   ; cambios que faltan del fundido
	or a			;6bb4   ; el fundido, si queda
	call nz,fundido_de_fondo		;6bb5   ; un paso del fundido, sin parar lo demas
	ld hl,(06d99h)		;6bb8   ; por donde sube el texto
	ld a,h			;6bbb
	ld hl,06dd9h		;6bbc   ; hasta donde sube este
	cp (hl)			;6bbf   ; ha llegado: se queda asi para siempre
	jr z,el_texto_sube		;6bc0   ; ha llegado: se queda asi para siempre
	ld hl,(06d99h)		;6bc2   ; por donde sube el texto
	ld de,0001ch		;6bc5   ; 28 (dec.): un punto cada nueve cuadros
	add hl,de			;6bc8
	ld (06d99h),hl		;6bc9   ; por donde sube el texto
	jp el_texto_sube		;6bcc
con_aviso_de_linea:		; Tampoco la llama nadie
	ld a,(0f3dfh)		;6bcf   ; copia del registro 0 del VDP
	and 0efh		;6bd2
	jr L_6BDD		;6bd4
sin_aviso_de_linea:
	ld a,(0f3dfh)		;6bd6   ; copia del registro 0 del VDP
	or 010h		;6bd9
	ld c,000h		;6bdb
L_6BDD:
	ld (0f3dfh),a		;6bdd   ; copia del registro 0 del VDP
	ld e,080h		;6be0
	di			;6be2
	ld bc,(00007h)		;6be3   ; puerto de escritura del VDP
	inc c			;6be7
	out (c),a		;6be8
	out (c),e		;6bea
	ei			;6bec
	ret			;6bed
escribe_el_final:		; Como la biblioteca, pero sin cuadro: a una pagina que no se ve
	ld (0cf7fh),hl		;6bee   ; por donde va el texto
	xor a			;6bf1
	ld (0cf89h),a		;6bf2   ; la columna donde va
	inc a			;6bf5   ; la segunda pagina
	ld (0cf8ch),a		;6bf6   ; en que pagina
	ld a,0c8h		;6bf9   ; empieza en la linea 200
	ld (0cf8bh),a		;6bfb   ; la linea donde va
L_6BFE:
	ld hl,(0cf7fh)		;6bfe   ; por donde va el texto
	ld a,(hl)			;6c01
	cp 0ffh		;6c02
	ret z			;6c04
	ld b,a			;6c05
	inc hl			;6c06
	ld (0cf7fh),hl		;6c07   ; por donde va el texto
	cp 040h		;6c0a   ; @: linea nueva
	jp z,linea_del_final		;6c0c
	sub 020h		;6c0f
	cp 060h		;6c11
	jr c,L_6C17		;6c13
	sub 020h		;6c15   ; las japonesas, 20 mas abajo
L_6C17:
	ld c,a			;6c17
	and 01fh		;6c18
	rlca			;6c1a
	rlca			;6c1b
	rlca			;6c1c
	ld (0cf85h),a		;6c1d   ; la orden que pinta una letra: su columna en la lamina
	ld a,c			;6c20
	and 0e0h		;6c21   ; y la fila
	rrca			;6c23
	rrca			;6c24
	add a,0c0h		;6c25
	ld (0cf87h),a		;6c27   ; su linea en la lamina
	ld a,b			;6c2a
	cp 0deh		;6c2b
	jr z,dakuten_del_final		;6c2d
	cp 0dfh		;6c2f
	jr nz,L_6C43		;6c31
dakuten_del_final:
	ld a,(0cf83h)		;6c33   ; la columna de la letra anterior
	ld (0cf89h),a		;6c36   ; la columna donde va
	ld a,(0cf84h)		;6c39   ; la linea de la letra anterior
	ld (0cf8bh),a		;6c3c   ; la linea donde va
	ld a,098h		;6c3f
	jr L_6C45		;6c41
L_6C43:
	ld a,0d0h		;6c43
L_6C45:
	ld (0cf93h),a		;6c45   ; D0: copia por bytes; 98: sin tapar
	ld hl,0cf85h		;6c48   ; la orden que pinta una letra: su columna en la lamina
	call 0c806h		;6c4b   ; da al VDP la orden de 15 bytes de HL
	ld a,(0cf8bh)		;6c4e   ; la linea donde va
	ld (0cf84h),a		;6c51   ; la linea de la letra anterior
	ld a,(0cf89h)		;6c54   ; la columna donde va
	ld (0cf83h),a		;6c57   ; la columna de la letra anterior
	add a,008h		;6c5a
	ld (0cf89h),a		;6c5c   ; la columna donde va
	jp L_6BFE		;6c5f
linea_del_final:
	ld hl,0cf89h		;6c62   ; la columna donde va
	ld (hl),000h		;6c65
	inc hl			;6c67
	inc hl			;6c68
	ld a,(hl)			;6c69
	add a,008h		;6c6a
	ld (hl),a			;6c6c
	jp L_6BFE		;6c6d
mueve_las_estrellas:		; Quince van de derecha a izquierda; la ultima ficha es una estrella fugaz
	ld ix,0d200h		;6c70   ; las fichas de los dados o de las estrellas
	ld a,00fh		;6c74
	ld (06b0bh),a		;6c76   ; cuantos quedan
mira_una_estrella:
	ld a,(ix+000h)		;6c79   ; 0 no hay, 1 en marcha, 2 parado
	or a			;6c7c
	jr z,L_6C82		;6c7d
	call anda_una_estrella		;6c7f
L_6C82:
	ld de,00010h		;6c82
	add ix,de		;6c85
	ld hl,06b0bh		;6c87   ; cuantos quedan
	dec (hl)			;6c8a
	jp nz,mira_una_estrella		;6c8b
estrella_fugaz:		; Aqui se llega con la ficha 16
	bit 1,(ix+000h)		;6c8e   ; bit 1: ya cayendo
	jr nz,cruza_el_cielo		;6c92
	ld l,(ix+00bh)		;6c94   ; lo que falta para salir
	ld h,(ix+00ch)		;6c97   ; la cuenta larga
	dec hl			;6c9a
	ld (ix+00bh),l		;6c9b   ; cuadros hasta el cambio
	ld (ix+00ch),h		;6c9e   ; la cuenta larga
	ld a,l			;6ca1
	or h			;6ca2
	jr nz,a_pintar		;6ca3
	ld (ix+000h),002h		;6ca5   ; sale por arriba a la derecha
	ld (ix+003h),0f8h		;6ca9   ; la columna
	ld (ix+005h),008h		;6cad   ; la linea
	ld hl,0ff00h		;6cb1   ; velocidad de lado
	ld (ix+006h),l		;6cb4   ; la velocidad de lado
	ld (ix+007h),h		;6cb7   ; la velocidad de lado, el byte alto
	ld hl,00078h		;6cba   ; velocidad hacia abajo
	ld (ix+008h),l		;6cbd   ; la velocidad hacia abajo
	ld (ix+009h),h		;6cc0   ; la velocidad hacia abajo, el byte alto
	jr a_pintar		;6cc3
cruza_el_cielo:
	call anda_una_estrella		;6cc5
	ld l,(ix+004h)		;6cc8   ; la linea, con su fraccion
	ld h,(ix+005h)		;6ccb   ; la linea
	ld e,(ix+008h)		;6cce   ; la velocidad hacia abajo
	ld d,(ix+009h)		;6cd1   ; la velocidad hacia abajo, el byte alto
	add hl,de			;6cd4
	ld (ix+004h),l		;6cd5   ; se ha movido
	ld (ix+005h),h		;6cd8   ; la linea
	ld a,h			;6cdb   ; al llegar abajo
	cp 078h		;6cdc
	jr c,a_pintar		;6cde
	ld hl,001e0h		;6ce0   ; 480 cuadros hasta el siguiente
	ld (ix+00bh),l		;6ce3   ; cuadros hasta el cambio
	ld (ix+00ch),h		;6ce6   ; la cuenta larga
	ld (ix+005h),0f0h		;6ce9   ; la linea
	ld (ix+000h),001h		;6ced   ; 0 no hay, 1 en marcha, 2 parado
a_pintar:
	ld a,001h		;6cf1   ; que la interrupcion las pinte
	ld (06b1fh),a		;6cf3   ; 1: hay dados que pintar
	ret			;6cf6
anda_una_estrella:
	ld l,(ix+002h)		;6cf7   ; la columna, con su fraccion
	ld h,(ix+003h)		;6cfa   ; la columna
	ld e,(ix+006h)		;6cfd   ; la velocidad de lado
	ld d,(ix+007h)		;6d00   ; la velocidad de lado, el byte alto
	add hl,de			;6d03
	ld (ix+002h),l		;6d04   ; se ha movido
	ld (ix+003h),h		;6d07   ; la columna
	ld a,h			;6d0a
	cp 004h		;6d0b   ; al salir por la izquierda
	jr nc,deja_la_estrella		;6d0d
	call 0c84eh		;6d0f   ; un numero al azar de 0 a 255, en A
	and 00fh		;6d12
	ld de,06db9h		;6d14   ; otra velocidad, al azar entre dieciseis
	call 0c866h		;6d17   ; HL = la entrada A de la lista de direcciones DE
	ld (ix+006h),l		;6d1a   ; la velocidad de lado
	ld (ix+007h),h		;6d1d   ; la velocidad de lado, el byte alto
	ld hl,0f800h		;6d20   ; y vuelve a entrar por la derecha
deja_la_estrella:
	ld (ix+003h),h		;6d23   ; la columna
	ld (ix+002h),l		;6d26   ; la columna, la fraccion
	ld a,(ix+005h)		;6d29   ; detras del dibujo no se ve
	cp 008h		;6d2c
	jr c,fuera_del_dibujo		;6d2e
	cp 080h		;6d30   ; el dibujo va de la linea 8 a la 128
	jr nc,fuera_del_dibujo		;6d32
	ld a,h			;6d34
	cp 040h		;6d35   ; y de la columna 64
	jr c,fuera_del_dibujo		;6d37
	cp 0b2h		;6d39   ; a la 178
	jr nc,fuera_del_dibujo		;6d3b
	ld (ix+001h),011h		;6d3d   ; que dibujo ensena
	ret			;6d41
fuera_del_dibujo:
	ld (ix+001h),010h		;6d42   ; que dibujo ensena
	ret			;6d46
prepara_las_estrellas:
	ld hl,0d200h		;6d47   ; las dieciseis fichas, a cero
	ld de,0d201h		;6d4a
	ld bc,000ffh		;6d4d
	ld (hl),000h		;6d50
	ldir		;6d52
	ld hl,0d200h		;6d54   ; las fichas de los dados o de las estrellas
	ld (045eeh),hl		;6d57   ; por que sprite va
	ld b,010h		;6d5a
L_6D5C:
	push bc			;6d5c
	ld a,b			;6d5d   ; linea de ocho en ocho
	rlca			;6d5e
	rlca			;6d5f
	rlca			;6d60
	ld (06f17h),a		;6d61   ; su linea
	call 0c84eh		;6d64   ; columna al azar
	and 01fh		;6d67   ; la columna, de ocho en ocho
	rlca			;6d69
	rlca			;6d6a
	rlca			;6d6b
	ld (06f15h),a		;6d6c   ; su columna
	call 0c84eh		;6d6f   ; y velocidad al azar
	and 00fh		;6d72
	ld de,06db9h		;6d74   ; las dieciseis velocidades de una estrella
	call 0c866h		;6d77   ; HL = la entrada A de la lista de direcciones DE
	ld (06f18h),hl		;6d7a   ; su velocidad
	ld hl,06f12h		;6d7d   ; la ficha de una estrella, al empezar
	ld de,(045eeh)		;6d80   ; por que sprite va
	ld bc,00010h		;6d84   ; dieciseis bytes de ficha
	ldir		;6d87   ; 16 bytes
	ld hl,(045eeh)		;6d89   ; por que sprite va
	ld de,00010h		;6d8c   ; la ficha siguiente
	add hl,de			;6d8f
	ld (045eeh),hl		;6d90   ; por que sprite va
	pop bc			;6d93
	djnz L_6D5C		;6d94
	ret			;6d96

; ----------------------------------------------------------------------
; DATOS 1_son_estrellas_y_no_dados: 1: son estrellas y no dados
;   0x6d97..0x6d98  (1 bytes)
DATA_6D97:
	defb 000h	; 6d97

; ----------------------------------------------------------------------
; DATOS 1_la_interrupcion_parte_la_pantalla: 1: la interrupcion parte la
;   pantalla
;   0x6d98..0x6d99  (1 bytes)
DATA_6D98:
	defb 000h	; 6d98

; ----------------------------------------------------------------------
; DATOS por_donde_sube_el_texto: Por donde sube el texto
;   0x6d99..0x6d9a  (1 bytes)
DATA_por_donde_sube_el_texto:
	defb 000h	; 6d99

; ----------------------------------------------------------------------
; DATOS la_linea_del_texto: La linea del texto
;   0x6d9a..0x6d9b  (1 bytes)
DATA_la_linea_del_texto:
	defb 000h	; 6d9a

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_el_dibujo_del: La orden que coloca el dibujo del
;   final
;   0x6d9b..0x6daa  (15 bytes)
DATA_la_orden_que_coloca_el_dibujo_del:
	defb 000h,000h,000h,000h,000h,000h,000h,001h,000h,001h,000h,001h,000h,000h,0c0h	; 6d9b  ...............

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_pantalla: La orden que borra la pantalla
;   0x6daa..0x6db9  (15 bytes)
DATA_la_orden_que_borra_la_pantalla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,0c0h,000h,000h,000h,0c0h	; 6daa  ...............

; ----------------------------------------------------------------------
; DATOS las_dieciseis_velocidades_de_una_estre: Las dieciseis velocidades de
;   una estrella
;   0x6db9..0x6dd9  (32 bytes)
DATA_las_dieciseis_velocidades_de_una_estre:
	defb 040h,0ffh,030h,0ffh,020h,0ffh,010h,0ffh,000h,0ffh,0f0h,0feh,0e0h,0feh,0d0h,0feh	; 6db9  @.0. ...........
	defb 0c0h,0feh,0b0h,0feh,0a0h,0feh,090h,0feh,080h,0feh,070h,0feh,060h,0feh,050h,0feh	; 6dc9  ..........p.`.P.

; ----------------------------------------------------------------------
; DATOS hasta_donde_sube_este: Hasta donde sube este
;   0x6dd9..0x6dda  (1 bytes)
DATA_hasta_donde_sube_este:
	defb 000h	; 6dd9

; ----------------------------------------------------------------------
; DATOS hasta_donde_sube_cada_texto: Hasta donde sube cada texto
;   0x6dda..0x6dde  (4 bytes)
DATA_hasta_donde_sube_cada_texto:
	defb 0c8h,0d0h,0c8h,0c8h	; 6dda

; ----------------------------------------------------------------------
; DATOS el_dibujo_del_final_de_cada_heroe: El dibujo del final de cada heroe
;   0x6dde..0x6de6  (8 bytes)
DATA_el_dibujo_del_final_de_cada_heroe:
	defb 00eh,000h,00eh,001h,00fh,000h,00fh,001h	; 6dde  ........

; ======================================================================
; CODIGO 0x6de6..0x6eaf  (201 bytes)
; ======================================================================


prepara_el_fundido:		; Nadie la llama en este disco: es de los finales de los otros dos
	ld de,0d690h		;6de6   ; los colores a los que se va
	ld bc,00020h		;6de9   ; 32 bytes de colores
	ldir		;6dec   ; 32 bytes
	ld a,001h		;6dee   ; primero, el verde
	ld (0cf4eh),a		;6df0   ; primero, el verde
	ld a,015h		;6df3   ; 21 cambios
	ld (0cf4fh),a		;6df5   ; cambios que faltan del fundido
	ld a,004h		;6df8   ; cada cuatro cuadros
	ld (0cf50h),a		;6dfa   ; cuadros hasta el cambio siguiente
	ret			;6dfd
fundido_de_fondo:		; Un paso del fundido, sin parar lo demas. Aqui no la llama nadie
	ld hl,0cf4dh		;6dfe   ; 1: hay colores que pasar al VDP
espera_al_vdp:
	ld a,(hl)			;6e01
	or a			;6e02   ; los colores anteriores aun no estan puestos
	jr nz,espera_al_vdp		;6e03
	ld hl,0cf50h		;6e05   ; aun no toca
	dec (hl)			;6e08   ; aun no toca
	ret nz			;6e09
	ld a,(06eafh)		;6e0a   ; cada cuantos cuadros cambia
	ld (hl),a			;6e0d
	ld hl,0cf4fh		;6e0e   ; cambios que faltan del fundido
	dec (hl)			;6e11
	ld hl,0d670h		;6e12   ; los colores que se estan viendo
	ld de,0d690h		;6e15   ; los colores a los que se va
	ld a,(0cf4eh)		;6e18   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	bit 0,a		;6e1b   ; bit 0: el verde
	jp nz,el_verde		;6e1d
	bit 1,a		;6e20   ; bit 1: el rojo
	jp nz,el_rojo		;6e22
	bit 2,a		;6e25   ; bit 2: el azul
	jp nz,el_azul		;6e27
	ret			;6e2a
el_verde:
	inc hl			;6e2b
	inc de			;6e2c
	exx			;6e2d
	ld b,010h		;6e2e
un_verde:
	exx			;6e30
	ld a,(de)			;6e31   ; el que tiene que haber
	and 00fh		;6e32
	ld c,a			;6e34
	ld a,(hl)			;6e35   ; y el que hay
	and 00fh		;6e36
	cp c			;6e38
	jr z,L_6E42		;6e39
	jr c,L_6E40		;6e3b
	dec a			;6e3d
	jr guarda_el_verde		;6e3e
L_6E40:
	inc a			;6e40
guarda_el_verde:
	ld (hl),a			;6e41
L_6E42:
	inc hl			;6e42
	inc hl			;6e43
	inc de			;6e44
	inc de			;6e45
	exx			;6e46
	djnz un_verde		;6e47
	exx			;6e49
	ld a,002h		;6e4a
	ld (0cf4eh),a		;6e4c   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;6e4f
	ld (0cf4dh),a		;6e51   ; 1: hay colores que pasar al VDP
	ret			;6e54
el_rojo:
	exx			;6e55
	ld b,010h		;6e56
un_rojo:
	exx			;6e58
	ld a,(de)			;6e59   ; el que tiene que haber
	and 0f0h		;6e5a
	ld c,a			;6e5c
	ld a,(hl)			;6e5d   ; y el que hay
	and 0f0h		;6e5e
	cp c			;6e60
	jr z,L_6E71		;6e61
	jr c,L_6E69		;6e63
	sub 010h		;6e65
	jr guarda_el_rojo		;6e67
L_6E69:
	add a,010h		;6e69
guarda_el_rojo:
	ld c,a			;6e6b
	ld a,(hl)			;6e6c
	and 00fh		;6e6d
	or c			;6e6f
	ld (hl),a			;6e70
L_6E71:
	inc hl			;6e71
	inc hl			;6e72
	inc de			;6e73
	inc de			;6e74
	exx			;6e75
	djnz un_rojo		;6e76
	exx			;6e78
	ld a,004h		;6e79
	ld (0cf4eh),a		;6e7b   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;6e7e
	ld (0cf4dh),a		;6e80   ; 1: hay colores que pasar al VDP
	ret			;6e83
el_azul:
	exx			;6e84
	ld b,010h		;6e85
un_azul:
	exx			;6e87
	ld a,(de)			;6e88   ; el que tiene que haber
	and 00fh		;6e89
	ld c,a			;6e8b
	ld a,(hl)			;6e8c   ; y el que hay
	and 00fh		;6e8d
	cp c			;6e8f
	jr z,L_6E9E		;6e90
	jr c,L_6E97		;6e92
	dec a			;6e94
	jr guarda_el_azul		;6e95
L_6E97:
	inc a			;6e97
guarda_el_azul:
	ld c,a			;6e98
	ld a,(hl)			;6e99
	and 0f0h		;6e9a
	or c			;6e9c
	ld (hl),a			;6e9d
L_6E9E:
	inc hl			;6e9e
	inc hl			;6e9f
	inc de			;6ea0
	inc de			;6ea1
	exx			;6ea2
	djnz un_azul		;6ea3
	exx			;6ea5
	ld a,001h		;6ea6
	ld (0cf4eh),a		;6ea8   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld (0cf4dh),a		;6eab   ; 1: hay colores que pasar al VDP
	ret			;6eae

; ----------------------------------------------------------------------
; DATOS cada_cuantos_cuadros_cambia: Cada cuantos cuadros cambia
;   0x6eaf..0x6eb0  (1 bytes)
DATA_cada_cuantos_cuadros_cambia:
	defb 004h	; 6eaf

; ----------------------------------------------------------------------
; DATOS las_fichas_de_los_cuatro: Las fichas de los cuatro
;   0x6eb0..0x6eb8  (8 bytes)
DATA_las_fichas_de_los_cuatro:
	defb 000h,0d0h,030h,0d0h,060h,0d0h,090h,0d0h	; 6eb0  ..0.`...

; ----------------------------------------------------------------------
; DATOS guardas: «Guardas?»
;   0x6eb8..0x6ec3  (11 bytes)
DATA_guardas:
	defb 053h,041h,056h,045h,09ch,0efh,09dh,096h,03fh,02ah,0ffh	; 6eb8  SAVE....?*.

; ----------------------------------------------------------------------
; DATOS quita_la_proteccion: «Quita la proteccion»
;   0x6ec3..0x6ee7  (36 bytes)
DATA_quita_la_proteccion:
	defb 0d7h,0b2h,0c4h,0cch,0dfh,0dbh,0c3h,0b8h,0c4h,086h,020h,0eah,09dh,0deh,09ch,0e3h	; 6ec3  .......... .....
	defb 040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h,0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh	; 6ed3  @........ ......
	defb 09bh,092h,0a1h,0ffh	; 6ee3

; ----------------------------------------------------------------------
; DATOS mete_el_disco: «Mete el disco»
;   0x6ee7..0x6f05  (30 bytes)
DATA_mete_el_disco:
	defb 044h,049h,053h,04bh,032h,086h,020h,092h,0fah,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh	; 6ee7  DISK2. ...@.....
	defb 0b7h,0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh	; 6ef7  ... ..........

; ----------------------------------------------------------------------
; DATOS la_ficha_de_un_dado_al_salir: La ficha de un dado, al salir
;   0x6f05..0x6f07  (2 bytes)
DATA_la_ficha_de_un_dado_al_salir:
	defb 001h,000h	; 6f05

; ----------------------------------------------------------------------
; DATOS un_dado_que_sale: Un dado que sale
;   0x6f07..0x6f0b  (4 bytes)
DATA_un_dado_que_sale:
	defb 000h,0e8h,000h,0a0h	; 6f07

; ----------------------------------------------------------------------
; DATOS su_velocidad_de_lado: Su velocidad de lado
;   0x6f0b..0x6f0d  (2 bytes)
DATA_su_velocidad_de_lado:
	defb 020h,0feh	; 6f0b

; ----------------------------------------------------------------------
; DATOS su_velocidad_hacia_abajo: Su velocidad hacia abajo
;   0x6f0d..0x6f0f  (2 bytes)
DATA_su_velocidad_hacia_abajo:
	defb 000h,0fah	; 6f0d

; ----------------------------------------------------------------------
; DATOS su_suelo: Su suelo
;   0x6f0f..0x6f12  (3 bytes)
DATA_su_suelo:
	defb 088h,002h,000h	; 6f0f

; ----------------------------------------------------------------------
; DATOS la_ficha_de_una_estrella_al_empezar: La ficha de una estrella, al
;   empezar
;   0x6f12..0x6f15  (3 bytes)
DATA_la_ficha_de_una_estrella_al_empezar:
	defb 001h,010h,000h	; 6f12

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x6f15..0x6f17  (2 bytes)
DATA_su_columna:
	defb 0f8h,000h	; 6f15

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x6f17..0x6f18  (1 bytes)
DATA_su_linea:
	defb 000h	; 6f17

; ----------------------------------------------------------------------
; DATOS su_velocidad: Su velocidad
;   0x6f18..0x6f1f  (7 bytes)
DATA_su_velocidad:
	defb 000h,000h,000h,000h,000h,03ch,000h	; 6f18

; ----------------------------------------------------------------------
; DATOS los_colores_de_la_partida: Los colores de la partida
;   0x6f1f..0x6f4f  (48 bytes)
DATA_los_colores_de_la_partida:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h,070h,005h	; 6f1f  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 6f2f  q.p. .Q.r.3.U.w.
	defb 000h,000h,010h,000h,020h,001h,031h,002h,042h,003h,053h,004h,064h,005h,075h,006h	; 6f3f  .... .1.B.S.d.u.

; ----------------------------------------------------------------------
; DATOS todo_negro: Todo negro
;   0x6f4f..0x6f7e  (47 bytes)
DATA_todo_negro:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f4f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f5f  ................
	defb 000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h,000h,000h,000h,0c0h	; 6f6f  ....H..... ....

; ----------------------------------------------------------------------
; DATOS la_columna_del_enemigo_en_la_lamina: La columna del enemigo en la
;   lamina
;   0x6f7e..0x6f8d  (15 bytes)
DATA_la_columna_del_enemigo_en_la_lamina:
	defb 000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h,000h,000h,0d0h	; 6f7e  ........8.X....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_muneco: La orden que pinta el muneco
;   0x6f8d..0x6f8f  (2 bytes)
DATA_la_orden_que_pinta_el_muneco:
	defb 0e0h,000h	; 6f8d

; ----------------------------------------------------------------------
; DATOS que_heroe: Que heroe
;   0x6f8f..0x6f91  (2 bytes)
DATA_que_heroe:
	defb 000h,003h	; 6f8f

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va: La columna donde va
;   0x6f91..0x6f93  (2 bytes)
DATA_la_columna_donde_va:
	defb 0c0h,000h	; 6f91

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va: La linea donde va
;   0x6f93..0x6f9c  (9 bytes)
DATA_la_linea_donde_va:
	defb 030h,002h,010h,000h,010h,000h,000h,000h,098h	; 6f93  0........

; ----------------------------------------------------------------------
; DATOS la_orden_que_ensena_la_ventana: La orden que ensena la ventana
;   0x6f9c..0x6fab  (15 bytes)
DATA_la_orden_que_ensena_la_ventana:
	defb 090h,000h,000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h,0d0h	; 6f9c  ....H...p.p....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_muneco_de: La orden que pinta el muneco de otro
;   0x6fab..0x6fba  (15 bytes)
DATA_la_orden_que_pinta_el_muneco_de:
	defb 0e0h,000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h	; 6fab  ......0........

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_heroes: Los nombres de los heroes
;   0x6fba..0x6fd7  (29 bytes)
DATA_los_nombres_de_los_heroes:
	defb 0c2h,06fh,0c8h,06fh,0cdh,06fh,0d2h,06fh,0f8h,08dh,093h,0ebh,0deh,0ffh,09fh,093h	; 6fba  .o.o.o.o........
	defb 09fh,093h,0ffh,09fh,0fdh,099h,0fdh,0ffh,0e1h,08eh,093h,0fbh,0ffh	; 6fca  .............

; ----------------------------------------------------------------------
; DATOS los_dibujos_de_las_estrellas: Los dibujos de las estrellas
;   0x6fd7..0x7017  (64 bytes)
DATA_los_dibujos_de_las_estrellas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fd7  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6fe7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6ff7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7007  ................

; ----------------------------------------------------------------------
; DATOS los_colores_de_las_estrellas: Los colores de las estrellas
;   0x7017..0x7057  (64 bytes)
DATA_los_colores_de_las_estrellas:
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 7017  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 7027  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; 7037  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 7047  ................

; ======================================================================
; CODIGO 0x7057..0x70ea  (147 bytes)
; ======================================================================


que_chips_hay:		; Deja en A que chips tiene: bit 7 MSX-MUSIC, bit 5 MSX-AUDIO
	push af			;7057
	call busca_el_msx_audio		;7058
	jr c,sin_audio		;705b
	pop af			;705d   ; bits 7 y 5
	or 0a0h		;705e
	ret			;7060
sin_audio:
	call busca_el_fm		;7061   ; con acarreo si no hay
	jr c,sin_nada		;7064
	pop af			;7066
	or 080h		;7067   ; bit 7
	ret			;7069
sin_nada:
	pop af			;706a
	sub a			;706b
	ret			;706c
busca_el_fm:		; Con acarreo si no hay
	ld ix,070eah		;706d   ; el letrero que hay que buscar
	ld hl,04018h		;7071
	ld b,008h		;7074
	call recorre_las_ranuras		;7076
	scf			;7079
	ccf			;707a
	ei			;707b
	ret z			;707c
	ld ix,070eeh		;707d   ; el letrero que hay que buscar: «OPLL»
	ld hl,0401ch		;7081
	ld b,004h		;7084
	call recorre_las_ranuras		;7086
	scf			;7089
	ei			;708a
	ret nz			;708b
	ld hl,07ff6h		;708c   ; el cartucho hay que encenderlo
	ld e,001h		;708f
	call 00014h		;7091   ; BIOS WRSLT - Writes a value to an address in another slot
	or 0ffh		;7094
	ei			;7096
	ret			;7097
recorre_las_ranuras:
	ld de,0fcc1h		;7098   ; que ranuras estan partidas
	ld c,000h		;709b
mira_una_ranura:
	ld a,(de)			;709d
	and a			;709e   ; bit 7: tiene subranuras
	jp m,con_subranuras		;709f
	ld a,c			;70a2
	call compara_el_letrero		;70a3
	ret z			;70a6
	jr siguiente_ranura		;70a7
con_subranuras:
	ld a,c			;70a9   ; la primera subranura
	or 080h		;70aa
	call compara_el_letrero		;70ac   ; bit 7: es una ranura partida
	ret z			;70af   ; ahi estaba
	ld a,c			;70b0   ; la segunda
	or 084h		;70b1
	call compara_el_letrero		;70b3
	ret z			;70b6
	ld a,c			;70b7   ; la tercera
	or 088h		;70b8
	call compara_el_letrero		;70ba
	ret z			;70bd
	ld a,c			;70be   ; la cuarta
	or 08ch		;70bf
	call compara_el_letrero		;70c1
	ret z			;70c4
siguiente_ranura:
	inc de			;70c5   ; la ranura siguiente
	inc c			;70c6
	ld a,c			;70c7
	cp 004h		;70c8   ; solo hay cuatro
	jr nz,mira_una_ranura		;70ca
	and a			;70cc   ; sin acarreo: no esta
	ret			;70cd
compara_el_letrero:
	push bc			;70ce
	push de			;70cf
	push hl			;70d0
	push ix		;70d1
compara_un_byte:
	ld c,a			;70d3
	push bc			;70d4
	call 0000ch		;70d5   ; BIOS RDSLT - Reads the value of an address in another slot | lee un byte de otra ranura
	pop bc			;70d8
	cp (ix+000h)		;70d9   ; 0 no hay, 1 en marcha, 2 parado
	jr nz,L_70E4		;70dc
	inc hl			;70de
	inc ix		;70df
	ld a,c			;70e1
	djnz compara_un_byte		;70e2
L_70E4:
	pop ix		;70e4
	pop hl			;70e6
	pop de			;70e7
	pop bc			;70e8
	ret			;70e9

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar: El letrero que hay que buscar
;   0x70ea..0x70ee  (4 bytes)
DATA_el_letrero_que_hay_que_buscar:
	defb 041h,050h,052h,04ch	; 70ea

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar_opll: El letrero que hay que buscar:
;   «OPLL»
;   0x70ee..0x70f2  (4 bytes)
DATA_el_letrero_que_hay_que_buscar_opll:
	defb 04fh,050h,04ch,04ch	; 70ee

; ======================================================================
; CODIGO 0x70f2..0x715e  (108 bytes)
; ======================================================================


busca_el_msx_audio:		; Por la BIOS ampliada. Con acarreo si no hay
	ld a,(0fb20h)		;70f2   ; bit 0: hay BIOS ampliada
	and 001h		;70f5
	scf			;70f7
	ret z			;70f8
	ld hl,(0fd9ah)		;70f9   ; los dos ganchos, guardados
	ld a,(0fd9fh)		;70fc   ; gancho del cuadro
	ld h,a			;70ff
	ld a,0c9h		;7100
	ld (0fd9ah),a		;7102   ; un `ret` en cada uno mientras pregunta
	ld (0fd9fh),a		;7105   ; gancho del cuadro
	push hl			;7108
	push hl			;7109
	push hl			;710a
	ld hl,00000h		;710b
	add hl,sp			;710e
	push hl			;710f
	ld a,h			;7110
	rlca			;7111
	rlca			;7112   ; en que pagina esta la pila
	and 003h		;7113
	ld d,a			;7115
	ld e,a			;7116
	call 00138h		;7117   ; BIOS RSLREG - Reads the primary slot register
L_711A:
	dec d			;711a
	jp m,L_7122		;711b
	rrca			;711e
	rrca			;711f
	jr L_711A		;7120
L_7122:
	and 003h		;7122
	ld c,a			;7124
	ld b,000h		;7125   ; y en que ranura
	ld hl,0fcc1h		;7127   ; que ranuras estan partidas
	add hl,bc			;712a
	ld a,(hl)			;712b
	and 080h		;712c
	or c			;712e
	ld c,a			;712f
	inc hl			;7130
	inc hl			;7131
	inc hl			;7132
	inc hl			;7133
	ld a,(hl)			;7134
L_7135:
	dec e			;7135
	jp m,L_713D		;7136
	rrca			;7139
	rrca			;713a
	jr L_7135		;713b
L_713D:
	rlca			;713d
	rlca			;713e
	and 00ch		;713f
	or c			;7141
	ld b,a			;7142
	pop hl			;7143   ; aparato 0A: el MSX-AUDIO
	push hl			;7144
	ld d,00ah		;7145
	ld e,000h		;7147
	call 0ffcah		;7149   ; BIOS ampliada
	pop de			;714c
	ex de,hl			;714d
	and a			;714e   ; si ha escrito algo, es que esta
	sbc hl,de		;714f
	pop hl			;7151
	pop hl			;7152
	pop hl			;7153
	ld a,l			;7154
	ld (0fd9ah),a		;7155   ; gancho de la interrupcion
	ld a,h			;7158
	ld (0fd9fh),a		;7159   ; gancho del cuadro
	ccf			;715c
	ret			;715d

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   trozos de los datos de antes y de este mismo programa
;   0x715e..0x8000  (3746 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 715e  ................
	defb 000h,000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h,000h,000h,000h,0c0h	; 716e  .....H..... ....
	defb 000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h,000h,000h,0d0h,0e0h	; 717e  ........8.X.....
	defb 000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h,090h,000h	; 718e  .....0..........
	defb 000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h,0d0h,0e0h,000h,000h	; 719e  ..H...p.p.......
	defb 003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h,0c2h,06fh,0c8h,06fh	; 71ae  ...0.........o.o
	defb 0cdh,06fh,0d2h,06fh,0f8h,08dh,093h,0ebh,0deh,0ffh,09fh,093h,09fh,093h,0ffh,09fh	; 71be  .o.o............
	defb 0fdh,099h,0fdh,0ffh,0e1h,08eh,093h,0fbh,0ffh,000h,000h,000h,000h,000h,000h,000h	; 71ce  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h	; 71de  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 71ee  ................
	defb 000h,000h,019h,0ddh,075h,004h,0ddh,074h,005h,07ch,0feh,078h,038h,011h,021h,0e0h	; 71fe  ....u..t.|.x8.!.
	defb 001h,0ddh,075h,00bh,0ddh,074h,00ch,0ddh,036h,005h,0f0h,0ddh,036h,000h,001h,03eh	; 720e  ..u..t..6...6..>
	defb 001h,032h,054h,070h,0c9h,0ddh,06eh,002h,0ddh,066h,003h,0ddh,05eh,006h,0ddh,056h	; 721e  .2Tp..n..f..^..V
	defb 007h,019h,0ddh,075h,002h,0ddh,074h,003h,07ch,0feh,004h,030h,014h,0cdh,04eh,0c8h	; 722e  ...u..t.|..0..N.
	defb 0e6h,00fh,011h,0e5h,072h,0cdh,066h,0c8h,0ddh,075h,006h,0ddh,074h,007h,021h,000h	; 723e  ....r.f..u..t.!.
	defb 0f8h,0ddh,074h,003h,0ddh,075h,002h,0ddh,07eh,005h,0feh,008h,038h,012h,0feh,080h	; 724e  ..t..u..~...8...
	defb 030h,00eh,07ch,0feh,040h,038h,009h,0feh,0b2h,030h,005h,0ddh,036h,001h,011h,0c9h	; 725e  0.|.@8...0..6...
	defb 0ddh,036h,001h,010h,0c9h,021h,000h,0d2h,011h,001h,0d2h,001h,0ffh,000h,036h,000h	; 726e  .6...!........6.
	defb 0edh,0b0h,021h,000h,0d2h,022h,0b9h,046h,006h,010h,0c5h,078h,007h,007h,007h,032h	; 727e  ..!..".F...x...2
	defb 03bh,074h,0cdh,04eh,0c8h,0e6h,01fh,007h,007h,007h,032h,039h,074h,0cdh,04eh,0c8h	; 728e  ;t.N......29t.N.
	defb 0e6h,00fh,011h,0e5h,072h,0cdh,066h,0c8h,022h,03ch,074h,021h,036h,074h,0edh,05bh	; 729e  ....r.f."<t!6t.[
	defb 0b9h,046h,001h,010h,000h,0edh,0b0h,02ah,0b9h,046h,011h,010h,000h,019h,022h,0b9h	; 72ae  .F.....*.F....".
	defb 046h,0c1h,010h,0c6h,0c9h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 72be  F...............
	defb 001h,000h,001h,000h,001h,000h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h	; 72ce  ................
	defb 000h,001h,0c0h,000h,000h,000h,0c0h,040h,0ffh,030h,0ffh,020h,0ffh,010h,0ffh,000h	; 72de  .......@.0. ....
	defb 0ffh,0f0h,0feh,0e0h,0feh,0d0h,0feh,0c0h,0feh,0b0h,0feh,0a0h,0feh,090h,0feh,080h	; 72ee  ................
	defb 0feh,070h,0feh,060h,0feh,050h,0feh,000h,0c8h,0d0h,0c8h,0c8h,011h,090h,0d6h,001h	; 72fe  .p.`.P..........
	defb 020h,000h,0edh,0b0h,03eh,001h,032h,04eh,0cfh,03eh,015h,032h,04fh,0cfh,03eh,004h	; 730e   ...>.2N.>.2O.>.
	defb 032h,050h,0cfh,0c9h,021h,04dh,0cfh,07eh,0b7h,020h,0fch,021h,050h,0cfh,035h,0c0h	; 731e  2P..!M.~. .!P.5.
	defb 03ah,0d3h,073h,077h,021h,04fh,0cfh,035h,021h,070h,0d6h,011h,090h,0d6h,03ah,04eh	; 732e  :.sw!O.5!p....:N
	defb 0cfh,0cbh,047h,0c2h,04fh,073h,0cbh,04fh,0c2h,079h,073h,0cbh,057h,0c2h,0a8h,073h	; 733e  ..G.Os.O.ys.W..s
	defb 0c9h,023h,013h,0d9h,006h,010h,0d9h,01ah,0e6h,00fh,04fh,07eh,0e6h,00fh,0b9h,028h	; 734e  .#........O~...(
	defb 007h,038h,003h,03dh,018h,001h,03ch,077h,023h,023h,013h,013h,0d9h,010h,0e7h,0d9h	; 735e  .8.=..<w##......
	defb 03eh,002h,032h,04eh,0cfh,03eh,001h,032h,04dh,0cfh,0c9h,0d9h,006h,010h,0d9h,01ah	; 736e  >.2N.>.2M.......
	defb 0e6h,0f0h,04fh,07eh,0e6h,0f0h,0b9h,028h,00eh,038h,004h,0d6h,010h,018h,002h,0c6h	; 737e  ..O~...(.8......
	defb 010h,04fh,07eh,0e6h,00fh,0b1h,077h,023h,023h,013h,013h,0d9h,010h,0e0h,0d9h,03eh	; 738e  .O~...w##......>
	defb 004h,032h,04eh,0cfh,03eh,001h,032h,04dh,0cfh,0c9h,0d9h,006h,010h,0d9h,01ah,0e6h	; 739e  .2N.>.2M........
	defb 00fh,04fh,07eh,0e6h,00fh,0b9h,028h,00ch,038h,003h,03dh,018h,001h,03ch,04fh,07eh	; 73ae  .O~...(.8.=..<O~
	defb 0e6h,0f0h,0b1h,077h,023h,023h,013h,013h,0d9h,010h,0e2h,0d9h,03eh,001h,032h,04eh	; 73be  ...w##......>.2N
	defb 0cfh,032h,04dh,0cfh,0c9h,004h,000h,0d0h,030h,0d0h,060h,0d0h,090h,0d0h,053h,041h	; 73ce  .2M.....0.`...SA
	defb 056h,045h,09ch,0efh,09dh,096h,03fh,02ah,0ffh,0d7h,0b2h,0c4h,0cch,0dfh,0dbh,0c3h	; 73de  VE....?*........
	defb 0b8h,0c4h,086h,020h,0eah,09dh,0deh,09ch,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h	; 73ee  ... .....@......
	defb 0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh,044h,049h,053h	; 73fe  .. ..........DIS
	defb 04bh,032h,086h,020h,092h,0fah,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h,0b0h,086h	; 740e  K2. ...@........
	defb 020h,095h,09ch,0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh,001h,000h,000h,0e8h,000h	; 741e   ...............
	defb 0a0h,020h,0feh,000h,0fah,088h,002h,000h,001h,010h,000h,0f8h,000h,000h,000h,000h	; 742e  . ..............
	defb 000h,000h,000h,03ch,000h,000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h	; 743e  ...<............
	defb 000h,040h,000h,070h,005h,071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h	; 744e  .@.p.q.p. .Q.r.3
	defb 003h,055h,005h,077h,007h,000h,000h,010h,000h,020h,001h,031h,002h,042h,003h,053h	; 745e  .U.w..... .1.B.S
	defb 004h,064h,005h,075h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 746e  .d.u............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 747e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h	; 748e  .........H..... 
	defb 000h,000h,000h,0c0h,000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h	; 749e  ............8.X.
	defb 000h,000h,0d0h,0e0h,000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h	; 74ae  .........0......
	defb 000h,098h,090h,000h,000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h	; 74be  ......H...p.p...
	defb 0d0h,0e0h,000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h	; 74ce  .......0........
	defb 0e6h,074h,0ech,074h,0f1h,074h,0f6h,074h,0f8h,08dh,093h,0ebh,0deh,0ffh,09fh,093h	; 74de  .t.t.t.t........
	defb 09fh,093h,0ffh,09fh,0fdh,099h,0fdh,0ffh,0e1h,08eh,093h,0fbh,0ffh,000h,000h,000h	; 74ee  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 74fe  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 750e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 751e  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh,00fh	; 752e  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,008h,008h,008h	; 753e  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,009h,009h,009h	; 754e  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,004h,004h,004h	; 755e  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,001h,000h,01eh	; 756e  ................
	defb 019h,006h,001h,008h,005h,005h,006h,0f4h,001h,001h,002h,003h,000h,000h,000h,005h	; 757e  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,01eh,019h,001h,000h,000h,000h,000h	; 758e  ........D.......
	defb 000h,000h,000h,003h,000h,09bh,009h,044h,000h,001h,000h,000h,000h,002h,001h,01eh	; 759e  .......D........
	defb 014h,006h,000h,005h,008h,004h,006h,0f4h,001h,004h,005h,006h,000h,000h,000h,005h	; 75ae  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,01eh,014h,001h,000h,000h,000h,000h	; 75be  ........D.......
	defb 000h,000h,000h,003h,000h,09bh,009h,044h,000h,001h,000h,000h,000h,003h,002h,023h	; 75ce  .......D.......#
	defb 00fh,006h,000h,006h,006h,006h,007h,0f4h,001h,007h,008h,009h,000h,000h,000h,005h	; 75de  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,023h,00fh,001h,000h,000h,000h,000h	; 75ee  ........D#......
	defb 000h,000h,000h,003h,000h,09bh,009h,044h,000h,001h,000h,000h,000h,004h,003h,019h	; 75fe  .......D........
	defb 01eh,006h,001h,005h,007h,006h,005h,0f4h,001h,00ah,00bh,00ch,000h,000h,000h,005h	; 760e  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,019h,01eh,001h,000h,000h,000h,000h	; 761e  ........D.......
	defb 000h,000h,000h,003h,000h,09bh,009h,044h,000h,001h,000h,000h,000h,0f5h,0cdh,0d6h	; 762e  .......D........
	defb 076h,038h,004h,0f1h,0f6h,0a0h,0c9h,0cdh,051h,076h,038h,004h,0f1h,0f6h,080h,0c9h	; 763e  v8......Qv8.....
	defb 0f1h,097h,0c9h,0ddh,021h,0ceh,076h,021h,018h,040h,006h,008h,0cdh,07ch,076h,037h	; 764e  ....!.v!.@...|v7
	defb 03fh,0fbh,0c8h,0ddh,021h,0d2h,076h,021h,01ch,040h,006h,004h,0cdh,07ch,076h,037h	; 765e  ?...!.v!.@...|v7
	defb 0fbh,0c0h,021h,0f6h,07fh,01eh,001h,0cdh,014h,000h,0f6h,0ffh,0fbh,0c9h,011h,0c1h	; 766e  ..!.............
	defb 0fch,00eh,000h,01ah,0a7h,0fah,08dh,076h,079h,0cdh,0b2h,076h,0c8h,018h,01ch,079h	; 767e  .......vy..v...y
	defb 0f6h,080h,0cdh,0b2h,076h,0c8h,079h,0f6h,084h,0cdh,0b2h,076h,0c8h,079h,0f6h,088h	; 768e  ....v.y....v.y..
	defb 0cdh,0b2h,076h,0c8h,079h,0f6h,08ch,0cdh,0b2h,076h,0c8h,013h,00ch,079h,0feh,004h	; 769e  ..v.y....v...y..
	defb 020h,0d1h,0a7h,0c9h,0c5h,0d5h,0e5h,0ddh,0e5h,04fh,0c5h,0cdh,00ch,000h,0c1h,0ddh	; 76ae   ........O......
	defb 0beh,000h,020h,006h,023h,0ddh,023h,079h,010h,0efh,0ddh,0e1h,0e1h,0d1h,0c1h,0c9h	; 76be  .. .#.#y........
	defb 041h,050h,052h,04ch,04fh,050h,04ch,04ch,03ah,020h,0fbh,0e6h,001h,037h,0c8h,02ah	; 76ce  APRLOPLL: ...7.*
	defb 09ah,0fdh,03ah,09fh,0fdh,067h,03eh,0c9h,032h,09ah,0fdh,032h,09fh,0fdh,0e5h,0e5h	; 76de  ..:..g>.2..2....
	defb 0e5h,021h,000h,000h,039h,0e5h,07ch,007h,007h,0e6h,003h,057h,05fh,0cdh,038h,001h	; 76ee  .!..9.|....W_.8.
	defb 015h,0fah,006h,077h,00fh,00fh,018h,0f8h,0e6h,003h,04fh,006h,000h,021h,0c1h,0fch	; 76fe  ...w......O..!..
	defb 009h,07eh,0e6h,080h,0b1h,04fh,023h,023h,023h,023h,07eh,01dh,0fah,021h,077h,00fh	; 770e  .~...O####~..!w.
	defb 00fh,018h,0f8h,007h,007h,0e6h,00ch,0b1h,047h,0e1h,0e5h,016h,00ah,01eh,000h,0cdh	; 771e  ........G.......
	defb 0cah,0ffh,0d1h,0ebh,0a7h,0edh,052h,0e1h,0e1h,0e1h,07dh,032h,09ah,0fdh,07ch,032h	; 772e  ......R...}2..|2
	defb 09fh,0fdh,03fh,0c9h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,008h,008h,008h	; 773e  ..?.............
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,009h,009h,009h	; 774e  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,004h,004h,004h	; 775e  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,001h,000h,01eh	; 776e  ................
	defb 019h,006h,001h,008h,005h,005h,006h,0f4h,001h,001h,002h,003h,000h,000h,000h,005h	; 777e  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,01eh,019h,001h,000h,000h,000h,000h	; 778e  ........D.......
	defb 000h,000h,000h,003h,000h,09bh,009h,044h,000h,001h,000h,000h,000h,002h,001h,01eh	; 779e  .......D........
	defb 014h,006h,000h,005h,008h,004h,006h,0f4h,001h,004h,005h,006h,000h,000h,000h,005h	; 77ae  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,01eh,014h,001h,000h,000h,000h,000h	; 77be  ........D.......
	defb 000h,000h,000h,003h,000h,09bh,009h,044h,000h,001h,000h,000h,000h,003h,002h,023h	; 77ce  .......D.......#
	defb 00fh,006h,000h,006h,006h,006h,007h,0f4h,001h,007h,008h,009h,000h,000h,000h,005h	; 77de  ................
	defb 005h,005h,000h,000h,000h,000h,09bh,009h,044h,023h,00fh,001h,000h,000h,000h,000h	; 77ee  ........D#......
	defb 000h,000h,04fh,0f4h,044h,077h,077h,075h,0f4h,083h,044h,002h,055h,055h,083h,044h	; 77fe  ..O.Dwwu..D.UU.D
	defb 004h,04fh,057h,077h,077h,083h,022h,00ah,023h,075h,044h,045h,054h,0ffh,054h,044h	; 780e  .OWww.".#uDET.TD
	defb 057h,032h,083h,022h,037h,044h,0ffh,045h,044h,044h,054h,0ffh,044h,055h,033h,033h	; 781e  W2."7D.EDDT.DU33
	defb 023h,022h,022h,032h,022h,022h,035h,05fh,044h,044h,045h,032h,022h,055h,055h,044h	; 782e  #""2""5_DDE2"UUD
	defb 05fh,044h,055h,055h,0ffh,022h,032h,022h,023h,037h,073h,037h,077h,077h,033h,037h	; 783e  _DUU."2"#7s7ww37
	defb 077h,077h,055h,057h,077h,077h,073h,037h,073h,032h,022h,023h,083h,022h,02ch,032h	; 784e  wwUWwws7s2"#.",2
	defb 023h,075h,04fh,044h,0ffh,044h,04fh,0f4h,045h,05fh,0f4h,045h,054h,0ffh,044h,0f4h	; 785e  #uOD.DO.E_.ET.D.
	defb 057h,032h,023h,022h,022h,0ffh,044h,055h,044h,0ffh,044h,045h,054h,045h,054h,044h	; 786e  W2#"".DUD.DETETD
	defb 0ffh,044h,055h,04fh,0f4h,033h,033h,037h,054h,045h,054h,084h,044h,006h,045h,054h	; 787e  .DUO.337TET.D.ET
	defb 045h,073h,033h,033h,083h,022h,003h,023h,075h,0f4h,083h,044h,004h,0ffh,04fh,057h	; 788e  Es33.".#u..D..OW
	defb 032h,083h,022h,001h,0ffh,087h,044h,003h,033h,023h,032h,085h,022h,00dh,023h,05fh	; 789e  2."...D.3#2.".#_
	defb 054h,054h,0f4h,043h,022h,032h,053h,033h,055h,033h,055h,083h,033h,083h,022h,012h	; 78ae  TT.C"2S3U3U.3.".
	defb 032h,023h,033h,022h,033h,033h,032h,023h,023h,033h,077h,073h,033h,033h,022h,033h	; 78be  2#3"332##3ws33"3
	defb 032h,023h,086h,022h,012h,037h,054h,044h,055h,044h,055h,044h,045h,054h,044h,04fh	; 78ce  2#.".7TDUDUDETDO
	defb 0f4h,044h,044h,055h,044h,045h,073h,083h,022h,020h,045h,054h,044h,045h,044h,044h	; 78de  .DDUDEs." ETDEDD
	defb 04fh,0f4h,04fh,0f4h,044h,044h,054h,044h,045h,054h,033h,022h,033h,075h,0f4h,044h	; 78ee  O.O.DDTDET3"3u.D
	defb 0ffh,044h,044h,0ffh,044h,04fh,057h,033h,022h,033h,083h,022h,004h,033h,075h,044h	; 78fe  .DD.DOW3"3.".3uD
	defb 0ffh,084h,044h,002h,057h,033h,083h,022h,00bh,044h,054h,04fh,0f4h,04fh,0f4h,045h	; 790e  ..D.W3.".DTO.O.E
	defb 044h,022h,022h,032h,085h,022h,010h,023h,05fh,044h,054h,0f4h,0f3h,032h,022h,033h	; 791e  D""2.".#_DT..2"3
	defb 022h,033h,032h,033h,022h,033h,023h,084h,022h,010h,023h,022h,023h,022h,023h,023h	; 792e  "323"3#.".#"#"##
	defb 022h,022h,032h,033h,033h,022h,022h,032h,022h,032h,087h,022h,00ah,037h,05fh,055h	; 793e  ""233""2"2.".7_U
	defb 0ffh,044h,04fh,0f4h,044h,044h,0ffh,084h,044h,004h,0ffh,055h,0f5h,073h,083h,022h	; 794e  .DO.DD..D..U.s."
	defb 010h,044h,044h,0ffh,044h,045h,05fh,0f4h,044h,044h,04fh,0f5h,054h,044h,0ffh,044h	; 795e  .DD.DE_.DDO.TD.D
	defb 044h,083h,023h,00ah,037h,054h,044h,044h,0ffh,0ffh,044h,044h,045h,073h,083h,032h	; 796e  D.#.7TDD..DDEs.2
	defb 018h,022h,022h,023h,037h,05fh,044h,044h,0ffh,0ffh,044h,044h,0f5h,073h,032h,022h	; 797e  .""#7_DD..DD.s2"
	defb 022h,044h,04fh,0f4h,044h,044h,04fh,0f4h,044h,084h,022h,001h,032h,084h,022h,006h	; 798e  "DO.DDO.D.".2.".
	defb 035h,04fh,044h,04fh,04fh,032h,087h,022h,001h,032h,087h,022h,002h,032h,023h,083h	; 799e  5ODOO2.".2.".2#.
	defb 022h,007h,032h,022h,022h,032h,022h,032h,023h,087h,022h,01dh,023h,023h,037h,054h	; 79ae  ".2""2"2#.".##7T
	defb 044h,044h,055h,044h,045h,05fh,0f4h,045h,054h,04fh,0f4h,055h,044h,044h,045h,073h	; 79be  DDUDE_.ETO.UDDEs
	defb 032h,032h,022h,0ffh,045h,044h,0ffh,04fh,0f4h,084h,044h,006h,04fh,0f4h,0ffh,044h	; 79ce  22".ED.O..D.O..D
	defb 05fh,0f4h,083h,022h,00ah,037h,054h,055h,045h,054h,045h,054h,055h,045h,073h,086h	; 79de  _..".7TUETETUEs.
	defb 022h,00ah,037h,054h,0ffh,045h,054h,045h,054h,0ffh,045h,073h,083h,022h,005h,0ffh	; 79ee  ".7T.ETET.Es."..
	defb 044h,044h,055h,055h,083h,044h,002h,022h,023h,087h,022h,006h,035h,04fh,044h,05fh	; 79fe  DDUU.D."#.".5OD_
	defb 045h,032h,085h,022h,004h,032h,022h,022h,032h,08fh,022h,001h,032h,08bh,022h,003h	; 7a0e  E2.".2""2.".2.".
	defb 037h,054h,0ffh,083h,044h,002h,04fh,0f4h,087h,044h,003h,0ffh,045h,073h,083h,022h	; 7a1e  7T..D.O..D..Es."
	defb 085h,044h,006h,045h,04fh,0f4h,04fh,0f4h,054h,085h,044h,00eh,022h,022h,023h,037h	; 7a2e  .D.EO.O.T.D.""#7
	defb 05fh,044h,0ffh,044h,044h,0ffh,044h,0f5h,073h,032h,085h,022h,002h,037h,05fh,086h	; 7a3e  _D.DD.D.s2.".7_.
	defb 044h,002h,0f5h,073h,083h,022h,083h,044h,011h,04fh,0f4h,044h,044h,0ffh,022h,023h	; 7a4e  D..s.".D.O.DD."#
	defb 0bbh,0b6h,0bbh,0b6h,06bh,0bbh,0b6h,0bbh,0bbh,066h,084h,0bbh,008h,0b6h,06bh,0bbh	; 7a5e  ....k....f....k.
	defb 0b6h,0bbh,012h,023h,023h,083h,022h,003h,023h,022h,032h,087h,022h,001h,032h,087h	; 7a6e  ...##.".#"2.".2.
	defb 022h,014h,032h,022h,022h,0bbh,0bbh,0b6h,06bh,0bbh,0b1h,032h,032h,023h,023h,06bh	; 7a7e  ".2""...k..22##k
	defb 0bbh,0b6h,06bh,0bbh,0bbh,0b6h,08eh,0bbh,003h,06bh,022h,023h,084h,0bbh,012h,066h	; 7a8e  ..k......k"#...f
	defb 0bbh,0bbh,066h,0bbh,0b6h,06bh,012h,023h,022h,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,06bh	; 7a9e  ..f..k.#"......k
	defb 0bbh,08ah,022h,083h,011h,005h,066h,011h,066h,022h,021h,086h,0bbh,003h,023h,026h	; 7aae  .."...f.f"!...#&
	defb 0b6h,089h,0bbh,001h,0b6h,087h,0bbh,00ch,0b6h,061h,032h,022h,023h,026h,033h,023h	; 7abe  .........a2"#&3#
	defb 032h,022h,032h,032h,083h,023h,005h,032h,032h,022h,032h,032h,083h,023h,007h,032h	; 7ace  2"22.#.22"22.#.2
	defb 032h,022h,032h,032h,0b6h,06bh,083h,0bbh,005h,0b6h,012h,022h,022h,026h,084h,0bbh	; 7ade  2"22.k.....""&..
	defb 002h,0b6h,06bh,085h,0bbh,001h,066h,084h,0bbh,001h,066h,085h,0bbh,005h,023h,026h	; 7aee  ..k...f...f...#&
	defb 0bbh,0bbh,0b6h,088h,0bbh,003h,061h,032h,022h,087h,0bbh,001h,0b6h,08ah,022h,010h	; 7afe  ......a2".....".
	defb 017h,011h,07ch,011h,07ch,011h,022h,021h,0b7h,0cch,0b7h,0cch,0b7h,0cch,022h,03bh	; 7b0e  ..|.|."!......";
	defb 083h,0bbh,00dh,0b6h,06bh,0bbh,0bbh,066h,0b6h,0bbh,0bbh,0b6h,06bh,06bh,0bbh,066h	; 7b1e  ....k..f....kk.f
	defb 083h,0bbh,01bh,0b3h,033h,022h,022h,026h,023h,066h,023h,063h,063h,023h,022h,036h	; 7b2e  ....3""&#f#cc#"6
	defb 066h,033h,063h,063h,0b3h,023h,023h,03bh,0b6h,033h,023h,013h,022h,022h,083h,0bbh	; 7b3e  f3cc.##;.3#.""..
	defb 00ah,0b6h,06bh,0b6h,033h,023h,032h,033h,0bbh,0b6h,06bh,085h,0bbh,023h,0b6h,06bh	; 7b4e  ..k.3#23..k..#.k
	defb 0bbh,0bbh,0b6h,06bh,0b6h,06bh,0bbh,0bbh,0b6h,06bh,0bbh,0bbh,022h,03bh,0b6h,0bbh	; 7b5e  ...k.k...k..";..
	defb 0bbh,0b6h,06bh,0bbh,0bbh,0b6h,0b6h,0bbh,0bbh,0b3h,033h,022h,0b6h,06bh,0b6h,0bbh	; 7b6e  ..k.......3".k..
	defb 0b6h,083h,0bbh,08ah,022h,001h,01bh,085h,0bbh,002h,022h,021h,086h,0bbh,005h,023h	; 7b7e  ...."....."!...#
	defb 0bbh,0bbh,0b6h,06bh,083h,0bbh,005h,066h,0bbh,0bbh,0b6h,06bh,083h,0bbh,00ah,066h	; 7b8e  ...k...f...k...f
	defb 0bbh,0bbh,0b6h,06bh,0b1h,033h,022h,023h,06bh,083h,0bbh,016h,0b6h,033h,063h,036h	; 7b9e  ...k.3"#k....3c6
	defb 0bbh,0bbh,066h,06bh,0b6h,0bbh,0b3h,036h,0bbh,06bh,066h,066h,061h,033h,022h,0bbh	; 7bae  ..fk...6.kffa3".
	defb 0bbh,066h,083h,0bbh,004h,0b6h,036h,063h,06bh,083h,0bbh,001h,066h,083h,0bbh,004h	; 7bbe  .f....6ck...f...
	defb 066h,0bbh,0bbh,066h,086h,0bbh,00ah,066h,0bbh,0bbh,066h,0bbh,023h,06bh,0bbh,0b6h	; 7bce  f..f...f..f.#k..
	defb 06bh,083h,0bbh,008h,0b6h,0bbh,0bbh,0b6h,06bh,0b1h,033h,022h,086h,0bbh,002h,0b6h	; 7bde  k.......k.3"....
	defb 0bbh,087h,022h,019h,021h,022h,022h,017h,0b7h,0cch,0b7h,0cch,0b7h,023h,021h,07ch	; 7bee  ..".!""......#!|
	defb 0b7h,0cch,0b7h,0cch,0b7h,022h,0bbh,0b6h,0bbh,0b6h,06bh,0bbh,0b6h,084h,0bbh,006h	; 7bfe  ....."....k.....
	defb 066h,0bbh,0bbh,066h,0bbh,0b6h,083h,0bbh,008h,066h,012h,032h,022h,0bbh,066h,0bbh	; 7c0e  f..f.....f.2".f.
	defb 066h,087h,0bbh,00dh,066h,0bbh,0bbh,0b6h,0bbh,0b6h,0bbh,06bh,0bbh,061h,032h,022h	; 7c1e  f...f......k.a2"
	defb 0b6h,083h,0bbh,002h,0b6h,06bh,084h,0bbh,002h,0b6h,06bh,083h,0bbh,001h,06bh,085h	; 7c2e  .....k....k...k.
	defb 0bbh,001h,0b6h,084h,0bbh,001h,06bh,085h,0bbh,00ah,022h,06bh,0bbh,06bh,066h,0bbh	; 7c3e  ......k..."k.kf.
	defb 0bbh,066h,0bbh,066h,083h,0bbh,008h,066h,012h,032h,0bbh,0b6h,0bbh,0bbh,066h,083h	; 7c4e  .f.f...f.2....f.
	defb 0bbh,087h,022h,004h,021h,022h,022h,01bh,085h,0bbh,002h,022h,021h,086h,0bbh,002h	; 7c5e  ..".!""...."!...
	defb 023h,06bh,084h,0bbh,008h,06bh,0bbh,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,084h,0bbh,007h	; 7c6e  #k...k...k......
	defb 06bh,0bbh,0b6h,0b1h,012h,022h,023h,089h,0bbh,004h,06bh,0bbh,0bbh,0b6h,084h,0bbh	; 7c7e  k...."#...k.....
	defb 00ah,06bh,0bbh,0bbh,0b6h,013h,032h,0bbh,0b6h,0bbh,066h,083h,0bbh,002h,066h,066h	; 7c8e  .k....2...f...ff
	defb 083h,0bbh,003h,066h,0bbh,06bh,084h,0bbh,001h,06bh,088h,0bbh,001h,0b6h,083h,0bbh	; 7c9e  ...f.k...k......
	defb 006h,023h,06bh,06bh,0bbh,0bbh,0b6h,087h,0bbh,005h,0b6h,012h,022h,0b6h,06bh,086h	; 7cae  .#kk........".k.
	defb 0bbh,087h,022h,015h,021h,022h,022h,017h,0cch,0b7h,0cch,0b7h,0cch,022h,021h,0b7h	; 7cbe  ..".!""......"!.
	defb 0cch,0b7h,0cch,0b7h,0cch,023h,036h,0bbh,066h,083h,0bbh,007h,06bh,0b6h,06bh,0bbh	; 7cce  .....#6.f...k.k.
	defb 06bh,0bbh,0bbh,083h,06bh,00bh,0bbh,0bbh,066h,0bbh,063h,033h,022h,023h,03bh,0bbh	; 7cde  k...k...f.c3"#;.
	defb 06bh,083h,0bbh,011h,06bh,0b6h,06bh,0bbh,06bh,0bbh,0bbh,06bh,06bh,0bbh,06bh,0bbh	; 7cee  k...k.k.k..kk.k.
	defb 0bbh,0b6h,0b1h,063h,022h,090h,0bbh,002h,0b6h,06bh,084h,0bbh,004h,0b6h,06bh,0b6h	; 7cfe  ...c"....k....k.
	defb 06bh,084h,0bbh,004h,0b6h,06bh,023h,036h,084h,0bbh,01dh,06bh,06bh,0b6h,06bh,0bbh	; 7d0e  k....k#6...kk.k.
	defb 06bh,0bbh,063h,033h,022h,0bbh,0bbh,0b6h,06bh,0bbh,066h,0bbh,06bh,022h,022h,011h	; 7d1e  k.c3"...k.f.k"".
	defb 022h,011h,022h,011h,021h,022h,022h,01bh,085h,0bbh,002h,022h,021h,086h,011h,005h	; 7d2e  ".".!""...."!...
	defb 022h,036h,0bbh,0bbh,06bh,087h,0bbh,001h,06bh,084h,0bbh,001h,06bh,083h,0bbh,008h	; 7d3e  "6..k...k...k...
	defb 063h,013h,032h,022h,03bh,0bbh,0bbh,06bh,087h,0bbh,001h,06bh,083h,0bbh,008h,0b6h	; 7d4e  c.2";..k...k....
	defb 06bh,0bbh,066h,0bbh,0b6h,013h,022h,091h,0bbh,005h,0b6h,06bh,0bbh,06bh,066h,084h	; 7d5e  k.f..."....k.kf.
	defb 0bbh,00bh,066h,0b6h,0bbh,0b6h,06bh,0bbh,022h,036h,0bbh,0b6h,06bh,087h,0bbh,004h	; 7d6e  ..f...k."6..k...
	defb 06bh,063h,013h,032h,084h,0bbh,001h,06bh,083h,0bbh,012h,022h,022h,016h,011h,0cbh	; 7d7e  kc.2...k...""...
	defb 011h,0cbh,011h,022h,022h,017h,0b7h,0cch,0b7h,0cch,0b7h,032h,023h,086h,033h,010h	; 7d8e  ...""......2#.3.
	defb 023h,026h,06bh,0bbh,0bbh,0b6h,0bbh,066h,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,0bbh,0b6h	; 7d9e  #&k....f..k.....
	defb 085h,0bbh,005h,011h,032h,022h,023h,02bh,083h,0bbh,001h,0b6h,083h,0bbh,01dh,0b6h	; 7dae  ....2"#+........
	defb 06bh,0bbh,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,06bh,0bbh,0bbh,061h,032h,022h,0bbh,0bbh	; 7dbe  k.......k..a2"..
	defb 066h,0b6h,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,06bh,0bbh,06bh,066h,092h,0bbh,006h,023h	; 7dce  f...k...k.kf...#
	defb 026h,06bh,0bbh,0bbh,0b6h,083h,0bbh,009h,0b6h,06bh,0bbh,0bbh,0b6h,032h,022h,0bbh	; 7dde  &k.......k...2".
	defb 0b6h,083h,0bbh,007h,0b6h,0bbh,0bbh,022h,022h,011h,01bh,083h,0bbh,004h,0b1h,022h	; 7dee  .......""......"
	defb 022h,01bh,085h,0bbh,003h,022h,023h,031h,085h,033h,005h,022h,03bh,0b6h,06bh,06bh	; 7dfe  "...."#1.3.";.kk
	defb 083h,0bbh,005h,0b6h,0bbh,0b6h,06bh,0b6h,083h,0bbh,00bh,0b6h,0bbh,066h,0bbh,016h	; 7e0e  ......k......f..
	defb 0b1h,033h,032h,022h,03bh,066h,085h,0bbh,004h,0b6h,0bbh,0b6h,06bh,084h,0bbh,00ah	; 7e1e  .32";f......k...
	defb 0b6h,0bbh,0b6h,06bh,0b6h,0b6h,033h,032h,0b6h,06bh,084h,0bbh,004h,0b6h,06bh,0b6h	; 7e2e  ...k..32.k....k.
	defb 06bh,084h,0bbh,004h,0b6h,06bh,0bbh,066h,08ch,0bbh,015h,066h,0bbh,022h,03bh,0b6h	; 7e3e  k....k.f...f.";.
	defb 06bh,0b6h,06bh,0bbh,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,0b1h,033h,032h,0bbh,0bbh,066h	; 7e4e  k.k...k....32..f
	defb 085h,0bbh,003h,022h,022h,016h,085h,011h,008h,022h,023h,017h,0cch,0b7h,0cch,0b7h	; 7e5e  ...""...."#.....
	defb 0cch,083h,022h,001h,023h,084h,022h,002h,032h,016h,083h,0bbh,01bh,066h,0b6h,061h	; 7e6e  ..".#.".2....f.a
	defb 066h,0b6h,06bh,0b6h,06bh,066h,0b6h,061h,066h,0bbh,0bbh,0b6h,011h,011h,013h,022h	; 7e7e  f.k.kf.af......"
	defb 032h,06bh,0bbh,0bbh,06bh,0bbh,0bbh,066h,087h,0bbh,001h,066h,085h,0bbh,003h,066h	; 7e8e  2k..k..f...f...f
	defb 013h,022h,084h,0bbh,001h,0b6h,086h,0bbh,001h,06bh,084h,0bbh,001h,066h,083h,0bbh	; 7e9e  .".......k...f..
	defb 008h,066h,0bbh,06bh,0bbh,0bbh,0b6h,0bbh,066h,083h,0bbh,003h,066h,032h,06bh,085h	; 7eae  .f.k....f...f2k.
	defb 0bbh,001h,066h,086h,0bbh,002h,013h,022h,084h,0bbh,006h,0b6h,06bh,0bbh,066h,022h	; 7ebe  ..f...."....k.f"
	defb 022h,086h,011h,003h,022h,023h,01bh,085h,0bbh,089h,022h,01bh,031h,016h,066h,016h	; 7ece  "..."#....".1.f.
	defb 036h,061h,061h,011h,061h,066h,061h,016h,036h,061h,061h,011h,061h,066h,061h,0b1h	; 7ede  6aa.afa.6aa.afa.
	defb 011h,032h,023h,022h,036h,0bbh,06bh,084h,0bbh,001h,066h,083h,0bbh,001h,066h,083h	; 7eee  .2#"6.k...f...f.
	defb 0bbh,002h,066h,0b6h,083h,0bbh,006h,063h,032h,023h,0bbh,0bbh,06bh,08ah,0bbh,007h	; 7efe  ..f....c2#..k...
	defb 0b6h,0bbh,0bbh,011h,0bbh,0b6h,06bh,083h,0bbh,002h,06bh,0b6h,083h,0bbh,008h,0b6h	; 7f0e  ......k...k.....
	defb 06bh,0bbh,011h,022h,036h,0bbh,06bh,084h,0bbh,00ch,066h,0bbh,0bbh,06bh,0bbh,0b6h	; 7f1e  k.."6.k...f..k..
	defb 032h,023h,06bh,0b6h,0bbh,06bh,084h,0bbh,004h,022h,022h,01bh,016h,083h,066h,009h	; 7f2e  2#k..k...""...f.
	defb 061h,022h,021h,07ch,0b7h,0cch,0b7h,0cch,0b7h,087h,022h,010h,032h,022h,013h,016h	; 7f3e  a"!|......".2"..
	defb 011h,033h,013h,011h,012h,013h,013h,021h,013h,033h,013h,011h,083h,013h,001h,021h	; 7f4e  .3.....!.3.....!
	defb 083h,013h,004h,033h,022h,023h,063h,083h,0bbh,001h,066h,084h,0bbh,004h,066h,0bbh	; 7f5e  ...3"#c...f...f.
	defb 0bbh,066h,084h,0bbh,006h,066h,0bbh,0bbh,031h,033h,022h,083h,0bbh,00ah,066h,0bbh	; 7f6e  .f...f..13"...f.
	defb 0bbh,066h,0bbh,0bbh,066h,0bbh,0bbh,066h,083h,0bbh,002h,013h,01bh,083h,0bbh,001h	; 7f7e  .f..f..f........
	defb 066h,084h,0bbh,001h,066h,083h,0bbh,008h,0b1h,031h,023h,06bh,066h,0bbh,0bbh,066h	; 7f8e  f...f....1#kf..f
	defb 084h,0bbh,006h,066h,0bbh,0bbh,061h,033h,022h,085h,0bbh,007h,066h,0bbh,0bbh,022h	; 7f9e  ...f..a3"...f.."
	defb 022h,011h,016h,084h,066h,002h,022h,021h,086h,0bbh,001h,023h,083h,022h,001h,023h	; 7fae  "...f."!...#.".#
	defb 084h,022h,020h,023h,033h,033h,022h,032h,033h,022h,022h,032h,032h,023h,022h,032h	; 7fbe  ." #33"23""22#"2
	defb 033h,022h,022h,032h,032h,023h,023h,032h,023h,022h,022h,033h,0bbh,0b6h,0bbh,0bbh	; 7fce  3""22##2#""3....
	defb 0b6h,06bh,0b6h,08ah,0bbh,00bh,0b6h,0b6h,033h,013h,022h,0b6h,06bh,0bbh,0bbh,0b6h	; 7fde  .k......3.".k...
	defb 06bh,084h,0bbh,00bh,0b6h,06bh,0bbh,0bbh,0b6h,06bh,032h,033h,06bh,0b6h,06bh,086h	; 7fee  k....k...k23k.k.
	defb 0bbh,00ah	; 7ffe
