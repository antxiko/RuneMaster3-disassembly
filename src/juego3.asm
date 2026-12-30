; ==========================================================================
; Rune Master III - la partida, disco 3 (disco 3, sector 010, se ejecuta en 4000)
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
l4711h:	equ 0x04711
l682fh:	equ 0x0682f

; ======================================================================
; CODIGO 0x4000..0x4531  (1329 bytes)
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
	call carga_la_musica		;4030   ; los chips que ha encontrado
	call 0c803h		;4033   ; la vuelve a poner
	ld a,0feh		;4036   ; dos cuadros
	call 0c839h		;4038   ; espera: A vale 256 menos los cuadros
	call con_sprites		;403b
	ld ix,0d000h		;403e   ; de cada jugador, con que numero de heroe juega
	ld hl,062fch		;4042   ; el orden de los cuatro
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
	ld b,002h		;4063   ; sectores 591 y 592
	xor a			;4065
	call 0c103h		;4066   ; lee B sectores desde el HL en DE
	call 0c85dh		;4069   ; pone la RAM donde esta la BIOS
	ld hl,0d108h		;406c   ; las casillas de sucesos, como estaban al guardar
	ld de,05738h		;406f   ; que pasa en cada casilla
	ld bc,00140h		;4072
	ldir		;4075   ; 320 bytes
	jr L_407F		;4077
L_4079:
	ld hl,00001h		;4079   ; el primer dia
	ld (0d106h),hl		;407c   ; que dia es
L_407F:
	call pon_el_dia		;407f
	call pinta_a_los_cuatro		;4082   ; abajo
	ld ix,07349h		;4085   ; los colores de la partida
	call prepara_los_sepias		;4089
	ld hl,07349h		;408c   ; los colores de la partida
	call 0c830h		;408f   ; sube los colores desde lo que haya hasta los de HL
	ld a,003h		;4092   ; musica del mapa
	call 0c872h		;4094   ; toca lo que diga A y, si es musica, la apunta
L_4097:
	xor a			;4097   ; los textos comunes
	call pon_los_textos		;4098
	ld a,(0d0f1h)		;409b   ; a quien le toca
	dec a			;409e
	ld de,072d9h		;409f   ; las fichas de los cuatro
	call 0c866h		;40a2   ; HL = la entrada A de la lista de direcciones DE
	call pinta_su_ficha		;40a5   ; su ficha, a D0C0
L_40A8:
	ld a,(0d0c1h)		;40a8   ; que heroe es
	ld (0cfbah),a		;40ab   ; que heroe juega
	ld hl,(0d0d9h)		;40ae   ; donde esta
	call 0c83fh		;40b1   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;40b4   ; pinta el mapa de alrededor
	ld a,(0d0c0h)		;40b7   ; la ficha del que juega: su turno, de 1 a 4
	ld (04daeh),a		;40ba   ; a quien no hay que pintar
	call pinta_a_los_demas		;40bd   ; los otros tres, si se ven
	ld bc,(0d0c0h)		;40c0   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;40c4   ; y el suyo encima
	call 0c85ah		;40c7   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,(0d0e0h)		;40ca   ; turnos que descansa, y lo que gana
	ld b,a			;40cd   ; los cuatro bits de abajo: turnos que le quedan de descanso
	and 00fh		;40ce
	jr z,turno_sin_descanso		;40d0
	ld l,a			;40d2   ; cuantos
	ld h,000h		;40d3
	call numero		;40d5   ; HL en cinco letras, sin ceros delante
	ld a,023h		;40d8   ; texto 23: A [héroe] le quedan [n] turnos de descanso.
	call dice		;40da   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e2h		;40dd   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;40e0   ; bit 5: este turno ya esta visto
	call espera_la_barra		;40e2   ; el ordenador solo hace una pausa
	ld a,(0d0e0h)		;40e5   ; turnos que descansa, y lo que gana
	ld b,a			;40e8
	and 00fh		;40e9
	dec a			;40eb
	jr z,L_40F9		;40ec   ; el ultimo turno de descanso
	ld c,a			;40ee
	ld a,b			;40ef
	and 0f0h		;40f0
	or c			;40f2   ; uno menos
	ld (0d0e0h),a		;40f3   ; turnos que descansa, y lo que gana
	jp acaba_el_turno		;40f6
L_40F9:
	ld (0d0e0h),a		;40f9   ; se acabo el descanso
	ld a,b			;40fc
	and 0f0h		;40fd   ; los cuatro bits de arriba: lo que ganaba por descansar
	jp z,acaba_el_turno		;40ff
	rrca			;4102
	rrca			;4103
	rrca			;4104
	rrca			;4105
	ld hl,0d0c0h		;4106   ; la ficha del que juega: su turno, de 1 a 4
	ld de,(0d0e1h)		;4109   ; que cualidad
	ld d,000h		;410d
	add hl,de			;410f
	add a,(hl)			;4110   ; se le suma
	ld (hl),a			;4111
	jp acaba_el_turno		;4112
turno_sin_descanso:
	ld a,(0d0e2h)		;4115   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 0,a		;4118   ; bit 0: retenido por el rio o por la nieve
	jr z,pide_el_dado		;411a
	ld hl,0d0e2h		;411c   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;411f   ; bit 5: ya esta visto
	ld hl,(0d0e3h)		;4121   ; la rutina que lo retuvo: tira otra vez el dado
	call 0c869h		;4124   ; para llamar a la rutina que diga HL
L_4127:
	ld a,(0d0e2h)		;4127   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 0,a		;412a   ; aviso 0: retenido
	jp nz,acaba_el_turno		;412c   ; sigue sin poder pasar
	ld a,(04713h)		;412f   ; lo que le deja andar
	jp anda_lo_que_salga		;4132
pide_el_dado:
	call 0c80fh		;4135   ; limpia el cuadro de texto
	ld a,020h		;4138   ; texto 20: Le toca a [héroe]. Tira el dado.
	call dice		;413a   ; escribe en el cuadro el texto A de la lista de A800
	xor a			;413d
	ld (06962h),a		;413e   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld (06963h),a		;4141   ; lo que quiere hacer el ordenador
	call 0c86ch		;4144   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,espera_el_dado		;4147   ; el ordenador no mira las teclas
	call 0c86fh		;4149   ; los 30 cuadros que el ordenador espera antes de contestar
	jp piensa_el_ordenador		;414c   ; decide que hacer antes de tirar el dado
espera_el_dado:
	call espera_un_cuadro		;414f
	ld a,(0cf49h)		;4152   ; lo que se acaba de apretar
	bit 5,a		;4155   ; SHIFT: el menu
	jp nz,menu_de_ordenes		;4157   ; SHIFT
	bit 4,a		;415a   ; la barra: tira
	jr nz,tira_el_dado		;415c
	bit 6,a		;415e   ; F1: guardar la partida
	jp nz,guarda_la_partida		;4160
	jp espera_el_dado		;4163
tira_el_dado:
	call 0c80fh		;4166   ; limpia el cuadro de texto
	ld a,001h		;4169   ; un dado
	call echa_los_dados		;416b
L_416E:
	call espera_los_dados		;416e   ; hasta que se paren todos
	call suma_los_dados		;4171
anda_lo_que_salga:
	ld l,a			;4174
	ld de,08048h		;4175   ; las casillas que le quedan, en el cuadro
	call pon_dos_cifras		;4178
	call espera_un_poco		;417b
	call borra_los_dados		;417e   ; quita los dados de la pantalla
	call anda		;4181   ; anda hasta donde haya que parar
	ld a,(06962h)		;4184   ; FF: ha ganado la partida
	cp 0ffh		;4187
	jp z,final		;4189
	call mira_la_casilla		;418c   ; lo que haya en la casilla
	call musica_del_mapa		;418f   ; si no esta puesta ya
	ld a,(04713h)		;4192   ; le quedan pasos: sigue
	or a			;4195
	jr nz,anda_lo_que_salga		;4196
acaba_el_turno:
	ld a,008h		;4198
	ld (049cbh),a		;419a   ; la columna de la cara
	call musica_del_mapa		;419d   ; si no esta puesta ya
	ld a,(0d0e2h)		;41a0   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 5,a		;41a3   ; bit 5: si ya ha habido suceso, no hay encuentro
	jr nz,pasa_el_turno		;41a5
	ld hl,(0d0d9h)		;41a7   ; donde esta
	call 0c83fh		;41aa   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;41ad   ; pinta el mapa de alrededor
	ld a,(0d0c0h)		;41b0   ; la ficha del que juega: su turno, de 1 a 4
	ld (04daeh),a		;41b3   ; a quien no hay que pintar
	call pinta_a_los_demas		;41b6   ; los otros tres, si se ven
	ld bc,(0d0c0h)		;41b9   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;41bd   ; y el suyo encima
	ld hl,073c6h		;41c0   ; la orden que ensena la ventana
	call 0c806h		;41c3   ; da al VDP la orden de 15 bytes de HL
	call encuentro		;41c6   ; un enemigo o un general, al azar
	call musica_del_mapa		;41c9   ; si no esta puesta ya
pasa_el_turno:
	ld hl,0d0e2h		;41cc   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 5,(hl)		;41cf   ; aviso 5: suceso ya visto
	ld a,(0d0f1h)		;41d1   ; la ficha vuelve a su sitio
	dec a			;41d4
	ld de,072d9h		;41d5   ; las fichas de los cuatro
	call 0c866h		;41d8   ; HL = la entrada A de la lista de direcciones DE
	ex de,hl			;41db
	ld hl,0d0c0h		;41dc   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;41df
	ldir		;41e2   ; 48 bytes
	ld hl,0d0f1h		;41e4   ; a quien le toca, de 1 a 4
	ld a,(hl)			;41e7
	cp 004h		;41e8   ; tras el cuarto, un dia mas
	jr z,L_41F0		;41ea
	inc (hl)			;41ec
	jp L_4097		;41ed
L_41F0:
	ld (hl),001h		;41f0
	ld hl,(0d106h)		;41f2   ; que dia es
	inc hl			;41f5
	ld (0d106h),hl		;41f6   ; que dia es
	call pon_el_dia		;41f9
	jp L_4097		;41fc
piensa_el_ordenador:		; Decide que hacer antes de tirar el dado
	ld a,(0d0dch)		;41ff   ; los hombres que puede llevar
	srl a		;4202   ; la cuarta parte de lo que puede llevar
	srl a		;4204
	ld c,a			;4206
	ld a,(0d0c2h)		;4207   ; sus hombres
	cp c			;420a   ; con mas de eso no se preocupa
	jp nc,el_ordenador_y_sus_objetos		;420b
	ld hl,0d0d1h		;420e   ; sus objetos
	ld b,008h		;4211
	ld c,004h		;4213   ; los tres primeros curan
L_4215:
	ld a,(hl)			;4215
	or a			;4216
	jr z,L_421C		;4217
	cp c			;4219
	jr c,L_422C		;421a
L_421C:
	inc hl			;421c   ; el siguiente hueco
	djnz L_4215		;421d
	ld a,(0d0c3h)		;421f   ; sin pildoras: si le llega para la tactica que cura
	cp 028h		;4222
	jp c,tira_el_dado		;4224
	ld hl,06963h		;4227   ; lo que quiere hacer el ordenador
	set 3,(hl)		;422a   ; que use la tactica que cura
L_422C:
	ld hl,06963h		;422c   ; lo que quiere hacer el ordenador
	set 0,(hl)		;422f   ; que se cure con un objeto
	jp menu_de_ordenes		;4231   ; SHIFT
cura_la_enfermedad:
	ld hl,0d0d1h		;4234   ; su arma
	ld b,008h		;4237
	ld c,003h		;4239   ; solo valen las dos primeras pildoras
	jr L_4215		;423b
el_ordenador_y_sus_objetos:
	call 0c84eh		;423d   ; un numero al azar de 0 a 255, en A
	cp 020h		;4240   ; una de cada ocho veces
	jp c,mira_que_lleva		;4242
	ld a,(0d0e2h)		;4245   ; bit 1: enfermo
	bit 1,a		;4248   ; aviso 1: enfermo
	jr nz,cura_la_enfermedad		;424a
	jp tira_el_dado		;424c
mira_que_lleva:
	ld a,005h		;424f   ; 5: la carta secreta
	call lo_lleva		;4251   ; Z si el objeto A esta entre los ocho suyos
	jr z,usa_la_carta		;4254
	ld a,006h		;4256   ; 6: el caballo veloz
	call lo_lleva		;4258   ; Z si el objeto A esta entre los ocho suyos
	jr z,L_4274		;425b
	ld a,007h		;425d   ; 7: el libro de Sun Wu
	call lo_lleva		;425f   ; Z si el objeto A esta entre los ocho suyos
	jr z,L_427C		;4262
	ld a,(0d0c3h)		;4264   ; sus MP
	cp 028h		;4267
	jp c,tira_el_dado		;4269
	ld hl,06963h		;426c   ; lo que quiere hacer el ordenador
	set 3,(hl)		;426f   ; que use la tactica que cura
	jp menu_de_ordenes		;4271   ; SHIFT
L_4274:
	ld hl,06963h		;4274   ; lo que quiere hacer el ordenador
	set 1,(hl)		;4277   ; que mande la carta
	jp menu_de_ordenes		;4279   ; SHIFT
L_427C:
	ld hl,06963h		;427c   ; lo que quiere hacer el ordenador
	set 2,(hl)		;427f   ; que use el caballo
	jp menu_de_ordenes		;4281   ; SHIFT
usa_la_carta:
	ld a,(0d0e6h)		;4284   ; cuantos generales tiene
	cp 005h		;4287   ; con cinco generales no cabe otro
	jp z,tira_el_dado		;4289
	ld a,003h		;428c
	ld (06963h),a		;428e   ; lo que quiere hacer el ordenador
	jp menu_de_ordenes		;4291   ; SHIFT
lo_lleva:		; Z si el objeto A esta entre los ocho suyos
	ld hl,0d0d1h		;4294   ; su arma
	ld bc,00008h		;4297
	cpir		;429a
	ret			;429c
espera_un_cuadro:
	ld hl,0cf54h		;429d   ; la interrupcion la pone a 0
	ld (hl),001h		;42a0
L_42A2:
	ld a,(hl)			;42a2   ; la interrupcion lo pone a 0
	or a			;42a3
	jr nz,L_42A2		;42a4
	ret			;42a6
guarda_la_partida:
	ld a,014h		;42a7   ; ruido de aceptar
	call 0c872h		;42a9   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;42ac   ; limpia el cuadro de texto
	ld hl,072e1h		;42af   ; «Guardas?»
	call 0c851h		;42b2   ; escribe el texto de HL en el cuadro
	ld a,(0cfb1h)		;42b5   ; la respuesta: 0 si, 1 no
	or a			;42b8   ; dijo que no
	jr z,L_42C1		;42b9
	call 0c80fh		;42bb   ; limpia el cuadro de texto
	jp pide_el_dado		;42be
L_42C1:
	ld a,001h		;42c1   ; que se vuelva a mirar el disco
	ld (056ech),a		;42c3   ; 1: en 8000 estan los generales y no la ciudad
	ld hl,05738h		;42c6   ; las casillas de sucesos van con la partida
	ld de,0d108h		;42c9   ; lo que se guarda de las casillas
	ld bc,00140h		;42cc
	ldir		;42cf   ; 320 bytes
mete_el_disco:
	call 0c80fh		;42d1   ; limpia el cuadro de texto
	ld hl,00000h		;42d4   ; sector 000
	ld b,001h		;42d7   ; 1 sectores
	call 0c80ch		;42d9   ; B sectores desde el HL, a 8000
	ld hl,(08003h)		;42dc   ; el nombre del disco
	xor a			;42df   ; 72 33: el principio del nombre del disco, «r31»
	ld de,03372h		;42e0
	sbc hl,de		;42e3
	jr nz,disco_equivocado		;42e5
	ld a,(08005h)		;42e7   ; el numero del disco
	cp 033h		;42ea   ; el disco de esta historia es el 3
	jr nz,disco_equivocado		;42ec
	call 00f87h		;42ee   ; calla
	call 0c800h		;42f1   ; sin interrupcion mientras escribe
	call 0c860h		;42f4   ; vuelve a poner la BIOS
	ld hl,0d000h		;42f7   ; las fichas de los cuatro
	ld de,00591h		;42fa   ; los dos sectores de la partida guardada
	ld b,002h		;42fd   ; sectores 591 y 592
	xor a			;42ff
	call 0c106h		;4300   ; escribe B sectores
	jr c,L_4325		;4303   ; si falla la escritura, lo dice
	call 0c85dh		;4305   ; pone la RAM donde esta la BIOS
	call 0c803h		;4308   ; la vuelve a poner
	call 0c80fh		;430b   ; limpia el cuadro de texto
	ld a,003h		;430e   ; musica del mapa
	call 0c872h		;4310   ; toca lo que diga A y, si es musica, la apunta
	jp pide_el_dado		;4313
disco_equivocado:
	call 0c80fh		;4316   ; limpia el cuadro de texto
	ld hl,07310h		;4319   ; «Mete el disco»
	call 0c851h		;431c   ; escribe el texto de HL en el cuadro
	call espera_la_barra		;431f   ; el ordenador solo hace una pausa
	jp mete_el_disco		;4322
L_4325:
	call 0c85dh		;4325   ; pone la RAM donde esta la BIOS
	call 0c803h		;4328   ; la vuelve a poner
	ld hl,072ech		;432b   ; «Quita la proteccion»
	call 0c851h		;432e   ; escribe el texto de HL en el cuadro
	call espera_la_barra		;4331   ; el ordenador solo hace una pausa
	jp mete_el_disco		;4334
interrupcion:		; Con la RAM en la pagina 0
	di			;4337   ; guarda todos los registros
	push hl			;4338
	push de			;4339
	push bc			;433a
	push af			;433b
	exx			;433c
	ex af,af'			;433d
	push hl			;433e
	push de			;433f
	push bc			;4340   ; tambien los registros de reserva
	push af			;4341   ; los de indice tambien
	push iy		;4342
	push ix		;4344
	jr cada_cuadro		;4346
interrupcion_con_la_bios:		; La llama el gancho FD9A
	pop hl			;4348   ; la direccion de vuelta a la BIOS sobra
	di			;4349
cada_cuadro:
	ld bc,(00006h)		;434a   ; puerto de lectura del VDP
	inc c			;434e   ; el estado 0: quita el aviso
	in a,(c)		;434f
	ld a,(07286h)		;4351   ; 1: la interrupcion parte la pantalla
	or a			;4354
	jp z,L_439E		;4355
	ld b,001h		;4358   ; estado 1
	out (c),b		;435a
	ld b,08fh		;435c   ; registro 15: el estado 1
	out (c),b		;435e
	in a,(c)		;4360   ; su bit 0: el aviso de linea
	ld b,000h		;4362   ; estado 0
	out (c),b		;4364
	ld b,08fh		;4366   ; registro 15: que estado se lee
	out (c),b		;4368
	ei			;436a
	bit 0,a		;436b   ; cual de los dos avisos ha sido
	jr z,L_439E		;436d
	ld bc,(00007h)		;436f   ; puerto de escritura del VDP
	inc c			;4373
	ld a,(0ffe7h)		;4374   ; copia del registro 8 del VDP
	or 002h		;4377
	out (c),a		;4379
	ld a,088h		;437b   ; registro 8: sprites
	out (c),a		;437d
	ld a,03fh		;437f
	out (c),a		;4381
	ld a,082h		;4383   ; registro 2: que pagina se ensena
	out (c),a		;4385
	ld a,(07288h)		;4387   ; la linea del texto
	out (c),a		;438a
	ld a,097h		;438c   ; registro 23: por que linea empieza la pantalla
	out (c),a		;438e
	ld a,(0f3dfh)		;4390   ; copia del registro 0 del VDP
	and 0efh		;4393
	out (c),a		;4395
	ld a,080h		;4397   ; registro 0: modo de pantalla
	out (c),a		;4399
	jp fin_de_la_interrupcion		;439b
L_439E:
	ld bc,(00007h)		;439e   ; puerto de escritura del VDP
	inc c			;43a2
	ld a,(0ffe7h)		;43a3   ; copia del registro 8 del VDP
	and 0fdh		;43a6
	out (c),a		;43a8
	ld a,088h		;43aa   ; registro 8: sprites
	out (c),a		;43ac
	ld a,(0728ch)		;43ae   ; la primera
	out (c),a		;43b1
	ld a,082h		;43b3   ; registro 2: que pagina se ensena
	out (c),a		;43b5
	ld a,(0728ah)		;43b7   ; lo mismo, el byte alto
	out (c),a		;43ba
	ld a,097h		;43bc   ; registro 23: por que linea empieza la pantalla
	out (c),a		;43be
	ld a,(07286h)		;43c0   ; 1: la interrupcion parte la pantalla
	or a			;43c3
	jp z,L_43D2		;43c4
	ld a,(0f3dfh)		;43c7   ; copia del registro 0 del VDP
	or 010h		;43ca
	out (c),a		;43cc
	ld a,080h		;43ce   ; registro 0: modo de pantalla
	out (c),a		;43d0
L_43D2:
	ld hl,0cf53h		;43d2   ; las cuentas de los cuadros
	inc (hl)			;43d5
	ld a,(06c02h)		;43d6   ; los dados que haya rodando
	or a			;43d9
	call nz,pinta_los_dados		;43da
	ld a,(0cf4dh)		;43dd   ; si hay colores nuevos
	or a			;43e0   ; solo si han cambiado
	call nz,0c836h		;43e1   ; pasa al VDP los colores de D670
	call 0c82ah		;43e4   ; los mandos
	ld a,(0cf49h)		;43e7   ; F2: sin animaciones
	bit 7,a		;43ea   ; F2
	jr z,L_43F6		;43ec
	ld a,(0cf55h)		;43ee   ; 1: sin animaciones (F2)
	xor 001h		;43f1
	ld (0cf55h),a		;43f3   ; 1: sin animaciones (F2)
L_43F6:
	ld a,(00000h)		;43f6   ; si en 0000 no esta la BIOS
	cp 0f3h		;43f9
	jr z,fin_del_cuadro		;43fb
	ld a,(0cf37h)		;43fd   ; o si no se puede llamar
	cp 0ffh		;4400
	call nz,00100h		;4402   ; un cuadro de musica
fin_del_cuadro:
	xor a			;4405   ; ya ha pasado el cuadro
	ld (0cf54h),a		;4406   ; la interrupcion la pone a 0
fin_de_la_interrupcion:
	pop ix		;4409   ; los devuelve, en el orden contrario
	pop iy		;440b
	pop af			;440d   ; y los devuelve en el orden contrario
	pop bc			;440e
	pop de			;440f   ; los de reserva
	pop hl			;4410
	ex af,af'			;4411
	exx			;4412   ; los de reserva
	pop af			;4413   ; los de reserva
	pop bc			;4414
	pop de			;4415
	pop hl			;4416
	ei			;4417
	ret			;4418
enciende_la_pantalla:
	ld a,(0f3e0h)		;4419   ; copia del registro 1 del VDP
	or 040h		;441c   ; enciende
	jr escribe_r1		;441e
apaga_la_pantalla:
	ld a,(0f3e0h)		;4420   ; copia del registro 1 del VDP
	and 0bfh		;4423   ; apaga
	jr escribe_r1		;4425
con_sprites:
	call enciende_la_pantalla		;4427
	jp activa_los_sprites		;442a
apaga_la_pantalla_y_los_sprites:		; Nadie la llama
	call apaga_la_pantalla		;442d
	jp quita_los_sprites		;4430
escribe_r1:
	ld e,081h		;4433   ; registro 1
	ld (0f3e0h),a		;4435   ; copia del registro 1 del VDP
escribe_el_registro:
	di			;4438
	ld bc,(00007h)		;4439   ; puerto de escritura del VDP
	inc c			;443d
	out (c),a		;443e
	out (c),e		;4440
	ei			;4442
	ret			;4443
activa_los_sprites:
	ld a,(0ffe7h)		;4444   ; copia del registro 8 del VDP
	and 0fdh		;4447
	jr escribe_r8		;4449
quita_los_sprites:
	ld a,(0ffe7h)		;444b   ; copia del registro 8 del VDP
	or 002h		;444e
escribe_r8:
	ld (0ffe7h),a		;4450   ; copia del registro 8 del VDP
	ld e,088h		;4453
	jp escribe_el_registro		;4455
dice:		; Escribe en el cuadro el texto A de la lista de A800
	ld de,(0a800h)		;4458   ; los textos: primero, la lista
	call 0c866h		;445c   ; HL = la entrada A de la lista de direcciones DE
	jp 0c851h		;445f   ; escribe el texto de HL en el cuadro
dice_en:		; Igual, en la columna E y la linea D
	push de			;4462
	ld de,(0a800h)		;4463   ; los textos: primero, la lista
	call 0c866h		;4467   ; HL = la entrada A de la lista de direcciones DE
	pop de			;446a
	jp 0c854h		;446b   ; escribe el texto de HL en la columna E y la linea D
borra_los_dados:		; Las seis fichas de los dados, a cero
	ld hl,0d200h		;446e   ; las fichas de los dados o de las estrellas
	ld de,0d201h		;4471
	ld bc,0005fh		;4474
	ld (hl),000h		;4477
	ldir		;4479
	ld a,001h		;447b
	ld (06c02h),a		;447d   ; 1: hay dados que pintar
	ret			;4480
byte_de_la_tabla:		; A = el byte E de la tabla HL
	ld d,000h		;4481
	add hl,de			;4483
	ld a,(hl)			;4484
	ret			;4485
musica_del_mapa:		; Si no esta puesta ya
	ld a,(0cf37h)		;4486   ; la musica que suena
	cp 003h		;4489
	ret z			;448b
L_448C:
	call 00f87h		;448c   ; calla
	ld a,003h		;448f
	ld (0cf37h),a		;4491   ; la musica que suena
	jp 00fc3h		;4494   ; toca lo que diga A
espera_un_poco:
	call 0c86ch		;4497   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_44A1		;449a
	ld a,(0cf55h)		;449c   ; con F2, no
	or a			;449f
	ret nz			;44a0
L_44A1:
	ld a,0ech		;44a1   ; veinte cuadros
	jp 0c839h		;44a3   ; espera: A vale 256 menos los cuadros
mira_el_mapa:		; Con las flechas se pasea por todo el mapa
	call 0c80fh		;44a6   ; limpia el cuadro de texto
	ld a,001h		;44a9   ; que se pinte tambien al que juega
	ld (04533h),a		;44ab   ; 1: se esta mirando el mapa
	ld hl,(0d0d9h)		;44ae   ; en que casilla esta
L_44B1:
	ld (04531h),hl		;44b1   ; donde mira
	ld (0cf5dh),hl		;44b4   ; el centro de la ventana
	call 0c83fh		;44b7   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;44ba   ; pinta las 7 por 7 baldosas de D6B0
	call pinta_a_los_demas		;44bd   ; A cada uno, si cae dentro de la ventana
	ld hl,073c6h		;44c0   ; la orden que ensena la ventana
	call 0c806h		;44c3   ; da al VDP la orden de 15 bytes de HL
pasea:
	call espera_un_cuadro		;44c6
	ld a,(0cf48h)		;44c9   ; lo que esta apretado
	bit 5,a		;44cc   ; SHIFT: vuelve al menu
	jp nz,deja_de_mirar		;44ce
	call mueve_la_vista		;44d1   ; con acarreo si se ha movido
	jr c,L_44B1		;44d4
	jr pasea		;44d6
mueve_la_vista:		; Con acarreo si se ha movido
	bit 0,a		;44d8   ; arriba
	jr nz,vista_arriba		;44da
	bit 1,a		;44dc   ; abajo
	jr nz,vista_abajo		;44de
	bit 2,a		;44e0   ; izquierda
	jr nz,vista_izquierda		;44e2
	bit 3,a		;44e4   ; derecha
	jr nz,vista_derecha		;44e6
L_44E8:
	xor a			;44e8   ; nada: sin acarreo
	ret			;44e9
vista_arriba:
	ld de,0ffe0h		;44ea   ; una fila son 32 casillas
	jr vista_nueva		;44ed
vista_abajo:
	ld de,00020h		;44ef
	jr vista_nueva		;44f2
vista_izquierda:
	ld a,(04531h)		;44f4   ; la casilla que se mira
	and 01fh		;44f7
	cp 003h		;44f9   ; el borde del mapa
	jr z,L_44E8		;44fb
	ld de,0ffffh		;44fd   ; las subranuras
	jr vista_nueva		;4500
vista_derecha:
	ld a,(04531h)		;4502   ; la casilla que se mira
	and 01fh		;4505
	cp 01ch		;4507   ; el borde del mapa
	jr z,L_44E8		;4509
	ld de,00001h		;450b
vista_nueva:
	ld hl,(04531h)		;450e   ; la casilla que se mira
	add hl,de			;4511
	ld a,h			;4512
	or a			;4513   ; las tres primeras filas no se ensenan
	jr nz,L_451D		;4514
	ld a,l			;4516
	and 0f0h		;4517
	cp 060h		;4519
	jr c,L_44E8		;451b
L_451D:
	cp 00bh		;451d   ; el mapa de esta tiene mas filas todavia
	jr nz,L_4528		;451f
	ld a,l			;4521
	and 0f0h		;4522
	cp 0a0h		;4524
	jr nc,L_44E8		;4526
L_4528:
	scf			;4528   ; que se mueva
	ret			;4529
deja_de_mirar:
	xor a			;452a
	ld (04533h),a		;452b   ; 1: se esta mirando el mapa
	jp L_40A8		;452e

; ----------------------------------------------------------------------
; DATOS la_casilla_que_se_mira: La casilla que se mira
;   0x4531..0x4533  (2 bytes)
DATA_la_casilla_que_se_mira:
	defb 000h,000h	; 4531

; ----------------------------------------------------------------------
; DATOS 1_se_esta_mirando_el_mapa: 1: se esta mirando el mapa
;   0x4533..0x4534  (1 bytes)
DATA_4533:
	defb 000h	; 4533

; ======================================================================
; CODIGO 0x4534..0x4584  (80 bytes)
; ======================================================================


pinta_a_los_cuatro:		; Abajo: el nombre y los hombres de cada uno
	ld a,(0d0f1h)		;4534   ; a quien le toca, de 1 a 4
	ld (04584h),a		;4537   ; un cero
	ld a,001h		;453a
	ld (0d0f1h),a		;453c   ; a quien le toca, de 1 a 4
L_453F:
	ld a,(0d0f1h)		;453f   ; a quien le toca, de 1 a 4
	dec a			;4542
	ld l,030h		;4543
	call 0c84bh		;4545   ; A por L, en DE
	ld hl,0d000h		;4548   ; su ficha
	add hl,de			;454b
	ld de,0d0c0h		;454c   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;454f
	ldir		;4552   ; 48 bytes
	call pon_los_hombres_abajo		;4554
	ld a,(0d0c1h)		;4557   ; que heroe es
	ld de,073e4h		;455a   ; los nombres de los heroes
	call 0c866h		;455d   ; HL = la entrada A de la lista de direcciones DE
	push hl			;4560
	ld l,030h		;4561
	ld a,(0d0f1h)		;4563   ; a quien le toca, de 1 a 4
	dec a			;4566
	call 0c84bh		;4567   ; A por L, en DE
	ld a,e			;456a   ; 48 puntos cada uno
	add a,040h		;456b
	ld e,a			;456d
	ld d,0a8h		;456e
	pop hl			;4570
	call 0c854h		;4571   ; escribe el texto de HL en la columna E y la linea D
	ld hl,0d0f1h		;4574   ; a quien le toca, de 1 a 4
	ld a,(hl)			;4577
	cp 004h		;4578
	jr z,deja_el_turno		;457a
	inc (hl)			;457c
	jr L_453F		;457d
deja_el_turno:
	ld a,(04584h)		;457f   ; un cero
	ld (hl),a			;4582
	ret			;4583

; ----------------------------------------------------------------------
; DATOS un_cero: Un cero
;   0x4584..0x4585  (1 bytes)
DATA_un_cero:
	defb 000h	; 4584

; ======================================================================
; CODIGO 0x4585..0x45fb  (118 bytes)
; ======================================================================


grises_a_mano:		; Nadie llega: escribe un gris de verdad, el mismo valor en los tres colores
	ld iy,07379h		;4585   ; los colores del dibujo, en sepia
	ld b,010h		;4589
un_gris_a_mano:
	call luz_de_un_color		;458b   ; lo claro que se ve
	ld (iy+001h),h		;458e   ; el verde
	ld a,h			;4591   ; el mismo valor
	rlca			;4592   ; cuatro bits a la izquierda: el rojo
	rlca			;4593
	rlca			;4594
	rlca			;4595
	or h			;4596   ; y el azul
	ld (iy+000h),a		;4597
	inc iy		;459a
	inc iy		;459c
	djnz un_gris_a_mano		;459e
	ret			;45a0
luz_de_un_color:		; Lo claro que se ve: 28 partes de azul, 77 de rojo y 151 de verde
	ld a,(ix+000h)		;45a1
	and 007h		;45a4   ; el azul
	ld l,01ch		;45a6   ; 28
	call 0c84bh		;45a8   ; A por L, en DE
	ld (045fbh),de		;45ab   ; lo claro que se ve el color
	ld a,(ix+000h)		;45af   ; el rojo
	and 070h		;45b2
	rrca			;45b4
	rrca			;45b5
	rrca			;45b6
	rrca			;45b7
	ld l,04dh		;45b8   ; 77
	call 0c84bh		;45ba   ; A por L, en DE
	ld hl,(045fbh)		;45bd   ; lo claro que se ve el color
	add hl,de			;45c0
	ld (045fbh),hl		;45c1   ; lo claro que se ve el color
	ld a,(ix+001h)		;45c4   ; el verde
	and 007h		;45c7
	ld l,097h		;45c9   ; 151
	call 0c84bh		;45cb   ; A por L, en DE
	ld hl,(045fbh)		;45ce   ; lo claro que se ve el color
	add hl,de			;45d1
	ld (045fbh),hl		;45d2   ; lo claro que se ve el color
	inc ix		;45d5
	inc ix		;45d7
	ret			;45d9
prepara_los_sepias:		; De los dieciseis colores del juego, los tonos sepia que les tocan; para el final
	ld iy,07379h		;45da   ; donde quedan
	ld b,010h		;45de   ; dieciseis colores
un_sepia:
	call luz_de_un_color		;45e0   ; lo claro que se ve
	ld l,h			;45e3   ; de 0 a 7, segun lo claro que sea
	ld h,000h		;45e4
	add hl,hl			;45e6
	ld de,07369h		;45e7   ; los tonos sepia
	add hl,de			;45ea
	ld e,(hl)			;45eb
	inc hl			;45ec
	ld d,(hl)			;45ed
	ld (iy+000h),e		;45ee   ; su turno
	inc iy		;45f1
	ld (iy+000h),d		;45f3   ; su turno
	inc iy		;45f6
	djnz un_sepia		;45f8
	ret			;45fa

; ----------------------------------------------------------------------
; DATOS lo_claro_que_se_ve_el_color: Lo claro que se ve el color
;   0x45fb..0x45fd  (2 bytes)
DATA_lo_claro_que_se_ve_el_color:
	defb 000h,000h	; 45fb

; ======================================================================
; CODIGO 0x45fd..0x466b  (110 bytes)
; ======================================================================


carga_la_musica:
	ld hl,048a9h		;45fd   ; las dos ultimas cifras
	ld (0cfbfh),hl		;4600   ; las cifras del numero
	ld hl,04d73h		;4603
	ld (0cfa9h),hl		;4606   ; que hace el ordenador ante un si o no
	ld hl,073e4h		;4609   ; el de «vacio»
	ld (0cfbdh),hl		;460c   ; los nombres de los cuatro heroes
	call borra_los_dados		;460f   ; los chips que ha encontrado
	ld hl,0d670h		;4612   ; los colores que se estan viendo
	ld de,0d671h		;4615
	ld bc,0001fh		;4618
	ld (hl),000h		;461b
	ldir		;461d
	ld a,001h		;461f
	ld (0cf4dh),a		;4621   ; 1: hay colores que pasar al VDP
	ld hl,0006ah		;4624   ; el programa de sonido de este disco
	ld b,018h		;4627   ; 24 sectores
	call 0c80ch		;4629   ; 26 sectores
	ld hl,08000h		;462c   ; las casillas de sucesos van con la partida
	ld de,00100h		;462f
	ld bc,03400h		;4632   ; de 8000 a 0100, a la pagina 0
	ldir		;4635   ; de 8000 a 0100
	call 0c860h		;4637   ; vuelve a poner la BIOS
	xor a			;463a
	call que_chips_hay		;463b   ; que mire que chips hay
	push af			;463e
	call 0c85dh		;463f   ; pone la RAM donde esta la BIOS
	pop af			;4642
	call 00eb7h		;4643   ; prepara el programa de sonido
	ret			;4646
colores_de_las_estrellas:		; Prepara los colores de los sprites: B juegos de 64 bytes desde DE
	ld hl,0f800h		;4647   ; la tabla de colores de los sprites
	ld (0466bh),hl		;464a   ; por que sprite va
	ld (0466dh),de		;464d   ; de donde salen los colores
un_juego_de_colores:
	push bc			;4651
	ld hl,(0466dh)		;4652   ; de donde salen los colores
	ld de,(0466bh)		;4655   ; por que sprite va
	ld bc,00040h		;4659   ; 64 bytes
	call 0c815h		;465c   ; igual, a la segunda mitad (10000 en adelante)
	ld a,(0466bh)		;465f   ; por que sprite va
	add a,040h		;4662   ; los sprites siguientes
	ld (0466bh),a		;4664   ; por que sprite va
	pop bc			;4667
	djnz un_juego_de_colores		;4668
	ret			;466a

; ----------------------------------------------------------------------
; DATOS por_que_sprite_va: Por que sprite va
;   0x466b..0x466d  (2 bytes)
DATA_por_que_sprite_va:
	defb 000h,000h	; 466b

; ----------------------------------------------------------------------
; DATOS de_donde_salen_los_colores: De donde salen los colores
;   0x466d..0x466f  (2 bytes)
DATA_de_donde_salen_los_colores:
	defb 000h,000h	; 466d

; ======================================================================
; CODIGO 0x466f..0x4712  (163 bytes)
; ======================================================================


echa_los_dados:		; A = cuantos
	ld (04712h),a		;466f   ; cuantos dados
	ld hl,0d200h		;4672   ; fuera los que hubiera
	ld de,00010h		;4675   ; de 16 en 16 bytes
	ld (04715h),hl		;4678   ; la ficha del dado
	ld b,006h		;467b
L_467D:
	ld (hl),000h		;467d   ; sin dado
	add hl,de			;467f
	djnz L_467D		;4680
	ld hl,0d200h		;4682   ; las fichas de los dados o de las estrellas
	exx			;4685
	ld hl,04717h		;4686   ; como sale cada dado: columna, linea, suelo y velocidades
	ld b,a			;4689
pon_un_dado:
	ld a,(hl)			;468a   ; la forma de tirarlo de este dado
	ld (07331h),a		;468b
	inc hl			;468e
	ld a,(hl)			;468f
	ld (07333h),a		;4690
	inc hl			;4693
	ld a,(hl)			;4694   ; linea y columna de salida
	ld (07338h),a		;4695   ; su suelo
	inc hl			;4698
	ld e,(hl)			;4699
	inc hl			;469a
	ld d,(hl)			;469b
	ld (07334h),de		;469c   ; velocidad de lado
	inc hl			;46a0
	ld e,(hl)			;46a1
	inc hl			;46a2
	ld d,(hl)			;46a3
	ld (07336h),de		;46a4   ; velocidad de arriba abajo
	inc hl			;46a8
	exx			;46a9
	ld hl,0732eh		;46aa   ; la ficha de un dado, al salir
	ld de,(04715h)		;46ad   ; la ficha del dado
	ld bc,00010h		;46b1   ; dieciseis bytes de ficha
	ldir		;46b4   ; 16 bytes
	ld hl,(04715h)		;46b6   ; la ficha del dado
	ld de,00010h		;46b9   ; la ficha siguiente
	add hl,de			;46bc
	ld (04715h),hl		;46bd   ; la ficha del dado
	exx			;46c0
	djnz pon_un_dado		;46c1
	exx			;46c3
	ld a,(0cf53h)		;46c4   ; mezcla el azar con los cuadros que han pasado
	ld hl,0cfach		;46c7   ; la semilla del azar
	add a,(hl)			;46ca
	inc hl			;46cb
	ld c,(hl)			;46cc
	ld (hl),a			;46cd
	dec hl			;46ce
	ld (hl),c			;46cf
	ld a,01bh		;46d0   ; ruido del dado
	jp 0c872h		;46d2   ; toca lo que diga A y, si es musica, la apunta
espera_los_dados:		; Hasta que se paren todos
	call espera_un_cuadro		;46d5
	call mueve_los_dados		;46d8
	ld hl,0d200h		;46db   ; las fichas de los dados o de las estrellas
	ld de,00010h		;46de
	ld bc,(l4711h)		;46e1
L_46E5:
	ld a,(hl)			;46e5   ; 2: parado
	cp 002h		;46e6
	jr nz,espera_los_dados		;46e8
	add hl,de			;46ea   ; el dado siguiente
	djnz L_46E5		;46eb
	ret			;46ed
suma_los_dados:
	ld hl,0d200h		;46ee   ; las fichas de los dados o de las estrellas
	ld de,0000fh		;46f1
	ld bc,(l4711h)		;46f4
	ld c,000h		;46f8
L_46FA:
	ld a,(hl)			;46fa
	cp 002h		;46fb
	jr nz,L_470D		;46fd
	inc hl			;46ff
	ld a,(hl)			;4700   ; la cara, de 0 a 11
	cp 006h		;4701
	jr c,L_4707		;4703   ; las caras de 6 a 11 son las mismas con el dado girado
	sub 006h		;4705
L_4707:
	inc a			;4707   ; cada una vale uno mas
	add a,c			;4708
	ld c,a			;4709
	add hl,de			;470a
	djnz L_46FA		;470b
L_470D:
	ld a,c			;470d
	ld (04713h),a		;470e   ; lo que ha salido, o los pasos que quedan
L_4711:
	ret			;4711

; ----------------------------------------------------------------------
; DATOS cuantos_dados: Cuantos dados
;   0x4712..0x4713  (1 bytes)
DATA_cuantos_dados:
	defb 000h	; 4712

; ----------------------------------------------------------------------
; DATOS lo_que_ha_salido_o_los_pasos: Lo que ha salido, o los pasos que quedan
;   0x4713..0x4714  (1 bytes)
DATA_lo_que_ha_salido_o_los_pasos:
	defb 000h	; 4713

; ----------------------------------------------------------------------
; DATOS los_pasos_que_quedaban: Los pasos que quedaban
;   0x4714..0x4715  (1 bytes)
DATA_los_pasos_que_quedaban:
	defb 000h	; 4714

; ----------------------------------------------------------------------
; DATOS la_ficha_del_dado: La ficha del dado
;   0x4715..0x4717  (2 bytes)
DATA_la_ficha_del_dado:
	defb 000h,000h	; 4715

; ----------------------------------------------------------------------
; DATOS como_sale_cada_dado_columna_linea_suel: Como sale cada dado: columna,
;   linea, suelo y velocidades
;   0x4717..0x4741  (42 bytes)
DATA_como_sale_cada_dado_columna_linea_suel:
	defb 0f8h,090h,070h,080h,0feh,000h,0fch,0f8h,094h,064h,058h,0feh,0a0h,0fbh,0f8h,092h	; 4717  ..p......dX.....
	defb 06ch,0a8h,0feh,0e0h,0fbh,0f8h,08eh,078h,030h,0feh,040h,0fch,0f8h,090h,074h,0d0h	; 4727  l......x0.@...t.
	defb 0feh,020h,0fch,0f8h,094h,068h,008h,0feh,0c0h,0fbh	; 4737  . ...h....

; ======================================================================
; CODIGO 0x4741..0x47fa  (185 bytes)
; ======================================================================


pinta_una_cara:		; La cara de un general son cuatro piezas: pelo, cejas y ojos, nariz y boca
	ld bc,00618h		;4741   ; veinticuatro puntos de ancho, seis por fila
	ld l,000h		;4744
	call donde_esta_la_pieza		;4746   ; de la pieza a su columna y su linea en la lamina
	ld (0480bh),a		;4749   ; su linea
	call por_24		;474c   ; la nariz
	ld (04809h),a		;474f   ; las piezas de los ojos
	exx			;4752   ; el pelo o el gorro
	ld hl,04809h		;4753   ; la orden de la primera pieza de la cara
	call 0c806h		;4756   ; da al VDP la orden de 15 bytes de HL
	exx			;4759
	inc de			;475a
	ld bc,00608h		;475b
	ld l,030h		;475e
	call donde_esta_la_pieza		;4760   ; de la pieza a su columna y su linea en la lamina
	ld (0481ah),a		;4763
	call por_16		;4766
	add a,030h		;4769
	ld (04818h),a		;476b   ; las piezas de los ojos
	exx			;476e   ; el pelo o el gorro
	ld hl,04818h		;476f   ; la segunda pieza
	call 0c806h		;4772   ; da al VDP la orden de 15 bytes de HL
	exx			;4775
	inc de			;4776
	ld bc,00904h		;4777
	ld l,048h		;477a
	call donde_esta_la_pieza		;477c   ; de la pieza a su columna y su linea en la lamina
	ld (04829h),a		;477f
	call por_16		;4782   ; la nariz
	ld (04827h),a		;4785   ; las piezas de los ojos
	exx			;4788   ; el pelo o el gorro
	ld hl,04827h		;4789   ; la tercera
	call 0c806h		;478c   ; da al VDP la orden de 15 bytes de HL
	exx			;478f
	inc de			;4790
	ld bc,0060ah		;4791
	ld l,050h		;4794
	call donde_esta_la_pieza		;4796   ; de la pieza a su columna y su linea en la lamina
	ld (04838h),a		;4799
	call por_24		;479c   ; la nariz
	ld (04836h),a		;479f   ; las piezas de los ojos
	exx			;47a2   ; la boca y la barba
	ld hl,04836h		;47a3   ; la cuarta
	call 0c806h		;47a6   ; da al VDP la orden de 15 bytes de HL
	exx			;47a9
	ret			;47aa
donde_esta_la_pieza:		; De la pieza a su columna y su linea en la lamina
	ld a,(de)			;47ab
	cp b			;47ac   ; cabe en esta fila
	jr c,L_47BE		;47ad
	sub b			;47af   ; una fila menos
	ld h,a			;47b0
	ld a,l			;47b1   ; y una fila mas abajo en la lamina
	add a,c			;47b2
	ld l,a			;47b3
	ld a,h			;47b4
	cp b			;47b5   ; cabe en esta fila
	jr c,L_47BE		;47b6
	sub b			;47b8   ; otra vez, por si era la tercera fila
	ld h,a			;47b9
	ld a,l			;47ba   ; y una fila mas abajo en la lamina
	add a,c			;47bb
	ld l,a			;47bc
	ld a,h			;47bd
L_47BE:
	ld b,a			;47be
	ld a,l			;47bf
	ret			;47c0
por_24:
	ld a,b			;47c1   ; por ocho
	add a,a			;47c2
	add a,a			;47c3
	add a,a			;47c4
	ld c,a			;47c5
	add a,a			;47c6   ; y por tres
	add a,c			;47c7
	ret			;47c8
por_16:
	ld a,b			;47c9   ; por dos, cuatro veces
	add a,a			;47ca
	add a,a			;47cb
	add a,a			;47cc
	add a,a			;47cd
	ret			;47ce
cuatro_caras:		; Pinta en los marcos la cara B del que juega y la C. No la llama nadie
	ld b,a			;47cf
	ld c,000h		;47d0
	rlca			;47d2
	ld c,a			;47d3
	rlca			;47d4
	add a,c			;47d5
	add a,b			;47d6
	ld (047fch),a		;47d7   ; la linea del dibujo en la lamina
	xor a			;47da
	ld (047fah),a		;47db   ; la orden que cambia una cara
	ld (04800h),a		;47de   ; la mitad que toca
	ld hl,047fah		;47e1   ; la orden que cambia una cara
	call 0c806h		;47e4   ; la mitad de arriba
	ld a,070h		;47e7
	ld (047fah),a		;47e9   ; la orden que cambia una cara
	ld a,038h		;47ec
	ld (04800h),a		;47ee   ; la mitad que toca
	ld hl,047fah		;47f1   ; la orden que cambia una cara
	call 0c806h		;47f4   ; da al VDP la orden de 15 bytes de HL
	jp 0c85ah		;47f7   ; pasa el dibujo que hay preparado a la ventana grande

; ----------------------------------------------------------------------
; DATOS la_orden_que_cambia_una_cara: La orden que cambia una cara
;   0x47fa..0x47fc  (2 bytes)
DATA_la_orden_que_cambia_una_cara:
	defb 000h,000h	; 47fa

; ----------------------------------------------------------------------
; DATOS la_linea_del_dibujo_en_la_lamina: La linea del dibujo en la lamina
;   0x47fc..0x4800  (4 bytes)
DATA_la_linea_del_dibujo_en_la_lamina:
	defb 000h,001h,090h,000h	; 47fc

; ----------------------------------------------------------------------
; DATOS la_mitad_que_toca: La mitad que toca
;   0x4800..0x4809  (9 bytes)
DATA_la_mitad_que_toca:
	defb 000h,002h,070h,000h,038h,000h,000h,000h,0d0h	; 4800  ..p.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_la_primera_pieza_de: La orden de la primera pieza de la
;   cara
;   0x4809..0x480b  (2 bytes)
DATA_la_orden_de_la_primera_pieza_de:
	defb 000h,000h	; 4809

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x480b..0x4818  (13 bytes)
DATA_su_linea:
	defb 000h,002h,054h,000h,020h,000h,018h,000h,016h,000h,000h,000h,0d0h	; 480b  ..T. ........

; ----------------------------------------------------------------------
; DATOS la_segunda_pieza: La segunda pieza
;   0x4818..0x4827  (15 bytes)
DATA_la_segunda_pieza:
	defb 000h,000h,000h,002h,058h,000h,02ch,000h,010h,000h,006h,000h,000h,000h,0d0h	; 4818  ....X.,........

; ----------------------------------------------------------------------
; DATOS la_tercera: La tercera
;   0x4827..0x4836  (15 bytes)
DATA_la_tercera:
	defb 000h,000h,000h,002h,058h,000h,032h,000h,010h,000h,004h,000h,000h,000h,098h	; 4827  ....X.2........

; ----------------------------------------------------------------------
; DATOS la_cuarta: La cuarta
;   0x4836..0x4845  (15 bytes)
DATA_la_cuarta:
	defb 000h,000h,000h,002h,054h,000h,036h,000h,018h,000h,00ah,000h,000h,000h,0d0h	; 4836  ....T.6........

; ======================================================================
; CODIGO 0x4845..0x48a6  (97 bytes)
; ======================================================================


pon_el_dia:
	ld hl,(0d106h)		;4845   ; que dia es
	ld de,0b008h		;4848
	jp pon_cuatro_cifras		;484b
numero_corto:		; L, en letras, en 47C3
	ld h,000h		;484e
numero:		; HL en cinco letras, sin ceros delante
	ld bc,048aah		;4850   ; la ultima cifra
	exx			;4853
	ld b,005h		;4854
L_4856:
	exx			;4856
	ld de,0000ah		;4857
	call 0c845h		;485a   ; HL entre DE: cociente en HL, resto en DE
	ld a,e			;485d   ; la cifra
	add a,030h		;485e
	ld (bc),a			;4860
	dec bc			;4861
	exx			;4862
	djnz L_4856		;4863
	exx			;4865
	ld hl,048a6h		;4866   ; las cinco cifras
	ld bc,00400h		;4869   ; los ceros de delante
L_486C:
	ld a,(hl)			;486c   ; los ceros de delante
	cp 030h		;486d
	ret nz			;486f
	ld (hl),020h		;4870   ; en blanco
	inc hl			;4872
	djnz L_486C		;4873
	ret			;4875   ; ya solo quedan cifras de verdad
pon_cuatro_cifras:
	call numero_y_sigue		;4876
	ld hl,048a7h		;4879   ; las cuatro ultimas cifras
	jp 0c854h		;487c   ; escribe el texto de HL en la columna E y la linea D
pon_tres_cifras:
	ld h,000h		;487f
	call numero_y_sigue		;4881
	ld hl,048a8h		;4884   ; las tres ultimas cifras
	jp 0c854h		;4887   ; escribe el texto de HL en la columna E y la linea D
pon_dos_cifras:
	ld h,000h		;488a
	call numero_y_sigue		;488c
	ld hl,048a9h		;488f   ; las dos ultimas cifras
	jp 0c854h		;4892   ; escribe el texto de HL en la columna E y la linea D
pon_una_cifra:
	ld h,000h		;4895
	call numero_y_sigue		;4897
	ld hl,048aah		;489a   ; la ultima cifra
	jp 0c854h		;489d   ; escribe el texto de HL en la columna E y la linea D
numero_y_sigue:
	push de			;48a0
	call numero		;48a1   ; HL en cinco letras, sin ceros delante
	pop de			;48a4
	ret			;48a5

; ----------------------------------------------------------------------
; DATOS las_cinco_cifras: Las cinco cifras
;   0x48a6..0x48a7  (1 bytes)
DATA_las_cinco_cifras:
	defb 000h	; 48a6

; ----------------------------------------------------------------------
; DATOS las_cuatro_ultimas_cifras: Las cuatro ultimas cifras
;   0x48a7..0x48a8  (1 bytes)
DATA_las_cuatro_ultimas_cifras:
	defb 000h	; 48a7

; ----------------------------------------------------------------------
; DATOS las_tres_ultimas_cifras: Las tres ultimas cifras
;   0x48a8..0x48a9  (1 bytes)
DATA_las_tres_ultimas_cifras:
	defb 000h	; 48a8

; ----------------------------------------------------------------------
; DATOS las_dos_ultimas_cifras: Las dos ultimas cifras
;   0x48a9..0x48aa  (1 bytes)
DATA_las_dos_ultimas_cifras:
	defb 000h	; 48a9

; ----------------------------------------------------------------------
; DATOS la_ultima_cifra: La ultima cifra
;   0x48aa..0x48ac  (2 bytes)
DATA_la_ultima_cifra:
	defb 000h,0ffh	; 48aa

; ======================================================================
; CODIGO 0x48ac..0x49b8  (268 bytes)
; ======================================================================


pinta_su_ficha:		; Copia la ficha de HL en D0C0 y pinta el lado izquierdo
	ld de,0d0c0h		;48ac   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;48af
	ldir		;48b2   ; la columna de cada cosa del marco
	ld a,008h		;48b4
	ld (049cbh),a		;48b6   ; la columna de la cara
	ld (049dah),a		;48b9   ; su columna
	add a,020h		;48bc
	ld (049e9h),a		;48be
	ld bc,(0d0c1h)		;48c1   ; que heroe es
	xor a			;48c5
	call pinta_la_cara		;48c6
	ld a,(0d0c1h)		;48c9   ; que heroe es
	call pinta_su_nombre		;48cc
	ld b,0c0h		;48cf
	ld a,(0d0e2h)		;48d1   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 2,a		;48d4   ; bit 2: solo la primera historia lo usa
	jr z,L_48DA		;48d6
	ld b,0d0h		;48d8
L_48DA:
	ld a,b			;48da
	ld (04a02h),a		;48db
	ld hl,049f4h		;48de   ; la orden que pinta lo que lleva
	call 0c806h		;48e1   ; da al VDP la orden de 15 bytes de HL
pinta_los_numeros:
	call pon_los_hombres_abajo		;48e4
	call pon_los_hombres		;48e7
	call pon_los_mp		;48ea
	call pon_el_dinero		;48ed
	call pon_el_ataque		;48f0
	jp pinta_los_objetos		;48f3   ; los ocho huecos, en dos filas de cuatro
pinta_su_nombre:
	ld l,038h		;48f6
	call 0c84bh		;48f8   ; A por L, en DE
	ld a,e			;48fb
	add a,010h		;48fc
	ld (049d8h),a		;48fe
	add a,010h		;4901
	ld (049e7h),a		;4903
	ld hl,049d6h		;4906   ; la orden de medio nombre
	call 0c806h		;4909   ; da al VDP la orden de 15 bytes de HL
	ld hl,049e5h		;490c   ; la orden del otro medio nombre
	jp 0c806h		;490f   ; da al VDP la orden de 15 bytes de HL
pon_los_hombres_abajo:
	ld l,030h		;4912
	ld a,(0d0f1h)		;4914   ; a quien le toca, de 1 a 4
	dec a			;4917
	call 0c84bh		;4918   ; A por L, en DE
	ld a,e			;491b
	add a,050h		;491c
	ld e,a			;491e
	ld d,0b0h		;491f
	ld hl,(0d0dch)		;4921   ; los hombres que puede llevar
	jp pon_tres_cifras		;4924
pon_los_hombres:
	ld hl,(0d0c2h)		;4927   ; sus hombres
	ld de,05828h		;492a
	jp pon_tres_cifras		;492d
pon_los_mp:
	ld hl,(0d0c3h)		;4930   ; sus MP
	ld de,06028h		;4933
	jp pon_tres_cifras		;4936
pon_el_dinero:
	ld hl,(0d0cah)		;4939   ; su dinero
	ld de,06820h		;493c
	jp pon_cuatro_cifras		;493f
pon_el_ataque:
	ld hl,(0d0deh)		;4942   ; los dados de su ataque
	ld de,07020h		;4945
	call pon_una_cifra		;4948
	ld hl,(0d0dfh)		;494b   ; los puntos fijos de su ataque
	ld de,07038h		;494e
	call pon_una_cifra		;4951
pon_la_df:
	ld hl,(0d0c5h)		;4954   ; su DF
	ld de,07820h		;4957
	jp pon_dos_cifras		;495a
pinta_la_cara:		; C = el heroe; A = que gesto: 0 serio, 1 y 2 en combate, 3 vencido
	ld l,038h		;495d
	call 0c84bh		;495f   ; A por L, en DE
	ld a,e			;4962
	ld (049c7h),a		;4963   ; la orden que pinta la cara
	ld a,c			;4966
	ld l,038h		;4967
	call 0c84bh		;4969   ; 56 puntos cada uno
	ld a,e			;496c
	ld (049c9h),a		;496d   ; el gesto de la cara
	ld hl,049c7h		;4970   ; la orden que pinta la cara
	jp 0c806h		;4973   ; da al VDP la orden de 15 bytes de HL
pinta_los_objetos:		; Los ocho huecos, en dos filas de cuatro
	ld a,008h		;4976
	ld (049bch),a		;4978   ; la columna del objeto
	ld a,088h		;497b
	ld (049beh),a		;497d   ; la linea del objeto
	ld iy,0d0d1h		;4980   ; del primero, el arma
	ld b,008h		;4984
	ld c,004h		;4986
L_4988:
	push bc			;4988
	ld a,(iy+000h)		;4989
	rlca			;498c   ; por ocho: su columna en la lamina
	rlca			;498d
	rlca			;498e   ; el dibujo mide 8 puntos
	ld (049b8h),a		;498f   ; la orden que pinta un objeto
	ld hl,049b8h		;4992   ; la orden que pinta un objeto
	call 0c806h		;4995   ; da al VDP la orden de 15 bytes de HL
	inc iy		;4998
	pop bc			;499a
	dec c			;499b
	jr z,segunda_fila		;499c
	ld a,(049bch)		;499e   ; la columna del objeto
	add a,010h		;49a1
	ld (049bch),a		;49a3   ; la columna del objeto
	djnz L_4988		;49a6
	ret			;49a8
segunda_fila:
	ld c,004h		;49a9
	ld a,008h		;49ab
	ld (049bch),a		;49ad   ; la columna del objeto
	ld a,098h		;49b0
	ld (049beh),a		;49b2   ; la linea del objeto
	djnz L_4988		;49b5
	ret			;49b7

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_objeto: La orden que pinta un objeto
;   0x49b8..0x49bc  (4 bytes)
DATA_la_orden_que_pinta_un_objeto:
	defb 000h,000h,0f0h,000h	; 49b8

; ----------------------------------------------------------------------
; DATOS la_columna_del_objeto: La columna del objeto
;   0x49bc..0x49be  (2 bytes)
DATA_la_columna_del_objeto:
	defb 000h,000h	; 49bc

; ----------------------------------------------------------------------
; DATOS la_linea_del_objeto: La linea del objeto
;   0x49be..0x49c7  (9 bytes)
DATA_la_linea_del_objeto:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 49be  .........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_cara: La orden que pinta la cara
;   0x49c7..0x49c9  (2 bytes)
DATA_la_orden_que_pinta_la_cara:
	defb 000h,000h	; 49c7

; ----------------------------------------------------------------------
; DATOS el_gesto_de_la_cara: El gesto de la cara
;   0x49c9..0x49cb  (2 bytes)
DATA_el_gesto_de_la_cara:
	defb 000h,003h	; 49c9

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_cara: La columna de la cara
;   0x49cb..0x49d6  (11 bytes)
DATA_la_columna_de_la_cara:
	defb 008h,000h,008h,000h,038h,000h,038h,000h,000h,000h,0d0h	; 49cb  ....8.8....

; ----------------------------------------------------------------------
; DATOS la_orden_de_medio_nombre: La orden de medio nombre
;   0x49d6..0x49da  (4 bytes)
DATA_la_orden_de_medio_nombre:
	defb 0e0h,000h,000h,003h	; 49d6

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x49da..0x49e5  (11 bytes)
DATA_su_columna:
	defb 008h,000h,040h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 49da  ..@. ......

; ----------------------------------------------------------------------
; DATOS la_orden_del_otro_medio_nombre: La orden del otro medio nombre
;   0x49e5..0x49f4  (15 bytes)
DATA_la_orden_del_otro_medio_nombre:
	defb 0e0h,000h,000h,003h,028h,000h,040h,000h,018h,000h,010h,000h,000h,000h,0d0h	; 49e5  ....(.@........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_lo_que_lleva: La orden que pinta lo que lleva
;   0x49f4..0x4a03  (15 bytes)
DATA_la_orden_que_pinta_lo_que_lleva:
	defb 030h,000h,0f0h,000h,008h,000h,050h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 49f4  0.....P........

; ======================================================================
; CODIGO 0x4a03..0x4c52  (591 bytes)
; ======================================================================


anda:		; Casilla a casilla, mientras queden pasos
	call que_salidas_hay		;4a03   ; cuantas salidas tiene la casilla
	ld a,002h		;4a06
	cp e			;4a08
	jp c,en_un_cruce		;4a09   ; mas de dos: es un cruce
L_4A0C:
	ld bc,(04c52h)		;4a0c   ; de donde venia
	ld a,(0d0dbh)		;4a10   ; hacia donde va
	bit 0,a		;4a13   ; arriba
	jr nz,sigue_hacia_arriba		;4a15
	bit 1,a		;4a17   ; abajo
	jr nz,sigue_hacia_abajo		;4a19
	bit 2,a		;4a1b   ; izquierda: la opcion de antes
	jr nz,sigue_hacia_la_izquierda		;4a1d
	bit 3,a		;4a1f   ; derecha
	jr nz,sigue_hacia_la_derecha		;4a21
siguiente_paso:
	ld hl,(0cf5dh)		;4a23   ; el centro de la ventana
	ld (0d0d9h),hl		;4a26   ; en que casilla esta
	ld hl,04713h		;4a29   ; un paso menos
	dec (hl)			;4a2c
	ld l,(hl)			;4a2d
	ld de,08048h		;4a2e
	call pon_dos_cifras		;4a31
	call pierde_por_enfermo		;4a34   ; si esta enfermo, pierde un hombre
	call mira_quien_hay		;4a37   ; si hay un jefe o alguien parado, se queda
L_4A3A:
	ld a,(04713h)		;4a3a   ; lo que ha salido, o los pasos que quedan
	or a			;4a3d
	ret z			;4a3e
	jp anda		;4a3f   ; casilla a casilla, mientras queden pasos
sigue_hacia_arriba:		; Si se puede; si no, gira
	bit 0,b		;4a42
	jr z,gira_desde_arriba		;4a44
	ld de,0ffe0h		;4a46   ; una fila mas arriba
	ld a,011h		;4a49
	jp da_un_paso		;4a4b
gira_desde_arriba:
	bit 3,b		;4a4e
	jr nz,sigue_hacia_la_derecha		;4a50
	jr sigue_hacia_la_izquierda		;4a52
sigue_hacia_abajo:
	bit 1,b		;4a54
	jp z,gira_desde_arriba		;4a56
	ld de,00020h		;4a59
	ld a,022h		;4a5c
	jp da_un_paso		;4a5e
sigue_hacia_la_izquierda:
	bit 2,b		;4a61
	jp z,gira_desde_la_izquierda		;4a63
	ld de,0ffffh		;4a66   ; las subranuras
	ld a,044h		;4a69
	jp da_un_paso		;4a6b
gira_desde_la_izquierda:
	bit 0,b		;4a6e
	jr nz,sigue_hacia_arriba		;4a70
	jr sigue_hacia_abajo		;4a72
sigue_hacia_la_derecha:
	bit 3,b		;4a74
	jp z,gira_desde_la_izquierda		;4a76
	ld de,00001h		;4a79
	ld a,088h		;4a7c
	jp da_un_paso		;4a7e
da_un_paso:
	ld (0d0dbh),a		;4a81   ; hacia donde va
	ld hl,(0d0d9h)		;4a84   ; en que casilla esta
	add hl,de			;4a87
	call 0c83fh		;4a88   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;4a8b   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;4a8e   ; la ficha del que juega: su turno, de 1 a 4
	ld (04daeh),a		;4a91   ; a quien no hay que pintar
	call pinta_a_los_demas		;4a94   ; A cada uno, si cae dentro de la ventana
	ld hl,073b7h		;4a97   ; los dos dibujos del muneco se turnan
	ld a,(hl)			;4a9a
	xor 010h		;4a9b
	ld (hl),a			;4a9d
	ld bc,(0d0c0h)		;4a9e   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;4aa2
	ld a,(0cf55h)		;4aa5   ; 1: sin animaciones (F2)
	or a			;4aa8
	jr nz,L_4AB0		;4aa9
	ld a,0feh		;4aab   ; a menos que haya prisa
	call 0c839h		;4aad   ; espera: A vale 256 menos los cuadros
L_4AB0:
	ld hl,073c6h		;4ab0   ; la orden que ensena la ventana
	call 0c806h		;4ab3   ; da al VDP la orden de 15 bytes de HL
	ld a,012h		;4ab6   ; ruido del paso
	call 0c872h		;4ab8   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d6c8h)		;4abb   ; la casilla en la que esta: el centro de la ventana
	cp 002h		;4abe   ; 02: una ciudad
	jp nz,siguiente_paso		;4ac0
	ld b,001h		;4ac3   ; el ordenador entra
	ld hl,(0d0d9h)		;4ac5   ; en que casilla esta
	ld de,(0d0e8h)		;4ac8   ; la ultima ciudad en la que ha estado
	xor a			;4acc   ; pero no en la que acaba de estar
	sbc hl,de		;4acd
	jr nz,L_4AE0		;4acf
	ld b,002h		;4ad1
	ld hl,(0d0cah)		;4ad3   ; su dinero
	ld de,000c8h		;4ad6   ; ni con menos de 200 monedas
	xor a			;4ad9
	sbc hl,de		;4ada
	jr c,L_4AE0		;4adc
	ld b,001h		;4ade
L_4AE0:
	ld a,b			;4ae0
	ld (056fch),a		;4ae1   ; lo que contestara el ordenador
	ld a,022h		;4ae4   ; texto 22: ¿Entras en la aldea?
	call dice		;4ae6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4ae9   ; dijo que no
	or a			;4aec
	jp nz,siguiente_paso		;4aed
	ld hl,0d0e2h		;4af0   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4af3   ; aviso 5: suceso ya visto
	ld hl,04713h		;4af5   ; se le acaba el turno
	ld (hl),000h		;4af8
	call 00f87h		;4afa   ; calla
	ld a,(056e9h)		;4afd   ; si no hay dibujos encima, ya esta en la memoria
	cp 0ffh		;4b00
	jr nz,carga_la_ciudad		;4b02
	ld a,(056ech)		;4b04   ; los generales se cargan donde la ciudad
	cp 001h		;4b07
	jr nz,entra_en_la_ciudad		;4b09
carga_la_ciudad:
	ld hl,000fch		;4b0b   ; los cuatro que atienden y los monos
	ld b,016h		;4b0e   ; 22 sectores
	call 0c80ch		;4b10   ; B sectores desde el HL, a 8000
	ld hl,08000h		;4b13   ; la lista de los nombres de los generales
	ld de,08000h		;4b16
	call 0c821h		;4b19   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,00112h		;4b1c   ; los voluntarios y los tres arboles
	ld b,010h		;4b1f   ; 16 sectores
	call 0c80ch		;4b21   ; B sectores desde el HL, a 8000
	ld hl,08000h		;4b24   ; la lista de los nombres de los generales
	ld de,0b800h		;4b27
	call 0c821h		;4b2a   ; descomprime HL en la VRAM, DE; primera mitad
	ld hl,00122h		;4b2d   ; el programa
	ld b,00ah		;4b30   ; 10 sectores
	call 0c80ch		;4b32   ; B sectores desde el HL, a 8000
	ld hl,0ffffh		;4b35   ; las subranuras
	ld (056e9h),hl		;4b38   ; que lamina hay cargada
	ld h,000h		;4b3b
	ld (056ebh),hl		;4b3d   ; que textos hay cargados
entra_en_la_ciudad:
	call 08000h		;4b40   ; la ciudad
	xor a			;4b43   ; los textos comunes
	call pon_los_textos		;4b44
	ld hl,04d73h		;4b47
	ld (0cfa9h),hl		;4b4a   ; que hace el ordenador ante un si o no
	ld hl,(0cf5dh)		;4b4d   ; el centro de la ventana
	ld (0d0d9h),hl		;4b50   ; en que casilla esta
	jp L_448C		;4b53
pinta_su_muneco:		; B = el heroe
	ld a,0c0h		;4b56
	ld (073bbh),a		;4b58
	ld a,030h		;4b5b
	ld (073bdh),a		;4b5d
	ld a,b			;4b60
	rlca			;4b61
	rlca			;4b62   ; por 56: es lo que mide cada heroe en la lamina
	rlca			;4b63   ; que heroe es
	ld c,a			;4b64
	rlca			;4b65
	ld b,a			;4b66
	rlca			;4b67
	add a,b			;4b68
	add a,c			;4b69
	ld (073b9h),a		;4b6a   ; que heroe
	ld hl,073b7h		;4b6d   ; la orden que pinta el muneco
	jp 0c806h		;4b70   ; da al VDP la orden de 15 bytes de HL
pinta_a_los_demas:		; A cada uno, si cae dentro de la ventana
	ld iy,0d000h		;4b73   ; las fichas de los cuatro
	xor a			;4b77
	ld (06befh),a		;4b78   ; cuantos lleva
L_4B7B:
	ld a,(04533h)		;4b7b   ; 1: se esta mirando el mapa
	or a			;4b7e
	jr nz,L_4B89		;4b7f
	ld a,(04daeh)		;4b81   ; a quien no hay que pintar
	cp (iy+000h)		;4b84   ; su turno
	jr z,L_4BC1		;4b87
L_4B89:
	ld e,(iy+019h)		;4b89   ; en que casilla esta
	ld d,(iy+01ah)		;4b8c   ; su casilla, el byte alto
	ld hl,(0cf5dh)		;4b8f   ; la esquina de la ventana
	ld bc,0ff9dh		;4b92
	add hl,bc			;4b95
	ld (0cf5bh),hl		;4b96   ; la esquina de la ventana
	ld b,007h		;4b99
L_4B9B:
	push bc			;4b9b
	ld hl,(0cf5bh)		;4b9c   ; la fila de arriba
	xor a			;4b9f
	sbc hl,de		;4ba0
	jr z,L_4BA6		;4ba2
	jr nc,L_4BB4		;4ba4
L_4BA6:
	ld bc,00007h		;4ba6   ; siete casillas a la derecha
	ld hl,(0cf5bh)		;4ba9   ; la esquina de la ventana
	add hl,bc			;4bac
	xor a			;4bad
	sbc hl,de		;4bae
	jr z,L_4BB4		;4bb0
	jr nc,pinta_al_otro		;4bb2
L_4BB4:
	ld hl,(0cf5bh)		;4bb4   ; una fila mas abajo
	ld bc,00020h		;4bb7
	add hl,bc			;4bba
	ld (0cf5bh),hl		;4bbb   ; la esquina de la ventana
	pop bc			;4bbe
	djnz L_4B9B		;4bbf
L_4BC1:
	ld de,00030h		;4bc1
	add iy,de		;4bc4
	ld hl,06befh		;4bc6   ; cuantos lleva
	ld a,(hl)			;4bc9
	cp 003h		;4bca
	ret z			;4bcc
	inc (hl)			;4bcd
	jp L_4B7B		;4bce
pinta_al_otro:
	ex de,hl			;4bd1
	ld de,(0cf5bh)		;4bd2   ; la esquina de la ventana
	xor a			;4bd6
	sbc hl,de		;4bd7
	ld a,l			;4bd9
	add a,a			;4bda   ; por 16: la columna en la pantalla
	add a,a			;4bdb
	add a,a			;4bdc
	add a,a			;4bdd
	add a,090h		;4bde
	ld (073d9h),a		;4be0
	pop bc			;4be3
	ld a,007h		;4be4
	sub b			;4be6
	add a,a			;4be7   ; por 16: la linea
	add a,a			;4be8
	add a,a			;4be9
	add a,a			;4bea
	ld (073dbh),a		;4beb
	ld a,(iy+001h)		;4bee   ; que heroe es
	rlca			;4bf1
	rlca			;4bf2
	rlca			;4bf3   ; que heroe es
	ld c,a			;4bf4
	rlca			;4bf5
	ld b,a			;4bf6
	rlca			;4bf7
	add a,b			;4bf8
	add a,c			;4bf9
	ld (073d7h),a		;4bfa
	ld hl,073d5h		;4bfd   ; la orden que pinta el muneco de otro
	call 0c806h		;4c00   ; da al VDP la orden de 15 bytes de HL
	jr L_4BC1		;4c03
que_salidas_hay:		; B: un bit por lado; E: cuantas. Se anda por las baldosas menores de 0A
	ld a,(0d6c8h)		;4c05   ; el centro
	cp 003h		;4c08   ; 03: la puerta de una muralla
	jr z,cruza_la_puerta		;4c0a
	ld e,000h		;4c0c
	ld b,000h		;4c0e
	ld a,(0d6c1h)		;4c10   ; la de arriba
	ld c,001h		;4c13
	call mira_un_lado		;4c15
	ld a,(0d6cfh)		;4c18   ; la de abajo
	ld c,002h		;4c1b
	call mira_un_lado		;4c1d
	ld a,(0d6c7h)		;4c20   ; la de la izquierda
	ld c,004h		;4c23
	call mira_un_lado		;4c25
	ld a,(0d6c9h)		;4c28   ; la de la derecha
	ld c,008h		;4c2b
	call mira_un_lado		;4c2d
	ld c,e			;4c30
	ld (04c52h),bc		;4c31   ; los lados que tiene abiertos la casilla
	ld a,b			;4c35
	ret			;4c36
mira_un_lado:
	cp 00ah		;4c37   ; 0A o mas no se pisa
	ret nc			;4c39
	ld a,b			;4c3a   ; su bit
	or c			;4c3b
	ld b,a			;4c3c
	inc e			;4c3d   ; y una salida mas
	ret			;4c3e
cruza_la_puerta:		; La puerta de una muralla: aparece dos filas mas arriba, al otro lado
	ld hl,(0d0d9h)		;4c3f   ; en que casilla esta
	ld de,0ffc0h		;4c42   ; dos filas de 32
	add hl,de			;4c45
	ld (0d0d9h),hl		;4c46   ; en que casilla esta
	ld hl,00302h		;4c49   ; y de ahi sale hacia arriba
	ld (04c52h),hl		;4c4c   ; los lados que tiene abiertos la casilla
	ld e,l			;4c4f
	ld a,h			;4c50
	ret			;4c51

; ----------------------------------------------------------------------
; DATOS los_lados_que_tiene_abiertos_la_casill: Los lados que tiene abiertos
;   la casilla
;   0x4c52..0x4c54  (2 bytes)
DATA_los_lados_que_tiene_abiertos_la_casill:
	defb 000h,000h	; 4c52

; ======================================================================
; CODIGO 0x4c54..0x4dae  (346 bytes)
; ======================================================================


en_un_cruce:
	call cruce_obligado		;4c54   ; hay cruces en los que no se elige
	ld a,021h		;4c57   ; texto 21: El camino se bifurca. Tira el dado.
	call dice		;4c59   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86ch		;4c5c   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_4C66		;4c5f
	call 0c86fh		;4c61   ; los 30 cuadros que el ordenador espera antes de contestar
	jr L_4C70		;4c64
L_4C66:
	call espera_un_cuadro		;4c66
	ld a,(0cf49h)		;4c69   ; lo que se acaba de apretar
	bit 4,a		;4c6c   ; la barra
	jr z,L_4C66		;4c6e
L_4C70:
	ld hl,0cf94h		;4c70   ; la orden que borra el cuadro de texto
	call 0c806h		;4c73   ; da al VDP la orden de 15 bytes de HL
	ld a,(04713h)		;4c76   ; lo que ha salido, o los pasos que quedan
	ld (04714h),a		;4c79   ; los pasos que quedaban
	ld a,001h		;4c7c   ; 1 dado
	call echa_los_dados		;4c7e
	call espera_los_dados		;4c81   ; hasta que se paren todos
	ld hl,04dcch		;4c84   ; y otros que piden sacar un numero
	ld b,006h		;4c87
	call busca_la_casilla		;4c89   ; en una lista de tres bytes
	push af			;4c8c
	call suma_los_dados		;4c8d
	pop bc			;4c90
	cp b			;4c91   ; no ha llegado
	jr c,L_4CB3		;4c92
	ld a,(0d0dbh)		;4c94   ; hacia donde va
	and 00fh		;4c97
	srl a		;4c99
	ld e,a			;4c9b
	ld d,000h		;4c9c
	ld hl,04dafh		;4c9e   ; por donde se sigue si se ha sacado
	add hl,de			;4ca1
	ld a,(hl)			;4ca2
	ld bc,(04c52h)		;4ca3   ; los lados que tiene abiertos la casilla
	and b			;4ca7
	ld b,a			;4ca8
	ld a,(0d0dbh)		;4ca9   ; hacia donde va
	and 00fh		;4cac
	cpl			;4cae   ; si no, se quita ese lado
	and b			;4caf
	ld (0d0dbh),a		;4cb0   ; hacia donde va
L_4CB3:
	call espera_un_poco		;4cb3
	call borra_los_dados		;4cb6   ; las seis fichas de los dados, a cero
	ld a,(04714h)		;4cb9   ; los pasos que quedaban
	ld (04713h),a		;4cbc   ; lo que ha salido, o los pasos que quedan
	ld bc,(04c52h)		;4cbf   ; los lados que tiene abiertos la casilla
	jp L_4A0C		;4cc3
cruce_obligado:
	ld hl,04db4h		;4cc6   ; los cruces en los que no se elige
	ld b,008h		;4cc9
	call busca_la_casilla		;4ccb   ; en una lista de tres bytes
	ret c			;4cce
	ld (0d0dbh),a		;4ccf   ; hacia donde va
	pop hl			;4cd2
	jp L_4A0C		;4cd3
busca_la_casilla:		; En una lista de tres bytes: casilla y numero
	ld de,(0d0d9h)		;4cd6   ; en que casilla esta
mira_una_casilla:
	ld a,e			;4cda   ; la columna y la fila bajas
	cp (hl)			;4cdb   ; el byte bajo
	jr nz,la_siguiente_casilla		;4cdc
	inc hl			;4cde
	ld a,d			;4cdf   ; y el byte alto
	cp (hl)			;4ce0
	jr z,es_esa_casilla		;4ce1
L_4CE3:
	inc hl			;4ce3
	inc hl			;4ce4
	djnz mira_una_casilla		;4ce5
	scf			;4ce7   ; no esta: con acarreo
	ret			;4ce8
la_siguiente_casilla:
	inc hl			;4ce9
	jr L_4CE3		;4cea
es_esa_casilla:
	inc hl			;4cec
	xor a			;4ced
	ld a,(hl)			;4cee   ; su numero
	ret			;4cef
mira_quien_hay:
	ld iy,0d000h		;4cf0   ; las fichas de los cuatro
	ld b,004h		;4cf4
L_4CF6:
	ld a,(0d0c0h)		;4cf6   ; la ficha del que juega: su turno, de 1 a 4
	cp (iy+000h)		;4cf9   ; su turno
	jr z,L_4D29		;4cfc
	bit 0,(iy+022h)		;4cfe   ; si ese esta retenido
	jr z,L_4D29		;4d02
	ld hl,(0d0d9h)		;4d04   ; en que casilla esta
	ld e,(iy+019h)		;4d07   ; esta en la misma casilla
	ld d,(iy+01ah)		;4d0a   ; su casilla, el byte alto
	xor a			;4d0d
	sbc hl,de		;4d0e
	jr nz,L_4D29		;4d10
	pop hl			;4d12   ; no se sigue andando
	pop hl			;4d13
	xor a			;4d14
	ld (04713h),a		;4d15   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4d18   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4d1b   ; aviso 5: suceso ya visto
	ld l,(iy+023h)		;4d1d   ; lo mismo que le pasa a el
	ld h,(iy+024h)		;4d20   ; la rutina, el byte alto
	call 0c869h		;4d23   ; para llamar a la rutina que diga HL
	jp L_4127		;4d26
L_4D29:
	ld de,00030h		;4d29
	add iy,de		;4d2c
	djnz L_4CF6		;4d2e
	ld hl,05832h		;4d30   ; las casillas de los jefes
	call busca_el_suceso		;4d33   ; en la lista
	ret c			;4d36
	ld hl,0d0e2h		;4d37   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4d3a   ; aviso 5: suceso ya visto
	ex de,hl			;4d3c
	xor a			;4d3d
	ld (06962h),a		;4d3e   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call 0c869h		;4d41   ; para llamar a la rutina que diga HL
	call 0c80fh		;4d44   ; limpia el cuadro de texto
	xor a			;4d47
	ld (04713h),a		;4d48   ; lo que ha salido, o los pasos que quedan
	ret			;4d4b
pierde_por_enfermo:
	ld a,(0d0e2h)		;4d4c   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,a		;4d4f   ; bit 1: enfermo
	ret z			;4d51
	ld hl,0d0c2h		;4d52   ; sus hombres
	dec (hl)			;4d55
	call pon_los_hombres		;4d56
	ld a,(0d0c2h)		;4d59   ; sus hombres
	or a			;4d5c
	ret nz			;4d5d
	xor a			;4d5e   ; sin hombres se acaba
	ld (04713h),a		;4d5f   ; lo que ha salido, o los pasos que quedan
	ld a,008h		;4d62   ; musica de un golpe malo
	call 0c872h		;4d64   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;4d67
	ld hl,0d0e2h		;4d6a   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4d6d   ; aviso 5: suceso ya visto
	pop hl			;4d6f
	jp L_4A3A		;4d70
contesta_el_ordenador:		; Lo que hace ante un si o no
	call 0c86fh		;4d73   ; un cuadro
	ld a,(056fch)		;4d76   ; lo que contestara el ordenador
	bit 0,a		;4d79   ; arriba
	jr nz,dice_que_si		;4d7b
	bit 1,a		;4d7d   ; bit 1: que diga que no
	jr nz,dice_que_no		;4d7f
	call 0c84eh		;4d81   ; un numero al azar de 0 a 255, en A
	and 07fh		;4d84   ; si no hay orden, a cara o cruz
	cp 03fh		;4d86
	jr c,dice_que_no		;4d88
dice_que_si:
	jp 0c863h		;4d8a   ; da por contestado el si o no
dice_que_no:
	ld hl,0cfb1h		;4d8d   ; la respuesta: 0 si, 1 no
	ld (hl),001h		;4d90
	ld a,013h		;4d92   ; ruido de mover la flecha
	call 0c872h		;4d94   ; toca lo que diga A y, si es musica, la apunta
	ld bc,02024h		;4d97
	ld hl,0cfb2h		;4d9a   ; la flecha del SI
	ld (hl),b			;4d9d
	ld a,c			;4d9e
	ld (0cfb5h),a		;4d9f   ; la flecha del NO
	ld de,09848h		;4da2
	call 0c854h		;4da5   ; escribe el texto de HL en la columna E y la linea D
	call 0c86fh		;4da8   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c863h		;4dab   ; da por contestado el si o no

; ----------------------------------------------------------------------
; DATOS a_quien_no_hay_que_pintar: A quien no hay que pintar
;   0x4dae..0x4daf  (1 bytes)
DATA_a_quien_no_hay_que_pintar:
	defb 000h	; 4dae

; ----------------------------------------------------------------------
; DATOS de_los_bits_de_la_direccion_al: De los bits de la direccion al otro
;   lado del cruce
;   0x4daf..0x4db4  (5 bytes)
DATA_de_los_bits_de_la_direccion_al:
	defb 00dh,00eh,007h,000h,00bh	; 4daf

; ----------------------------------------------------------------------
; DATOS los_cruces_en_los_que_no_se: Los cruces en los que no se elige
;   0x4db4..0x4dcc  (24 bytes)
DATA_los_cruces_en_los_que_no_se:
	defb 011h,00bh,001h,049h,00ah,008h,0d1h,00ah,008h,012h,008h,004h,0cch,007h,001h,0aeh	; 4db4  ...I............
	defb 005h,008h,077h,003h,008h,015h,001h,008h	; 4dc4  ..w.....

; ----------------------------------------------------------------------
; DATOS los_cruces_que_piden_un_numero: Los cruces que piden un numero
;   0x4dcc..0x4dde  (18 bytes)
DATA_los_cruces_que_piden_un_numero:
	defb 028h,00bh,004h,03bh,00ah,003h,068h,009h,003h,0f3h,006h,003h,0a3h,004h,004h,00eh	; 4dcc  (..;..h.........
	defb 001h,003h	; 4ddc

; ======================================================================
; CODIGO 0x4dde..0x56e9  (2315 bytes)
; ======================================================================


mira_la_casilla:		; Al pararse
	xor a			;4dde
	ld (056fch),a		;4ddf   ; lo que contestara el ordenador
	ld hl,05738h		;4de2   ; que pasa en cada casilla
	call busca_el_suceso		;4de5   ; en la lista
	ret c			;4de8
	ld hl,0d0e2h		;4de9   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 5,(hl)		;4dec   ; aviso 5: suceso ya visto
	ex de,hl			;4dee
	jp (hl)			;4def   ; salta ahi
busca_el_suceso:		; En la lista: cuantas casillas, la rutina y las casillas
	ld de,(0d0d9h)		;4df0   ; en que casilla esta
mira_una_rutina:
	ld a,(hl)			;4df4   ; 0: no hay mas
	or a			;4df5
	jr z,no_hay_suceso		;4df6
	inc hl			;4df8
	ld c,(hl)			;4df9   ; la rutina
	inc hl			;4dfa
	ld b,(hl)			;4dfb
	inc hl			;4dfc
	push bc			;4dfd   ; cuantas casillas lleva
	ld b,a			;4dfe
compara_la_casilla:
	ld a,e			;4dff   ; la columna y la fila bajas
	cp (hl)			;4e00   ; el byte bajo
	jr nz,otra_casilla		;4e01
	inc hl			;4e03
	ld a,d			;4e04   ; y el alto
	cp (hl)			;4e05
	jr z,es_esta		;4e06
	inc hl			;4e08
	inc c			;4e09
	djnz compara_la_casilla		;4e0a
	pop bc			;4e0c
	jr mira_una_rutina		;4e0d
otra_casilla:
	inc hl			;4e0f
	inc hl			;4e10
	inc c			;4e11
	djnz compara_la_casilla		;4e12   ; cuantas quedan
	pop bc			;4e14
	jr mira_una_rutina		;4e15
no_hay_suceso:
	ld a,(0d0e2h)		;4e17   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 5,a		;4e1a   ; aviso 5: suceso ya visto
	jr nz,L_4E22		;4e1c
	bit 3,a		;4e1e   ; bit 3: alguien le ha preparado una emboscada
	jr nz,L_4E24		;4e20
L_4E22:
	scf			;4e22
	ret			;4e23
L_4E24:
	ld a,(04713h)		;4e24   ; lo que ha salido, o los pasos que quedan
	or a			;4e27
	jr nz,L_4E22		;4e28
	ld de,suceso_emboscada		;4e2a
	xor a			;4e2d
	ret			;4e2e
es_esta:
	dec hl			;4e2f
	ld (056fdh),hl		;4e30   ; para poder borrarla despues
	pop de			;4e33
	xor a			;4e34
	ret			;4e35
suceso_ciruelas:
	ld a,002h		;4e36   ; la escena 2 de esta historia
	ld bc,00002h		;4e38   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4e3b
	call 0c85ah		;4e3e   ; pasa el dibujo que hay preparado a la ventana grande
	xor a			;4e41   ; texto 00: Más adelante hay un bosque de ciruelos. «¡Oh! ¡Vamos a poder comer...
	call dice		;4e42   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4e45   ; el ordenador solo hace una pausa
	ld a,(0d0e2h)		;4e48   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 4,a		;4e4b   ; bit 4: el que tiene el libro de medicina. Nadie lo pone nunca
	jr nz,ciruelas_maduras		;4e4d
	call 0c84eh		;4e4f   ; un numero al azar de 0 a 255, en A
	and 003h		;4e52   ; al azar, de 0 a 3
	jr z,L_4E5E		;4e54
	cp 001h		;4e56
	jr z,ciruelas_verdes		;4e58
	cp 002h		;4e5a
	jr z,ciruelas_maduras		;4e5c
L_4E5E:
	ld a,003h		;4e5e   ; 0 y 3: los hombres comen y siguen
	call dice		;4e60   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;4e63   ; el ordenador solo hace una pausa
ciruelas_verdes:
	call dice		;4e66   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;4e69   ; musica de un golpe malo
	call 0c872h		;4e6b   ; toca lo que diga A y, si es musica, la apunta
	ld a,001h		;4e6e   ; pierde un turno
	ld (0d0e0h),a		;4e70   ; turnos que descansa, y lo que gana
	jp espera_la_barra		;4e73   ; el ordenador solo hace una pausa
ciruelas_maduras:
	ld a,002h		;4e76   ; texto 02: «¡Bien! Dad ciruelas a los heridos.» Los soldados comen las ciruelas y...
	call dice		;4e78   ; escribe en el cuadro el texto A de la lista de A800
	ld a,007h		;4e7b   ; musica de alegria
	call 0c872h		;4e7d   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0dch)		;4e80   ; todos los hombres
	ld (0d0c2h),a		;4e83   ; sus hombres
	jp espera_la_barra		;4e86   ; el ordenador solo hace una pausa
suceso_rio:
	xor a			;4e89   ; la lamina 0
	ld bc,00000h		;4e8a   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4e8d
	call 0c85ah		;4e90   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;4e93   ; texto 04: El dios del río está de mal humor: baja revuelto y no parece que se...
	call dice		;4e95   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;4e98   ; el ordenador solo hace una pausa
	ld a,001h		;4e9b   ; 1 dado
	call echa_los_dados		;4e9d
	call espera_los_dados		;4ea0   ; hasta que se paren todos
	call 0c80fh		;4ea3   ; limpia el cuadro de texto
	call suma_los_dados		;4ea6
	cp 001h		;4ea9
	jr z,cruza_el_rio		;4eab
	cp 006h		;4ead
	jr z,cruza_el_rio		;4eaf
	xor a			;4eb1
	ld (04713h),a		;4eb2   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;4eb5   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 0,(hl)		;4eb8   ; bit 0: se queda aqui
	ld hl,suceso_rio		;4eba   ; en el proximo turno, lo mismo
	ld (0d0e3h),hl		;4ebd   ; la rutina que lo retiene
	ld a,008h		;4ec0   ; musica de un golpe malo
	call 0c872h		;4ec2   ; toca lo que diga A y, si es musica, la apunta
	ld a,006h		;4ec5   ; texto 06: «¡Nada! La oración no llega.» [héroe] tendrá que quedarse aquí un tiempo.
	call dice_y_espera		;4ec7
	jp borra_los_dados		;4eca   ; las seis fichas de los dados, a cero
cruza_el_rio:
	ld hl,05758h		;4ecd   ; las once casillas de rio: la que se cruza deja de serlo
	ld b,00ch		;4ed0
	call borra_de_la_lista		;4ed2
	call suelta_a_los_retenidos		;4ed5   ; y suelta a los que esten esperando en ella
	ld a,002h		;4ed8
	ld (04713h),a		;4eda   ; y anda dos pasos
	ld a,005h		;4edd   ; texto 05: «¡Bien! El río se ha calmado.» [héroe] construye balsas y cruza.
	call dice_y_espera		;4edf
	jp borra_los_dados		;4ee2   ; las seis fichas de los dados, a cero
suceso_enfermedad:
	xor a			;4ee5   ; la lamina 0
	ld bc,00001h		;4ee6   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;4ee9
	call 0c85ah		;4eec   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,0d0e2h		;4eef   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 1,(hl)		;4ef2   ; bit 1: enfermo
	ld a,008h		;4ef4   ; musica de un golpe malo
	call 0c872h		;4ef6   ; toca lo que diga A y, si es musica, la apunta
	ld a,007h		;4ef9   ; texto 07: Uno cayó enfermo, y el mal se extiende entre los soldados en un abrir y...
	jp dice_y_espera		;4efb
suceso_langostas:
	ld a,004h		;4efe   ; la lamina 4
	ld bc,00000h		;4f00   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4f03
	call 0c85ah		;4f06   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,008h		;4f09   ; musica de un golpe malo
	call 0c872h		;4f0b   ; toca lo que diga A y, si es musica, la apunta
	ld a,008h		;4f0e   ; texto 08: «¡Mirad eso!» Una nube de langostas que tapa el cielo se come todo lo...
	call dice		;4f10   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0c2h)		;4f13   ; sus hombres
	srl a		;4f16   ; la mitad de los hombres
	ld (0d0c2h),a		;4f18   ; sus hombres
	call pon_los_hombres		;4f1b
	call espera_la_barra		;4f1e   ; el ordenador solo hace una pausa
	jp mira_si_queda_alguien		;4f21
suceso_edicto:
	ld a,004h		;4f24   ; la escena de Hua Tuo
	ld bc,00002h		;4f26   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;4f29
	call 0c85ah		;4f2c   ; pasa el dibujo que hay preparado a la ventana grande
	ld e,009h		;4f2f   ; +9: la fama
	call suma_una_cualidad		;4f31
	ld a,009h		;4f34   ; texto 09: «¿Ese que pasa es el ejército del general [héroe]?» «Así es, como...
	call dice_y_espera		;4f36
	jp borra_el_suceso		;4f39   ; cada casilla vale una vez
suceso_tigre:
	call 00f87h		;4f3c   ; calla
	ld a,003h		;4f3f   ; la lamina 3
	ld bc,00000h		;4f41   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4f44
	call 0c85ah		;4f47   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;4f4a   ; musica de los encargos
	call 0c872h		;4f4c   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0c2h)		;4f4f   ; el ordenador acepta con 25 hombres o mas
	cp 019h		;4f52
	jr c,L_4F5B		;4f54
	ld a,001h		;4f56
	ld (056fch),a		;4f58   ; lo que contestara el ordenador
L_4F5B:
	ld a,00ah		;4f5b   ; texto 0A: Al pasar por una aldea, los aldeanos acuden con una petición. «Os lo...
	call dice		;4f5d   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4f60   ; la respuesta: 0 si, 1 no
	or a			;4f63
	jr z,lucha_con_el_tigre		;4f64
	ld e,006h		;4f66   ; +6: la virtud
	call resta_una_cualidad		;4f68   ; no baja de 0
	ld a,00eh		;4f6b   ; texto 0E: «Somos un ejército de voluntarios que quiere devolver la paz al mundo...
	call dice_y_espera		;4f6d
	jp vuelve_la_musica_del_mapa		;4f70
lucha_con_el_tigre:
	ld a,00bh		;4f73   ; texto 0B: «Dejadlo de nuestra cuenta: ante mi ejército, un tigre no es nada que...
	call dice_y_espera		;4f75
	ld a,022h		;4f78   ; contra Tigre devorador de hombres
	call combate		;4f7a
	ld a,(06962h)		;4f7d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;4f80   ; bit 2: ha perdido
	jr nz,L_4F94		;4f82
	ld e,008h		;4f84   ; +8: la fuerza
	call suma_una_cualidad		;4f86
	ld a,00ch		;4f89   ; texto 0C: Tras un duro combate, [héroe] y los suyos matan al tigre. La fuerza de...
	call dice_y_espera		;4f8b
	call vuelve_la_musica_del_mapa		;4f8e
	jp borra_el_suceso		;4f91   ; cada casilla vale una vez
L_4F94:
	ld a,00dh		;4f94   ; texto 0D: «¡No hay quien pueda con ese monstruo!» Los soldados huyen a cuál más...
	call dice_y_espera		;4f96
	jp vuelve_la_musica_del_mapa		;4f99
suceso_dique:
	call 00f87h		;4f9c   ; calla
	ld a,003h		;4f9f   ; la lamina 3
	ld bc,00000h		;4fa1   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;4fa4
	call 0c85ah		;4fa7   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;4faa   ; musica de los encargos
	call 0c872h		;4fac   ; toca lo que diga A y, si es musica, la apunta
	call 0c86ch		;4faf   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_4FC4		;4fb2
	ld hl,(0d0cah)		;4fb4   ; su dinero
	ld de,002bch		;4fb7   ; el ordenador, con 700 monedas
	xor a			;4fba
	sbc hl,de		;4fbb
	jr c,L_4FC4		;4fbd
	ld a,001h		;4fbf
	ld (056fch),a		;4fc1   ; lo que contestara el ordenador
L_4FC4:
	ld a,00fh		;4fc4   ; texto 0F: A la orilla del gran río se acercan unos aldeanos. «¡E-esperad, por...
	call dice		;4fc6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;4fc9   ; la respuesta: 0 si, 1 no
	or a			;4fcc
	jr nz,no_hay_dique		;4fcd
	ld hl,(0d0cah)		;4fcf   ; su dinero
	ld de,001f4h		;4fd2   ; las 500 que cuesta
	xor a			;4fd5
	sbc hl,de		;4fd6
	jr c,no_hay_dique		;4fd8
	ld (0d0cah),hl		;4fda   ; su dinero
	ld a,010h		;4fdd   ; texto 10: «Entendido. No puedo quedarme mirando las penas del pueblo. Os haré el...
	call dice		;4fdf   ; escribe en el cuadro el texto A de la lista de A800
	ld e,007h		;4fe2   ; +7: la inteligencia
	call suma_una_cualidad		;4fe4
	call pon_el_dinero		;4fe7
	call borra_el_suceso		;4fea   ; cada casilla vale una vez
	call espera_la_barra		;4fed   ; el ordenador solo hace una pausa
	jp vuelve_la_musica_del_mapa		;4ff0
no_hay_dique:
	ld e,009h		;4ff3   ; +9: la fama
	call resta_una_cualidad		;4ff5   ; no baja de 0
	ld a,011h		;4ff8   ; texto 11: «Hum... Me gustaría echaros una mano, pero tenemos prisa. Pedídselo...
	call dice_y_espera		;4ffa
	jp vuelve_la_musica_del_mapa		;4ffd
suceso_ermitano:
	ld a,002h		;5000   ; la lamina 2
	ld bc,00001h		;5002   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;5005
	call 0c85ah		;5008   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,012h		;500b   ; texto 12: Entre la niebla de las montañas aparece, no se sabe de dónde, un...
	call dice		;500d   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;5010   ; la respuesta: 0 si, 1 no
	or a			;5013
	jr nz,lo_echa		;5014
	ld a,012h		;5016   ; dos turnos, y un punto
	ld (0d0e0h),a		;5018   ; turnos que descansa, y lo que gana
	ld a,006h		;501b   ; en la cualidad 6: la virtud
	ld (0d0e1h),a		;501d   ; que cualidad gana
	ld a,013h		;5020   ; texto 13: «Tenéis razón: quien quiere estar por encima de los hombres necesita la...
	call dice_y_espera		;5022
	jp borra_el_suceso		;5025   ; cada casilla vale una vez
lo_echa:
	ld e,007h		;5028
	call resta_una_cualidad		;502a   ; no baja de 0
	ld a,014h		;502d   ; texto 14: «¡Déjate de bromas! ¿Quién va a ser discípulo de un hechicero? No me...
	jp dice_y_espera		;502f
suceso_nieve:
	ld a,001h		;5032   ; la lamina 1
	ld bc,00000h		;5034   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;5037
	call 0c85ah		;503a   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,015h		;503d   ; texto 15: Una ventisca cierra el paso a [héroe]. «¡Maldita sea! Así no hay manera...
	call dice		;503f   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;5042   ; el ordenador solo hace una pausa
	ld a,001h		;5045   ; 1 dado
	call echa_los_dados		;5047
	call espera_los_dados		;504a   ; hasta que se paren todos
	call 0c80fh		;504d   ; limpia el cuadro de texto
	call suma_los_dados		;5050   ; con otro numero, se queda
	cp 006h		;5053
	jr z,L_5073		;5055
	xor a			;5057
	ld (04713h),a		;5058   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;505b   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	set 0,(hl)		;505e   ; bit 0: se queda aqui
	ld hl,suceso_nieve		;5060   ; en el proximo turno, lo mismo
	ld (0d0e3h),hl		;5063   ; la rutina que lo retiene
	ld a,008h		;5066   ; musica de un golpe malo
	call 0c872h		;5068   ; toca lo que diga A y, si es musica, la apunta
	ld a,017h		;506b   ; texto 17: «¡Hum! La ventisca va a más.» [héroe] tendrá que esperar aquí a que amaine.
	call dice_y_espera		;506d
	jp borra_los_dados		;5070   ; las seis fichas de los dados, a cero
L_5073:
	ld hl,05803h		;5073   ; la casilla de nieve
	ld b,001h		;5076
	call borra_de_la_lista		;5078
	call suelta_a_los_retenidos		;507b   ; A los que esten en esta misma casilla
	ld a,001h		;507e
	ld (04713h),a		;5080   ; lo que ha salido, o los pasos que quedan
	ld a,016h		;5083   ; texto 16: «¡Oh! Ya nieva menos. ¡Todos deprisa, a cruzar la montaña!» [héroe]...
	call dice_y_espera		;5085
	jp borra_los_dados		;5088   ; las seis fichas de los dados, a cero
suceso_libro:		; Hua Tuo le da su libro de medicina. Lo dice, y no le da nada
	ld a,004h		;508b   ; la escena de Hua Tuo
	ld bc,00001h		;508d   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;5090
	call 0c85ah		;5093   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,018h		;5096   ; el texto 18
	call dice_y_espera		;5098
	jp borra_el_suceso		;509b   ; cada casilla vale una vez
suceso_campo_de_batalla:		; Los hombres ven un campo lleno de muertos y desertan: la decima parte de los hombres, por 1, 2 o 3
	ld a,001h		;509e   ; la lamina 1
	ld bc,00001h		;50a0   ; el dibujo 1, con los textos comunes
	call pon_la_escena		;50a3
	call 0c85ah		;50a6   ; pasa el dibujo que hay preparado a la ventana grande
	call pierde_unos_cuantos		;50a9   ; los que caen
	ld a,019h		;50ac   ; el texto 19
	call dice		;50ae   ; escribe en el cuadro el texto A de la lista de A800
	ld a,008h		;50b1   ; musica de un golpe malo
	call 0c872h		;50b3   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_hombres		;50b6   ; los que quedan
	call espera_la_barra		;50b9   ; el ordenador solo hace una pausa
	jp mira_si_queda_alguien		;50bc
suceso_emboscada:
	ld hl,0d0e2h		;50bf   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 3,(hl)		;50c2   ; ya no hay emboscada
	xor a			;50c4   ; la lamina 0
	ld bc,00002h		;50c5   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;50c8
	call 0c85ah		;50cb   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,(0d0e5h)		;50ce   ; los hombres que cuesta
	call numero_corto		;50d1
	ld a,008h		;50d4   ; musica de un golpe malo
	call 0c872h		;50d6   ; toca lo que diga A y, si es musica, la apunta
	ld a,01ah		;50d9   ; texto 1A: «¡Aaaah!» «¡E-e-es una emboscada! ¡Todos a luchar!» En el ataque por...
	call dice		;50db   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0d0c2h)		;50de   ; sus hombres
	ld hl,(0d0e5h)		;50e1   ; los hombres que le costara la emboscada
	sub l			;50e4
	jr nc,L_50E8		;50e5
	xor a			;50e7   ; no baja de cero
L_50E8:
	ld (0d0c2h),a		;50e8   ; sus hombres
	xor a			;50eb
	ld (0d0e5h),a		;50ec   ; los hombres que le costara la emboscada
	call pon_los_hombres		;50ef
	call espera_la_barra		;50f2   ; el ordenador solo hace una pausa
mira_si_queda_alguien:
	ld a,(0d0c2h)		;50f5   ; sus hombres
	or a			;50f8   ; le quedan hombres
	ret nz			;50f9
	xor a			;50fa   ; los textos comunes
	call pon_los_textos		;50fb
	ld a,008h		;50fe   ; musica de un golpe malo
	call 0c872h		;5100   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;5103   ; vuelve a la ultima ciudad
	jp 0c80fh		;5106   ; limpia el cuadro de texto
suceso_voluntarios:		; Se le unen de 11 a 20 hombres, si caben
	call 00f87h		;5109   ; calla la musica
	ld a,001h		;510c   ; la lamina 1
	ld bc,00002h		;510e   ; el dibujo 2, con los textos comunes
	call pon_la_escena		;5111
	call 0c85ah		;5114   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00eh		;5117   ; musica de encargo
	call 0c872h		;5119   ; toca lo que diga A y, si es musica, la apunta
	call 0c84eh		;511c   ; al azar
L_511F:
	sub 00ah		;511f   ; de 0 a 9
	jr nc,L_511F		;5121
	add a,00bh		;5123   ; mas once
	ld l,a			;5125
	ld h,000h		;5126
	ex de,hl			;5128
	ld hl,0d0dch		;5129   ; los hombres que puede llevar
	ld a,(0d0c2h)		;512c   ; sus hombres
	add a,e			;512f   ; los que le caben
	cp (hl)			;5130
	jr c,L_5134		;5131
	ld a,(hl)			;5133
L_5134:
	ld (0d0c2h),a		;5134   ; no pasa de los que puede llevar
	ex de,hl			;5137
	call numero		;5138   ; HL en cinco letras, sin ceros delante
	ld a,01bh		;513b   ; el texto 1B
	call dice		;513d   ; escribe en el cuadro el texto A de la lista de A800
	call pon_los_hombres		;5140
	call espera_la_barra		;5143   ; el ordenador solo hace una pausa
	jp vuelve_la_musica_del_mapa		;5146
jefe_han_de:		; Los montes Qi: el gobernador de Xiliang
	ld a,00bh		;5149   ; la lamina 11
	ld bc,00100h		;514b   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;514e
	call 0c85ah		;5151   ; pasa el dibujo que hay preparado a la ventana grande
	xor a			;5154   ; el texto 0
	call dice		;5155   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;5158   ; calla
	ld a,008h		;515b   ; la lamina 8
	ld bc,00110h		;515d   ; el dibujo 0 de los enemigos, con los textos de la historia
	call pon_la_escena		;5160
	ld a,004h		;5163   ; musica de combate
	call 0c872h		;5165   ; toca lo que diga A y, si es musica, la apunta
	ld a,001h		;5168   ; el texto 1
	call dice		;516a   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;516d
	ld (06962h),a		;516f   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,015h		;5172   ; contra Han De
	call combate		;5174   ; el enemigo 15 (hex.)
	ld a,(06962h)		;5177   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;517a   ; ha perdido
	ret nz			;517c
	ld a,001h		;517d   ; los textos de la historia
	call pon_los_textos		;517f
	call 00f87h		;5182   ; calla
	ld a,003h		;5185   ; musica del mapa
	call 0c872h		;5187   ; toca lo que diga A y, si es musica, la apunta
	ld a,002h		;518a
	jp premio_del_jefe		;518c
jefe_ma_zun:		; El castillo de Tianshui
	ld a,00bh		;518f   ; la lamina 11
	ld bc,00101h		;5191   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5194
	call 0c85ah		;5197   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,004h		;519a   ; el texto 4
	call dice		;519c   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;519f   ; calla
	ld a,008h		;51a2   ; la lamina 8
	ld bc,00111h		;51a4   ; el dibujo 1 de los enemigos, con los textos de la historia
	call pon_la_escena		;51a7
	ld a,004h		;51aa   ; musica de combate
	call 0c872h		;51ac   ; toca lo que diga A y, si es musica, la apunta
	ld a,005h		;51af   ; texto 05: «¡Oh! No hace falta que me lo digas. Lucharé cara a cara.»
	call dice		;51b1   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;51b4
	ld (06962h),a		;51b6   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,016h		;51b9   ; el enemigo 16 (hex.)
	call combate		;51bb
	ld a,(06962h)		;51be   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;51c1   ; ha perdido
	ret nz			;51c3
	ld a,001h		;51c4   ; los textos de la historia
	call pon_los_textos		;51c6
	call 00f87h		;51c9   ; calla
	ld a,003h		;51cc   ; musica del mapa
	call 0c872h		;51ce   ; toca lo que diga A y, si es musica, la apunta
	ld a,006h		;51d1   ; texto 06: «¡Ma Zun, prepárate!» «Aagh... Qué... vergüenza...» «¡Bien! ¡Ahora, al...
premio_del_jefe:
	call dice		;51d3   ; escribe en el cuadro el texto A de la lista de A800
L_51D6:
	ld a,003h		;51d6   ; el texto 3: un punto en cada cualidad
	call dice_y_espera		;51d8
	ld hl,0d0c6h		;51db   ; su virtud
	ld b,004h		;51de
	call sube_las_cuatro		;51e0   ; hasta 15
	call borra_el_suceso		;51e3   ; cada casilla vale una vez
	ret			;51e6
jefe_cui_liang:		; El castillo de Anding
	ld a,00bh		;51e7   ; la lamina 11
	ld bc,00102h		;51e9   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;51ec
	call 0c85ah		;51ef   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,007h		;51f2   ; texto 07: «Si cae este, el castillo de Nan'an queda cerca. ¡Id con cuidado!»
	call dice		;51f4   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;51f7
	ld (06962h),a		;51f9   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,017h		;51fc   ; el enemigo 17 (hex.)
	call combate		;51fe
	ld a,(06962h)		;5201   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5204   ; ha perdido
	ret nz			;5206
	ld a,001h		;5207   ; los textos de la historia
	call pon_los_textos		;5209
	call 00f87h		;520c   ; calla
	ld a,003h		;520f   ; musica del mapa
	call 0c872h		;5211   ; toca lo que diga A y, si es musica, la apunta
	ld a,008h		;5214
	jp premio_del_jefe		;5216
se_une_un_general:
	ld (06876h),a		;5219   ; que general es
	call carga_los_generales		;521c
	call lee_al_general		;521f   ; su nombre, lo que suma y lo que pide
	call entra_a_servir		;5222
	ret			;5225
jefe_jiang_wei:		; El castillo de Nan'an: vencido, entra a servirle
	ld a,00ch		;5226   ; la lamina 12
	ld bc,00100h		;5228   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;522b
	call 0c85ah		;522e   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,009h		;5231   ; texto 09: «Un castillo de provincias como este se aplasta de una vez.»
	call dice		;5233   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;5236   ; calla
	ld a,008h		;5239   ; la lamina 8
	ld bc,00113h		;523b   ; el dibujo 3 de los enemigos, con los textos de la historia
	call pon_la_escena		;523e
	ld a,004h		;5241   ; musica de combate
	call 0c872h		;5243   ; toca lo que diga A y, si es musica, la apunta
	ld a,00ah		;5246   ; texto 0A: «¡Esperad! No va a ser como creéis. ¡Mientras esté Jiang Wei, Boyue, no...
	call dice		;5248   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;524b
	ld (06962h),a		;524d   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,018h		;5250   ; el enemigo 18 (hex.)
	call combate		;5252
	ld a,(06962h)		;5255   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5258   ; ha perdido
	ret nz			;525a
	ld a,001h		;525b   ; los textos de la historia
	call pon_los_textos		;525d
	call 00f87h		;5260   ; calla
	ld a,003h		;5263   ; musica del mapa
	call 0c872h		;5265   ; toca lo que diga A y, si es musica, la apunta
	ld a,00bh		;5268   ; texto 0B: «Hum... Qué vergüenza.» «Jiang Wei, eres un joven que promete. ¿No...
	call dice		;526a   ; escribe en el cuadro el texto A de la lista de A800
	ld a,05dh		;526d   ; 5D: Jiang Wei, el 94 de la lista
	call se_une_un_general		;526f
	call 0c80fh		;5272   ; limpia el cuadro de texto
	ld a,001h		;5275   ; los textos de la historia
	call pon_los_textos		;5277
	jp L_51D6		;527a
jefe_xiahou_mao:		; El ultimo paso antes de Chang'an
	ld a,00ch		;527d   ; la lamina 12
	ld bc,00101h		;527f   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5282
	call 0c85ah		;5285   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00ch		;5288   ; texto 0C: «Sin tomar esto no se puede aspirar a las llanuras centrales. Tomadlo...
	call dice		;528a   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;528d   ; calla
	ld a,009h		;5290   ; la escena 9: los otros jefes
	ld bc,00110h		;5292   ; el dibujo 0 de los enemigos, con los textos de la historia
	call pon_la_escena		;5295
	ld a,004h		;5298   ; musica de combate
	call 0c872h		;529a   ; toca lo que diga A y, si es musica, la apunta
	ld a,00dh		;529d   ; texto 0D: «¡Ya estáis aquí, paletos! Por el honor de los Cao, Xiahou Mao no os...
	call dice		;529f   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;52a2
	ld (06962h),a		;52a4   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,019h		;52a7   ; el enemigo 19 (hex.)
	call combate		;52a9
	ld a,(06962h)		;52ac   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;52af   ; ha perdido
	ret nz			;52b1
	ld a,001h		;52b2   ; los textos de la historia
	call pon_los_textos		;52b4
	call 00f87h		;52b7   ; calla
	ld a,003h		;52ba   ; musica del mapa
	call 0c872h		;52bc   ; toca lo que diga A y, si es musica, la apunta
	ld a,00eh		;52bf
	jp premio_del_jefe		;52c1
jefe_zhang_he:		; La avanzada de Sima Yi: cae asaeteado
	ld a,00ch		;52c4   ; la lamina 12
	ld bc,00102h		;52c6   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;52c9
	call 0c85ah		;52cc   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00fh		;52cf   ; texto 0F: «Mi señor, ha aparecido Zhang He, la vanguardia de Sima Yi.» «Hum...
	call dice		;52d1   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;52d4
	ld (06962h),a		;52d6   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,01ah		;52d9   ; el enemigo 1A (hex.)
	call combate		;52db
	ld a,(06962h)		;52de   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;52e1   ; ha perdido
	ret nz			;52e3
	ld a,001h		;52e4   ; los textos de la historia
	call pon_los_textos		;52e6
	call 00f87h		;52e9   ; calla
	ld a,003h		;52ec   ; musica del mapa
	call 0c872h		;52ee   ; toca lo que diga A y, si es musica, la apunta
	ld a,010h		;52f1
	jp premio_del_jefe		;52f3
carros_de_hierro:		; Siete casillas de un paso: en todas espera el ejercito de Xiqiang, hasta vencer a Yueji
	call 00f87h		;52f6   ; calla
	ld a,00dh		;52f9   ; la lamina 13
	ld bc,00100h		;52fb   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;52fe
	call 0c85ah		;5301   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,011h		;5304   ; texto 11: «¿Q-qué es ese vehículo? ¡No he visto nada igual!»
	call dice		;5306   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;5309   ; calla
	ld a,009h		;530c   ; la lamina 9
	ld bc,00112h		;530e   ; la escena 9: el carro
	call pon_la_escena		;5311
	ld a,004h		;5314   ; musica de combate
	call 0c872h		;5316   ; toca lo que diga A y, si es musica, la apunta
	ld a,012h		;5319   ; texto 12: «Somos soldados del país de Xiqiang. Venimos a ayudar por encargo del...
	call dice		;531b   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;531e
	ld (06962h),a		;5320   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,01bh		;5323   ; el enemigo 1B (hex.)
	call combate		;5325
	ld a,(06962h)		;5328   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;532b   ; ha perdido
	ret nz			;532d
	call 00f87h		;532e   ; calla
	ld a,001h		;5331   ; los textos de la historia
	call pon_los_textos		;5333
	ld a,003h		;5336   ; musica del mapa
	call 0c872h		;5338   ; toca lo que diga A y, si es musica, la apunta
	ld a,013h		;533b   ; el texto 13, y la casilla sigue valiendo
	jp dice_y_espera		;533d
jefe_yueji:		; El que manda los carros. Vencido, no queda ninguno
	ld a,00dh		;5340   ; la lamina 13
	ld bc,00101h		;5342   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;5345
	call 0c85ah		;5348   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,014h		;534b   ; texto 14: «¡Oh! ¿No es aquel el grueso de Xiqiang? Bien, arreglemos cuentas con...
	call dice		;534d   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;5350   ; calla
	ld a,009h		;5353   ; la lamina 9
	ld bc,00113h		;5355   ; el dibujo 3 de los enemigos, con los textos de la historia
	call pon_la_escena		;5358
	ld a,004h		;535b   ; musica de combate
	call 0c872h		;535d   ; toca lo que diga A y, si es musica, la apunta
	ld a,015h		;5360   ; texto 15: «¿Y vosotros quiénes sois? Ah, vosotros sois las ratas que amenazan a...
	call dice		;5362   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;5365
	ld (06962h),a		;5367   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,01ch		;536a   ; el enemigo 1C (hex.)
	call combate		;536c
	ld a,(06962h)		;536f   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5372   ; ha perdido
	ret nz			;5374
	call 00f87h		;5375   ; calla
	ld a,001h		;5378   ; los textos de la historia
	call pon_los_textos		;537a
	ld a,003h		;537d   ; musica del mapa
	call 0c872h		;537f   ; toca lo que diga A y, si es musica, la apunta
	ld hl,05823h		;5382   ; borra las siete casillas de los carros
	ld de,05824h		;5385
	ld bc,0000dh		;5388   ; catorce bytes
	ld (hl),000h		;538b
	ldir		;538d
	ld a,016h		;538f
	jp premio_del_jefe		;5391
jefe_hao_zhao:		; El castillo de Chencang
	ld a,00dh		;5394   ; la lamina 13
	ld bc,00102h		;5396   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;5399
	call 0c85ah		;539c   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,017h		;539f   ; texto 17: «¡Oh! ¿Cuándo han levantado un castillo así?»
	call dice		;53a1   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;53a4   ; calla
	ld a,00ah		;53a7   ; la lamina 10
	ld bc,00110h		;53a9   ; el dibujo 0 de los enemigos, con los textos de la historia
	call pon_la_escena		;53ac
	ld a,004h		;53af   ; musica de combate
	call 0c872h		;53b1   ; toca lo que diga A y, si es musica, la apunta
	ld a,018h		;53b4   ; texto 18: «Soy Hao Zhao, el que guarda el castillo de Chencang. ¡Si queréis Wei...
	call dice		;53b6   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;53b9
	ld (06962h),a		;53bb   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,01dh		;53be   ; el enemigo 1D (hex.)
	call combate		;53c0
	ld a,(06962h)		;53c3   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;53c6   ; ha perdido
	ret nz			;53c8
	call 00f87h		;53c9   ; calla
	ld a,001h		;53cc   ; los textos de la historia
	call pon_los_textos		;53ce
	ld a,003h		;53d1   ; musica del mapa
	call 0c872h		;53d3   ; toca lo que diga A y, si es musica, la apunta
	ld a,019h		;53d6
	jp premio_del_jefe		;53d8
suceso_jieting:		; Acampa en lo alto y lo cercan: hay que sacar un 1 o un 6
	ld a,00eh		;53db   ; la lamina 14
	ld bc,00100h		;53dd   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;53e0
	ld a,01ah		;53e3   ; texto 1A: «Hoy acamparemos aquí, en Jieting.» El ejército de [héroe] monta el...
	call dice		;53e5   ; escribe en el cuadro el texto A de la lista de A800
	call 0c85ah		;53e8   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,01bh		;53eb   ; texto 1B: «¡M-mi señor, algo grave! ¡El ejército de Wei ha rodeado el pie del...
	call dice		;53ed   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;53f0   ; el ordenador solo hace una pausa
	ld a,001h		;53f3   ; un dado
	call echa_los_dados		;53f5
	call espera_los_dados		;53f8   ; hasta que se paren todos
	call 0c80fh		;53fb   ; limpia el cuadro de texto
	call suma_los_dados		;53fe
	cp 001h		;5401
	jr z,sale_del_cerco		;5403
	cp 006h		;5405
	jr z,sale_del_cerco		;5407
	xor a			;5409
	ld (04713h),a		;540a   ; lo que ha salido, o los pasos que quedan
	ld hl,0d0e2h		;540d   ; bit 0: se queda aqui
	set 0,(hl)		;5410   ; aviso 0: retenido
	ld hl,suceso_jieting		;5412
	ld (0d0e3h),hl		;5415   ; la rutina que lo retiene
	ld a,008h		;5418   ; en el proximo turno, lo mismo
	call 0c872h		;541a   ; toca lo que diga A y, si es musica, la apunta
	ld a,01dh		;541d   ; texto 1D: El ejército de [héroe] baja del monte con un ímpetu tremendo. «Je, je...
	call dice		;541f   ; escribe en el cuadro el texto A de la lista de A800
	call borra_los_dados		;5422   ; las seis fichas de los dados, a cero
	ld a,00eh		;5425   ; el fuego
	ld bc,00101h		;5427   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;542a
	call 0c85ah		;542d   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,01eh		;5430   ; texto 1E: «¡Aaah! ¡N-no puede ser! ¡Atrás todos!» [héroe] vuelve como puede a lo...
	jp dice		;5432   ; escribe en el cuadro el texto A de la lista de A800
sale_del_cerco:
	ld hl,05862h		;5435   ; la casilla de Jieting
	ld b,001h		;5438
	call borra_de_la_lista		;543a
	call suelta_a_los_retenidos		;543d   ; A los que esten en esta misma casilla
	ld a,001h		;5440   ; y anda un paso
	ld (04713h),a		;5442   ; lo que ha salido, o los pasos que quedan
	ld a,01ch		;5445   ; texto 1C: El ejército de [héroe] baja del monte con un ímpetu tremendo y rompe el...
	call dice		;5447   ; escribe en el cuadro el texto A de la lista de A800
	jp borra_los_dados		;544a   ; las seis fichas de los dados, a cero
jefe_cao_zhen:		; El general en jefe de Wei
	call 00f87h		;544d   ; calla
	ld a,00eh		;5450   ; la lamina 14
	ld bc,00102h		;5452   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;5455
	call 0c85ah		;5458   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,00ah		;545b   ; la lamina 10
	ld bc,00111h		;545d   ; el dibujo 1 de los enemigos, con los textos de la historia
	call pon_la_escena		;5460
	ld a,004h		;5463   ; musica de combate
	call 0c872h		;5465   ; toca lo que diga A y, si es musica, la apunta
	ld a,01fh		;5468   ; texto 1F: «¿Tú eres Cao Zhen?» «El mismo: del clan de los Cao y general en jefe...
	call dice		;546a   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;546d
	ld (06962h),a		;546f   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,01eh		;5472   ; el enemigo 1E (hex.)
	call combate		;5474
	ld a,(06962h)		;5477   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;547a   ; ha perdido
	ret nz			;547c
	call 00f87h		;547d   ; calla
	ld a,001h		;5480   ; los textos de la historia
	call pon_los_textos		;5482
	ld a,003h		;5485   ; musica del mapa
	call 0c872h		;5487   ; toca lo que diga A y, si es musica, la apunta
	ld a,020h		;548a
	jp premio_del_jefe		;548c
jefe_sima_yi:		; Las llanuras de Wuzhang
	ld a,00fh		;548f   ; la lamina 15
	ld bc,00100h		;5491   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;5494
	call 0c85ah		;5497   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,021h		;549a   ; texto 21: «Por fin hemos llegado. Esta será seguramente la mayor batalla. Luchad...
	call dice		;549c   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;549f   ; calla
	ld a,00ah		;54a2   ; la lamina 10
	ld bc,00112h		;54a4   ; el dibujo 2 de los enemigos, con los textos de la historia
	call pon_la_escena		;54a7
	ld a,004h		;54aa   ; musica de combate
	call 0c872h		;54ac   ; toca lo que diga A y, si es musica, la apunta
	ld a,022h		;54af   ; texto 22: «¿Con qué derecho invadís Wei?» «¡Calla! El emperador de Wei es el gran...
	call dice		;54b1   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;54b4
	ld (06962h),a		;54b6   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,01fh		;54b9   ; el enemigo 1F (hex.)
	call combate		;54bb
	ld a,(06962h)		;54be   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;54c1   ; ha perdido
	ret nz			;54c3
	call 00f87h		;54c4   ; calla
	ld a,001h		;54c7   ; los textos de la historia
	call pon_los_textos		;54c9
	ld a,00fh		;54cc   ; el dibujo de Sima Yi vencido
	ld bc,00101h		;54ce   ; el dibujo 1, con los textos de la historia
	call pon_la_escena		;54d1
	call 0c85ah		;54d4   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,003h		;54d7   ; musica del mapa
	call 0c872h		;54d9   ; toca lo que diga A y, si es musica, la apunta
	ld a,023h		;54dc
	jp premio_del_jefe		;54de
jefe_sima_shi_y_sima_zhao:		; Chang'an: los dos hijos de Sima Yi, uno detras de otro
	ld a,00fh		;54e1   ; la lamina 15
	ld bc,00102h		;54e3   ; el dibujo 2, con los textos de la historia
	call pon_la_escena		;54e6
	call 0c85ah		;54e9   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,024h		;54ec   ; texto 24: «¡Mirad, aquello es la capital, Chang'an! En cuanto caiga, Wei será...
	call dice		;54ee   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;54f1   ; calla
	ld a,00ah		;54f4   ; la lamina 10
	ld bc,00113h		;54f6   ; el dibujo 3 de los enemigos, con los textos de la historia
	call pon_la_escena		;54f9
	ld a,004h		;54fc   ; musica de combate
	call 0c872h		;54fe   ; toca lo que diga A y, si es musica, la apunta
	ld a,025h		;5501   ; texto 25: «¡Espera! ¡No va a ser tan fácil!» «¡Somos los hermanos Sima Shi y Sima...
	call dice		;5503   ; escribe en el cuadro el texto A de la lista de A800
	ld a,001h		;5506
	ld (06962h),a		;5508   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ld a,020h		;550b   ; el enemigo 20 (hex.)
	call combate		;550d
	ld a,(06962h)		;5510   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;5513   ; ha perdido
	ret nz			;5515
	ld a,021h		;5516   ; y el 21 (hex.)
	call combate		;5518
	ld a,(06962h)		;551b   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 2,a		;551e   ; ha perdido
	ret nz			;5520
	call 00f87h		;5521   ; calla
	ld a,010h		;5524   ; el dibujo de la escena 10 (hex.)
	ld bc,00100h		;5526   ; el dibujo 0, con los textos de la historia
	call pon_la_escena		;5529
	call 0c85ah		;552c   ; pasa el dibujo que hay preparado a la ventana grande
	ld a,003h		;552f   ; musica del mapa
	call 0c872h		;5531   ; toca lo que diga A y, si es musica, la apunta
	ld a,026h		;5534   ; texto 26: «Aagh... Perdonad, majestad... Perdonad que los Sima, sin fuerzas para...
	call dice		;5536   ; escribe en el cuadro el texto A de la lista de A800
	ld a,0ffh		;5539   ; FF: ha ganado la partida
	ld (06962h),a		;553b   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ret			;553e
sube_las_cuatro:		; Hasta 15
	ld a,(hl)			;553f   ; 15 es lo mas que hay
	cp 00fh		;5540
	jr z,L_5545		;5542
	inc (hl)			;5544
L_5545:
	inc hl			;5545
	djnz sube_las_cuatro		;5546
	ret			;5548
sube_una_cualquiera:		; Virtud, inteligencia o fuerza
	call 0c84eh		;5549   ; un numero al azar de 0 a 255, en A
L_554C:
	sub 003h		;554c   ; al azar, entre tres
	jr nc,L_554C		;554e
	add a,009h		;5550   ; +6, +7 o +8
	ld e,a			;5552
	ld d,000h		;5553   ; la ficha
	ld hl,0d0c0h		;5555   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;5558   ; el sitio de la cualidad
	ld a,(hl)			;5559
	cp 00fh		;555a   ; 15 es lo mas que hay
	ret z			;555c
	inc (hl)			;555d
	ret			;555e
cuantos_se_van:		; La decima parte de sus hombres, por 1, 2 o 3. Nadie llega: el campo de batalla no tiene casilla en esta historia
	ld h,00ah		;555f   ; entre 10
	call 0c842h		;5561   ; L entre H: queda el cociente en L y el resto en H
	push hl			;5564
	call 0c84eh		;5565   ; un numero al azar de 0 a 255, en A
	pop hl			;5568   ; al azar: 1, 2 o 3 veces
	and 003h		;5569   ; al azar, de 0 a 3
	jr z,L_5580		;556b
	cp 001h		;556d
	jr z,L_5577		;556f
	cp 002h		;5571
	jr z,L_557C		;5573
	jr L_5580		;5575
L_5577:
	ld a,l			;5577
	add a,l			;5578
	ld l,a			;5579
	jr L_5580		;557a
L_557C:
	ld a,l			;557c
	add a,l			;557d
	add a,l			;557e
	ld l,a			;557f
L_5580:
	push hl			;5580
	ld h,000h		;5581
	call numero		;5583   ; HL en cinco letras, sin ceros delante
	pop hl			;5586
	ret			;5587
pierde_unos_cuantos:		; Tampoco llega nadie
	ld hl,(0d0c2h)		;5588   ; sus hombres
	call cuantos_se_van		;558b   ; la decima parte de sus hombres, por 1, 2 o 3
	ld a,(0d0c2h)		;558e   ; sus hombres
	sub l			;5591
	jr c,no_queda_nadie		;5592   ; no baja de cero
	ld (0d0c2h),a		;5594   ; sus hombres
	ret			;5597
no_queda_nadie:
	xor a			;5598
	ld (0d0c2h),a		;5599   ; sus hombres
	ret			;559c
dice_y_espera:
	call dice		;559d   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;55a0   ; el ordenador solo hace una pausa
espera_la_barra:		; El ordenador solo hace una pausa
	call 0c86ch		;55a3   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr c,L_55B5		;55a6
	call espera_un_cuadro		;55a8
	ld a,(0cf49h)		;55ab   ; lo que se acaba de apretar
	bit 4,a		;55ae   ; la barra
	jr z,espera_la_barra		;55b0
	jp 0c80fh		;55b2   ; limpia el cuadro de texto
L_55B5:
	call 0c86fh		;55b5   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c80fh		;55b8   ; limpia el cuadro de texto
suelta_a_los_retenidos:		; A los que esten en esta misma casilla
	ld iy,0d000h		;55bb   ; las fichas de los cuatro
	ld b,004h		;55bf
L_55C1:
	bit 0,(iy+022h)		;55c1   ; bit 0: retenido
	jr z,L_55D9		;55c5
	ld hl,(0d0d9h)		;55c7   ; en que casilla esta
	ld e,(iy+019h)		;55ca   ; esta en la misma casilla
	ld d,(iy+01ah)		;55cd   ; su casilla, el byte alto
	xor a			;55d0
	sbc hl,de		;55d1
	jr nz,L_55D9		;55d3
	res 0,(iy+022h)		;55d5   ; ya puede seguir
L_55D9:
	ld de,00030h		;55d9   ; 48 bytes por ficha
	add iy,de		;55dc
	djnz L_55C1		;55de
	ld hl,0d0e2h		;55e0   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 0,(hl)		;55e3   ; aviso 0: retenido
	ret			;55e5
borra_el_suceso:		; Cada casilla vale una vez
	ld hl,(056fdh)		;55e6   ; la casilla del suceso en la lista
	ld (hl),000h		;55e9
	inc hl			;55eb
	ld (hl),000h		;55ec
	ret			;55ee
borra_de_la_lista:
	ld e,(hl)			;55ef   ; la casilla de la lista
	inc hl			;55f0
	ld d,(hl)			;55f1
	inc hl			;55f2
	push hl			;55f3
	ld hl,(0d0d9h)		;55f4   ; en que casilla esta
	xor a			;55f7
	sbc hl,de		;55f8   ; es donde esta?
	jr z,borra_esa		;55fa
	pop hl			;55fc
	djnz borra_de_la_lista		;55fd
	ret			;55ff
borra_esa:
	pop hl			;5600
	dec hl			;5601
	ld (hl),000h		;5602   ; el byte alto, a cero
	dec hl			;5604
	ld (hl),000h		;5605   ; y el bajo
	ret			;5607
pon_la_escena:		; A = que lamina; B = que textos; C = que dibujo, de 0 a 2
	ld hl,056e9h		;5608   ; que lamina hay cargada
	cp (hl)			;560b   ; es la que esta puesta
	jr nz,carga_la_lamina		;560c
	ld a,b			;560e
	inc hl			;560f
	inc hl			;5610
	cp (hl)			;5611
	jr z,coloca_el_dibujo		;5612
	ld (056eah),bc		;5614   ; que dibujo de la lamina
	jr y_sus_textos		;5618
carga_la_lamina:
	ld (056e9h),a		;561a   ; que lamina hay cargada
	ld (056eah),bc		;561d   ; que dibujo de la lamina
	ld l,a			;5621
	ld h,000h		;5622   ; tres bytes cada una: sector y cuantos
	ld e,a			;5624
	ld d,000h		;5625
	add hl,hl			;5627
	add hl,de			;5628
	ld de,056ffh		;5629   ; los sectores de cada lamina
	add hl,de			;562c
	ld e,(hl)			;562d
	inc hl			;562e
	ld d,(hl)			;562f
	inc hl			;5630
	ld b,(hl)			;5631
	ex de,hl			;5632
	call 0c80ch		;5633   ; B sectores desde el HL, a 8000
	call 0c800h		;5636   ; quita la interrupcion de cuadro en R#1
	ld hl,08000h		;5639   ; la lista de los nombres de los generales
	ld de,08000h		;563c
	call 0c821h		;563f   ; a la VRAM
	call 0c803h		;5642   ; la vuelve a poner
	call espera_un_cuadro		;5645
y_sus_textos:
	ld hl,00084h		;5648
	ld a,(056ebh)		;564b   ; que textos hay cargados
	or a			;564e
	jr z,L_5654		;564f
	ld hl,001c0h		;5651
L_5654:
	call lee_los_textos		;5654
	ld bc,(056eah)		;5657   ; que dibujo de la lamina
coloca_el_dibujo:
	ld a,c			;565b   ; bit 4: es un enemigo
	bit 4,a		;565c
	jr nz,coloca_al_enemigo		;565e
	ld l,038h		;5660   ; 56 lineas cada uno
	call 0c84bh		;5662   ; A por L, en DE
	ld a,e			;5665
	ld (056efh),a		;5666
	xor a			;5669
	ld (056edh),a		;566a   ; la orden que coloca un dibujo de 112 por 112
	ld (056f3h),a		;566d   ; la mitad de arriba o la de abajo
	ld hl,056edh		;5670   ; la orden que coloca un dibujo de 112 por 112
	call 0c806h		;5673   ; la mitad de arriba
	ld a,070h		;5676
	ld (056edh),a		;5678   ; la orden que coloca un dibujo de 112 por 112
	ld a,038h		;567b
	ld (056f3h),a		;567d   ; la mitad de arriba o la de abajo
	ld hl,056edh		;5680   ; la orden que coloca un dibujo de 112 por 112
	jp 0c806h		;5683   ; y la de abajo
coloca_al_enemigo:
	ld b,000h		;5686
	bit 2,a		;5688   ; bit 2: la segunda fila
	jr z,L_568E		;568a
	ld b,058h		;568c
L_568E:
	ld a,b			;568e
	ld (073aah),a		;568f
	ld a,c			;5692   ; 88 lineas cada fila
	and 003h		;5693
	ld l,038h		;5695
	call 0c84bh		;5697   ; 56 puntos cada uno
	ld a,e			;569a
	ld (073a8h),a		;569b   ; la columna del enemigo en la lamina
	ld hl,073a8h		;569e   ; la columna del enemigo en la lamina
	jp 0c806h		;56a1   ; da al VDP la orden de 15 bytes de HL
vuelve_la_musica_del_mapa:
	call 00f87h		;56a4   ; calla
	ld a,003h		;56a7   ; musica del mapa
	jp 00fc3h		;56a9   ; toca lo que diga A
pon_los_textos:		; A = 0, los comunes; 1, los de la historia. Si no estan ya
	ld hl,056ebh		;56ac   ; que textos hay cargados
	cp (hl)			;56af
	ret z			;56b0
	ld (hl),a			;56b1
	ld hl,00084h		;56b2
	or a			;56b5
	jr z,lee_los_textos		;56b6
	ld hl,001c0h		;56b8
lee_los_textos:
	ld (0cfaeh),hl		;56bb   ; el sector que se lee
	call 0c860h		;56be   ; vuelve a poner la BIOS
L_56C1:
	ld hl,(0cfaeh)		;56c1   ; el sector que se lee
	ld de,0a800h		;56c4   ; a A800
	ld b,00bh		;56c7   ; 11 sectores
	xor a			;56c9
	call 0c103h		;56ca   ; lee B sectores desde el HL en DE
	jr c,L_56C1		;56cd
	jp 0c85dh		;56cf   ; pone la RAM donde esta la BIOS
suma_una_cualidad:		; E = cual. Hasta 15
	ld d,000h		;56d2   ; la ficha
	ld hl,0d0c0h		;56d4   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;56d7   ; el sitio de la cualidad
	ld a,(hl)			;56d8
	cp 00fh		;56d9   ; 15 es lo mas que hay
	ret z			;56db
	inc (hl)			;56dc
	ret			;56dd
resta_una_cualidad:		; No baja de 0
	ld d,000h		;56de
	ld hl,0d0c0h		;56e0   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;56e3
	ld a,(hl)			;56e4
	or a			;56e5
	ret z			;56e6
	dec (hl)			;56e7
	ret			;56e8

; ----------------------------------------------------------------------
; DATOS que_lamina_hay_cargada: Que lamina hay cargada
;   0x56e9..0x56ea  (1 bytes)
DATA_que_lamina_hay_cargada:
	defb 0ffh	; 56e9

; ----------------------------------------------------------------------
; DATOS que_dibujo_de_la_lamina: Que dibujo de la lamina
;   0x56ea..0x56eb  (1 bytes)
DATA_que_dibujo_de_la_lamina:
	defb 000h	; 56ea

; ----------------------------------------------------------------------
; DATOS que_textos_hay_cargados: Que textos hay cargados
;   0x56eb..0x56ec  (1 bytes)
DATA_que_textos_hay_cargados:
	defb 0ffh	; 56eb

; ----------------------------------------------------------------------
; DATOS 1_en_8000_estan_los_generales_y: 1: en 8000 estan los generales y no
;   la ciudad
;   0x56ec..0x56ed  (1 bytes)
DATA_56EC:
	defb 001h	; 56ec

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_un_dibujo_de: La orden que coloca un dibujo de 112
;   por 112
;   0x56ed..0x56f3  (6 bytes)
DATA_la_orden_que_coloca_un_dibujo_de:
	defb 000h,000h,000h,001h,090h,000h	; 56ed

; ----------------------------------------------------------------------
; DATOS la_mitad_de_arriba_o_la_de: La mitad de arriba o la de abajo
;   0x56f3..0x56fc  (9 bytes)
DATA_la_mitad_de_arriba_o_la_de:
	defb 000h,002h,070h,000h,038h,000h,000h,000h,0d0h	; 56f3  ..p.8....

; ----------------------------------------------------------------------
; DATOS lo_que_contestara_el_ordenador: Lo que contestara el ordenador
;   0x56fc..0x56fd  (1 bytes)
DATA_lo_que_contestara_el_ordenador:
	defb 000h	; 56fc

; ----------------------------------------------------------------------
; DATOS la_casilla_del_suceso_en_la_lista: La casilla del suceso en la lista
;   0x56fd..0x56ff  (2 bytes)
DATA_la_casilla_del_suceso_en_la_lista:
	defb 000h,000h	; 56fd

; ----------------------------------------------------------------------
; DATOS los_sectores_de_cada_lamina: Los sectores de cada lamina
;   0x56ff..0x5738  (57 bytes)
DATA_los_sectores_de_cada_lamina:
	defb 098h,000h,01dh,0b5h,000h,01dh,0d2h,000h,020h,0f2h,000h,00ah,011h,002h,01ah,0cch	; 56ff  ........ .......
	defb 001h,01fh,0ebh,001h,015h,000h,002h,011h,0e1h,003h,011h,0f2h,003h,012h,004h,004h	; 570f  ................
	defb 016h,044h,003h,01eh,062h,003h,020h,082h,003h,01dh,09fh,003h,01ch,0bbh,003h,01ah	; 571f  .D..b. .........
	defb 0d5h,003h,00ch,01ah,004h,00fh,029h,004h,015h	; 572f  ......)..

; ----------------------------------------------------------------------
; DATOS que_pasa_en_cada_casilla: Que pasa en cada casilla
;   0x5738..0x5758  (32 bytes)
DATA_que_pasa_en_cada_casilla:
	defb 00dh,036h,04eh,0b9h,00ah,07bh,00ah,09ch,009h,00ch,009h,010h,008h,017h,007h,084h	; 5738  .6N..{..........
	defb 006h,0a7h,005h,0d2h,004h,0b6h,004h,06fh,002h,0b5h,001h,0d3h,000h,00ch,089h,04eh	; 5748  .......o.......N

; ----------------------------------------------------------------------
; DATOS las_casillas_de_rio: Las casillas de rio
;   0x5758..0x5803  (171 bytes)
DATA_las_casillas_de_rio:
	defb 094h,00ah,017h,00ah,0fch,009h,05ch,009h,0b2h,008h,046h,008h,0b1h,006h,0f9h,005h	; 5758  ......\...F.....
	defb 083h,004h,0d7h,003h,0aah,002h,0e6h,001h,005h,0e5h,04eh,0cch,009h,056h,008h,039h	; 5768  ..........N..V.9
	defb 005h,088h,003h,0cch,000h,004h,0feh,04eh,0c4h,008h,089h,006h,0dch,004h,0adh,002h	; 5778  .......N........
	defb 010h,024h,04fh,05bh,00ah,0b4h,009h,066h,009h,0f0h,008h,0fch,008h,0cbh,007h,01ah	; 5788  .$O[...f........
	defb 007h,00dh,007h,005h,006h,0aah,005h,0ebh,004h,04ch,004h,074h,003h,054h,002h,0edh	; 5798  .........L.t.T..
	defb 001h,043h,001h,011h,03ch,04fh,0b2h,00ah,0b6h,009h,029h,009h,059h,008h,014h,008h	; 57a8  .C..<O....).Y...
	defb 0e7h,007h,08fh,007h,00ah,007h,087h,006h,0f3h,005h,0ach,005h,0b0h,004h,0a7h,004h	; 57b8  ................
	defb 01bh,004h,079h,002h,0f3h,001h,06eh,001h,00bh,09ch,04fh,0d1h,00ah,0d7h,009h,0bch	; 57c8  ..y...n...O.....
	defb 009h,072h,008h,006h,008h,0afh,006h,0f7h,005h,043h,004h,097h,003h,0a8h,002h,0a6h	; 57d8  .r.......C......
	defb 001h,00ah,000h,050h,02ah,009h,025h,009h,009h,007h,02bh,006h,0a9h,005h,0fbh,004h	; 57e8  ...P*.%...+.....
	defb 058h,004h,067h,003h,076h,002h,0a7h,002h,001h,032h,050h	; 57f8  X.g.v....2P

; ----------------------------------------------------------------------
; DATOS la_casilla_de_nieve: La casilla de nieve
;   0x5803..0x5823  (32 bytes)
DATA_la_casilla_de_nieve:
	defb 087h,003h,002h,08bh,050h,077h,002h,0d1h,000h,003h,09eh,050h,099h,008h,0e3h,000h	; 5803  ....Pw.....P....
	defb 0cah,000h,004h,009h,051h,055h,00bh,08fh,00bh,048h,00bh,04bh,00ah,007h,0f6h,052h	; 5813  ....QU...H.K...R

; ----------------------------------------------------------------------
; DATOS las_siete_casillas_de_los_carros_de: Las siete casillas de los carros
;   de hierro
;   0x5823..0x5832  (15 bytes)
DATA_las_siete_casillas_de_los_carros_de:
	defb 023h,004h,003h,004h,0e3h,003h,0c3h,003h,0a3h,003h,0a4h,003h,084h,003h,000h	; 5823  #..............

; ----------------------------------------------------------------------
; DATOS las_casillas_de_los_jefes: Las casillas de los jefes
;   0x5832..0x5862  (48 bytes)
DATA_las_casillas_de_los_jefes:
	defb 001h,0e1h,054h,0bch,000h,001h,049h,051h,0cfh,009h,001h,08fh,051h,093h,007h,001h	; 5832  ..T...IQ....Q...
	defb 0e7h,051h,0bch,006h,001h,026h,052h,0e6h,006h,001h,07dh,052h,074h,005h,001h,0c4h	; 5842  .Q...&R...}Rt...
	defb 052h,047h,002h,001h,040h,053h,064h,003h,001h,094h,053h,039h,003h,001h,0dbh,053h	; 5852  RG..@Sd...S9...S

; ----------------------------------------------------------------------
; DATOS la_casilla_de_jieting: La casilla de Jieting
;   0x5862..0x5878  (22 bytes)
DATA_la_casilla_de_jieting:
	defb 013h,004h,001h,04dh,054h,026h,005h,001h,08fh,054h,087h,000h,000h,044h,041h,054h	; 5862  ...MT&...T...DAT
	defb 041h,020h,045h,04eh,044h,021h	; 5872

; ======================================================================
; CODIGO 0x5878..0x6009  (1937 bytes)
; ======================================================================


combate:		; A = contra quien
	dec a			;5878
	ld (0699ch),a		;5879   ; que enemigo es
	ld e,a			;587c   ; donde esta su dibujo
	ld hl,06a28h		;587d   ; el dibujo de cada enemigo: lamina y sitio
	call byte_de_la_tabla		;5880
	or a			;5883
	jr z,L_5898		;5884
	ld e,a			;5886   ; los cuatro bits de abajo: el sitio
	and 00fh		;5887
	set 4,a		;5889   ; bit 4: es un enemigo
	ld c,a			;588b
	ld a,e			;588c   ; los de arriba: la lamina
	and 0f0h		;588d
	rrca			;588f
	rrca			;5890
	rrca			;5891
	rrca			;5892
	ld b,000h		;5893
	call pon_la_escena		;5895
L_5898:
	xor a			;5898   ; los textos comunes
	call pon_los_textos		;5899
	call trae_al_enemigo		;589c   ; sus numeros
	ld a,(0d0c5h)		;589f   ; su DF
	ld (06965h),a		;58a2   ; la DF de ahora: una tactica la sube solo para este combate
	call 00f87h		;58a5   ; calla
	ld a,006h		;58a8   ; musica del ultimo combate
	ld hl,06962h		;58aa   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 6,(hl)		;58ad   ; el ultimo combate
	jr nz,L_58B9		;58af
	ld a,004h		;58b1   ; musica de combate
	bit 0,(hl)		;58b3   ; contra un jefe
	jr z,L_58B9		;58b5
	ld a,005h		;58b7   ; musica de jefe
L_58B9:
	call 0c872h		;58b9   ; toca lo que diga A y, si es musica, la apunta
	ld bc,(0d0c1h)		;58bc   ; que heroe es
	ld a,001h		;58c0   ; cara de combate
	call pinta_la_cara		;58c2
	call 0c80fh		;58c5   ; limpia el cuadro de texto
	ld hl,06a1ch		;58c8   ; «Aparece n1»
	call 0c851h		;58cb   ; escribe el texto de HL en el cuadro
	call 0c86fh		;58ce   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;58d1   ; limpia el cuadro de texto
	ld a,001h		;58d4
	ld (06964h),a		;58d6   ; a quien le toca pegar: 0 el jugador
	ld hl,06962h		;58d9   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 7,(hl)		;58dc   ; dentro de un combate
siguiente_golpe:
	ld hl,06962h		;58de   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	res 1,(hl)		;58e1   ; vuelve a contar la DF del enemigo
	ld a,(06964h)		;58e3   ; a quien le toca pegar: 0 el jugador
	xor 001h		;58e6   ; uno cada vez
	ld (06964h),a		;58e8   ; a quien le toca pegar: 0 el jugador
	jp nz,golpe_del_enemigo		;58eb
tu_golpe:
	ld a,024h		;58ee   ; texto 24: Luchar / Táctica / Objeto / Huir
	call dice		;58f0   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,069d3h		;58f3   ; donde va la flecha de cada orden
	ld a,020h		;58f6
	call abre_el_menu		;58f8
elige_la_orden:
	call 0c86ch		;58fb   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_590A		;58fe
	call piensa_en_el_combate		;5900   ; que piense el ordenador
	ld a,014h		;5903   ; ruido de aceptar
	call 0c872h		;5905   ; toca lo que diga A y, si es musica, la apunta
	jr ha_elegido		;5908
L_590A:
	call mueve_y_mira		;590a
	ld a,(069cdh)		;590d   ; 1: se ha dejado el menu
	or a			;5910
	jr nz,elige_la_orden		;5911
ha_elegido:
	call 0c80fh		;5913   ; limpia el cuadro de texto
	ld a,(069cch)		;5916   ; la opcion senalada
	ld de,06966h		;5919   ; que hace cada orden del combate
	call 0c866h		;591c   ; HL = la entrada A de la lista de direcciones DE
	jp (hl)			;591f   ; salta ahi
orden_luchar:
	ld a,026h		;5920   ; texto 26: ¡[héroe] ataca!
	call dice		;5922   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5925   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,(0d0deh)		;5928   ; los dados del ataque
	ld de,(0d0dfh)		;592b   ; los puntos fijos de su ataque
	call escribe_los_dados		;592f   ; «nD+n =»
	ld a,(0d0dfh)		;5932   ; los puntos fijos de su ataque
	ld (069adh),a		;5935   ; los puntos fijos
	ld a,(0d0deh)		;5938   ; los dados de su ataque
golpe_al_enemigo:
	call echa_y_suma		;593b   ; los dados, mas los puntos fijos
	ld a,(06a18h)		;593e   ; su DF
	ld hl,06962h		;5941   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 1,(hl)		;5944   ; bit 1: las tacticas no miran la DF
	jr z,L_5949		;5946
	xor a			;5948   ; sin DF
L_5949:
	ld l,a			;5949
	ld (0699dh),a		;594a   ; la DF que queda por quitar
	call numero_corto		;594d
	ld a,027h		;5950   ; texto 27: DF de [rival] = [n]
	ld de,09048h		;5952
	call dice_en		;5955
	call 0c86fh		;5958   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;595b   ; las seis fichas de los dados, a cero
	xor a			;595e
	ld (0699eh),a		;595f   ; los hombres que ha quitado
	call quita_de_uno_en_uno		;5962   ; primero la DF y luego los hombres
	call 0c80fh		;5965   ; limpia el cuadro de texto
	ld a,(06a15h)		;5968   ; los hombres del enemigo
	or a			;596b   ; le quedan hombres
	jr z,has_ganado		;596c
	jp siguiente_golpe		;596e
has_ganado:
	ld hl,06962h		;5971   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 1,(hl)		;5974   ; sin contar la DF
	ld hl,(06a19h)		;5976   ; el dinero que da
	call numero		;5979   ; el dinero, sin ceros delante
	ld hl,048a7h		;597c   ; las cuatro ultimas cifras
	ld (0cfbfh),hl		;597f   ; las cifras del numero
	ld a,02ch		;5982   ; texto 2C: ¡[rival] ha caído! Consigues [n] monedas
	call dice		;5984   ; escribe en el cuadro el texto A de la lista de A800
	call 00f87h		;5987   ; calla
	ld a,018h		;598a   ; musica de victoria
	call 0c872h		;598c   ; toca lo que diga A y, si es musica, la apunta
	ld bc,(0d0c1h)		;598f   ; que heroe es
	ld a,002h		;5993   ; cara contenta
	call pinta_la_cara		;5995   ; cara contenta
	ld hl,0d0ebh		;5998   ; los combates que lleva ganados
	inc (hl)			;599b
	ld a,(hl)			;599c
	cp 003h		;599d   ; cada tres, un punto mas en una cualidad
	jr nz,L_59A6		;599f
	ld (hl),000h		;59a1
	call sube_una_cualquiera		;59a3   ; virtud, inteligencia o fuerza
L_59A6:
	ld hl,048a9h		;59a6   ; las dos ultimas cifras
	ld (0cfbfh),hl		;59a9   ; las cifras del numero
	ld hl,(06a19h)		;59ac   ; el dinero que da
	ld de,(0d0cah)		;59af   ; su dinero
	add hl,de			;59b3
	ex de,hl			;59b4   ; nunca mas de 9999
	ld hl,02706h		;59b5
	xor a			;59b8
	sbc hl,de		;59b9
	jr nc,L_59C0		;59bb
	ld de,02706h		;59bd
L_59C0:
	ld (0d0cah),de		;59c0   ; su dinero
	call pon_el_dinero		;59c4
cierra_el_combate:
	ld hl,069bdh		;59c7   ; la orden que borra la ventana de la derecha
	call 0c806h		;59ca   ; da al VDP la orden de 15 bytes de HL
	call espera_un_poco		;59cd
	call 0c86fh		;59d0   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06965h)		;59d3   ; la DF, como estaba
	ld (0d0c5h),a		;59d6   ; su DF
	call pon_la_df		;59d9
	xor a			;59dc
	ld (04713h),a		;59dd   ; lo que ha salido, o los pasos que quedan
	jp 0c80fh		;59e0   ; limpia el cuadro de texto
echa_y_suma:		; Los dados, mas los puntos fijos
	call echa_los_dados		;59e3
	call espera_los_dados		;59e6   ; hasta que se paren todos
	call suma_los_dados		;59e9
	ld hl,069adh		;59ec   ; lo que se suma aparte
	add a,(hl)			;59ef
	ld (04713h),a		;59f0   ; lo que ha salido, o los pasos que quedan
	ld l,a			;59f3
	call numero_corto		;59f4
	ld hl,048a9h		;59f7   ; las dos ultimas cifras
	ld de,08870h		;59fa
	jp 0c854h		;59fd   ; escribe el texto de HL en la columna E y la linea D
quita_de_uno_en_uno:		; Primero la DF y luego los hombres
	call 0c86ch		;5a00   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_5A0B		;5a03
	ld a,(0cf55h)		;5a05   ; 1: sin animaciones (F2)
	or a			;5a08
	jr nz,L_5A15		;5a09
L_5A0B:
	ld a,0fdh		;5a0b   ; tres cuadros por punto
	call 0c839h		;5a0d   ; espera: A vale 256 menos los cuadros
	ld a,011h		;5a10   ; un ruido por punto
	call 0c872h		;5a12   ; toca lo que diga A y, si es musica, la apunta
L_5A15:
	ld hl,04713h		;5a15   ; lo que ha salido, o los pasos que quedan
	ld a,(hl)			;5a18
	or a			;5a19
	jr z,dice_lo_que_quito		;5a1a
	dec (hl)			;5a1c   ; un punto menos de golpe
	ld l,(hl)			;5a1d
	ld de,08870h		;5a1e
	call pon_dos_cifras		;5a21
	ld hl,0699dh		;5a24   ; la DF que queda por quitar
	ld a,(hl)			;5a27
	or a			;5a28
	jr z,quita_un_hombre		;5a29
	dec (hl)			;5a2b   ; un punto menos de golpe
	ld l,(hl)			;5a2c
	ld de,(0cfabh)		;5a2d   ; la columna donde se ha escrito el numero
	ld d,090h		;5a31
	call pon_dos_cifras		;5a33
	jr quita_de_uno_en_uno		;5a36
quita_un_hombre:
	ld hl,06a15h		;5a38   ; los hombres del enemigo
	ld de,070e0h		;5a3b
	ld a,(06964h)		;5a3e   ; a quien le toca
	or a			;5a41
	jr z,L_5A4A		;5a42
	ld hl,0d0c2h		;5a44   ; sus hombres
	ld de,05828h		;5a47
L_5A4A:
	ld a,(hl)			;5a4a
	or a			;5a4b
	jr z,dice_lo_que_quito		;5a4c
	dec (hl)			;5a4e
	ld l,(hl)			;5a4f
	call pon_tres_cifras		;5a50
	ld hl,0699eh		;5a53   ; los hombres que ha quitado
	inc (hl)			;5a56
	jr quita_de_uno_en_uno		;5a57
dice_lo_que_quito:
	ld hl,(0699eh)		;5a59   ; los hombres que ha quitado
	ld a,l			;5a5c
	or a			;5a5d
	jr z,no_le_dio		;5a5e
	call numero_corto		;5a60
	ld b,029h		;5a63
	ld a,(06964h)		;5a65   ; a quien le toca pegar: 0 el jugador
	or a			;5a68
	jr z,L_5A6D		;5a69
	ld b,02ah		;5a6b
L_5A6D:
	ld a,b			;5a6d
	ld de,09848h		;5a6e
	call dice_en		;5a71
	jp 0c86fh		;5a74   ; los 30 cuadros que el ordenador espera antes de contestar
no_le_dio:
	ld b,02bh		;5a77
	jr L_5A6D		;5a79
orden_tacticas:
	call 0c80fh		;5a7b   ; limpia el cuadro de texto
	ld a,(06962h)		;5a7e   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;5a81
	jp z,tacticas_del_mapa		;5a82   ; dentro del combate hay siete
	ld a,025h		;5a85   ; texto 25: Viento Divino / Fuego / Dragón de Agua / Minas / Rito de las Siete...
	call dice		;5a87   ; escribe en el cuadro el texto A de la lista de A800
	ld a,0ffh		;5a8a   ; ninguna elegida todavia
	ld (0696eh),a		;5a8c   ; la tactica elegida
	ld de,098d0h		;5a8f
	ld hl,069a3h		;5a92   ; «MP:»
	call 0c854h		;5a95   ; escribe el texto de HL en la columna E y la linea D
	ld a,006h		;5a98   ; con seis filas
	ld (069deh),a		;5a9a   ; cuantas tacticas
	ld hl,069ddh		;5a9d   ; menu de las tacticas
	ld a,020h		;5aa0
	call abre_el_menu		;5aa2
	call 0c86ch		;5aa5   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp nc,elige_tactica		;5aa8   ; el ordenador elige la suya
	jp elige_su_tactica		;5aab
tacticas_del_mapa:		; Fuera del combate solo hay dos
	ld hl,06980h		;5aae   ; las dos tacticas del mapa
	call 0c851h		;5ab1   ; escribe el texto de HL en el cuadro
	ld de,098d0h		;5ab4
	ld hl,069a3h		;5ab7   ; «MP:»
	call 0c854h		;5aba   ; escribe el texto de HL en la columna E y la linea D
	ld l,00fh		;5abd   ; la primera cuesta 15
	ld de,098e8h		;5abf
	call pon_dos_cifras		;5ac2
	ld a,001h		;5ac5
	ld (069deh),a		;5ac7   ; cuantas tacticas
	ld hl,069ddh		;5aca   ; donde va la flecha de cada orden
	ld a,020h		;5acd
	call abre_el_menu		;5acf
	call 0c86ch		;5ad2   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_tactica_del_mapa		;5ad5
	call 0c86fh		;5ad7   ; que piense el ordenador
	ld a,(06963h)		;5ada   ; lo que quiere hacer el ordenador
	bit 0,a		;5add   ; con pocos hombres, la que cura
	jr z,la_da_por_buena		;5adf
	ld a,001h		;5ae1
	call pon_la_flecha_en		;5ae3
	call 0c86fh		;5ae6   ; los 30 cuadros que el ordenador espera antes de contestar
la_da_por_buena:
	ld a,014h		;5ae9   ; ruido de aceptar
	call 0c872h		;5aeb   ; toca lo que diga A y, si es musica, la apunta
	jr gasta_los_mp		;5aee
elige_tactica_del_mapa:
	call espera_un_cuadro		;5af0
	call mueve_la_flecha		;5af3
	call pon_el_precio		;5af6
	ld a,(0cf49h)		;5af9   ; lo que se acaba de apretar
	bit 5,a		;5afc   ; SHIFT: fuera
	jp nz,deja_el_menu_de_ordenes		;5afe
	bit 4,a		;5b01   ; la barra: tira
	jr nz,gasta_los_mp		;5b03
	jr elige_tactica_del_mapa		;5b05
gasta_los_mp:
	ld de,(069cch)		;5b07   ; la opcion senalada
	ld hl,0697eh		;5b0b   ; los MP de las dos tacticas del mapa
	call byte_de_la_tabla		;5b0e   ; lo que cuesta
	ld c,a			;5b11
	ld a,(0d0c3h)		;5b12   ; sus MP
	sub c			;5b15
	jr nc,L_5B1F		;5b16
	ld a,015h		;5b18   ; no llega
	call 0c872h		;5b1a   ; toca lo que diga A y, si es musica, la apunta
	jr elige_tactica_del_mapa		;5b1d
L_5B1F:
	ld (0d0c3h),a		;5b1f   ; sus MP
	ld a,014h		;5b22   ; ruido de aceptar
	call 0c872h		;5b24   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_mp		;5b27
	ld hl,06995h		;5b2a   ; «Tactica del Atajo»
	ld a,(069cch)		;5b2d   ; la opcion senalada
	or a			;5b30
	jr z,L_5B36		;5b31
	ld hl,0698ch		;5b33   ; «Tactica de los Siete Astros»
L_5B36:
	ld (0cfa7h),hl		;5b36   ; el nombre de la tactica
	call 0c80fh		;5b39   ; limpia el cuadro de texto
	ld a,02dh		;5b3c   ; texto 2D: ¡¡[táctica]!!
	call dice		;5b3e   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5b41   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(069cch)		;5b44   ; la opcion senalada
	or a			;5b47
	jp nz,cura_50		;5b48
	call 0c80fh		;5b4b   ; limpia el cuadro de texto
	ld a,001h		;5b4e   ; 1 dado
	call echa_los_dados		;5b50
	call espera_los_dados		;5b53   ; hasta que se paren todos
	call suma_los_dados		;5b56
	ld a,(04713h)		;5b59   ; lo que salga, por dos
	add a,a			;5b5c
	ld (04713h),a		;5b5d   ; lo que ha salido, o los pasos que quedan
	jp anda_lo_que_salga		;5b60
elige_tactica:
	call espera_un_cuadro		;5b63
	call mueve_la_flecha		;5b66
	call pon_el_precio		;5b69
	ld a,(0cf49h)		;5b6c   ; la barra
	bit 4,a		;5b6f   ; la barra
	jr nz,lanza_la_tactica		;5b71
	bit 5,a		;5b73   ; SHIFT
	jr nz,deja_las_tacticas		;5b75
	jr elige_tactica		;5b77
deja_las_tacticas:
	ld a,015h		;5b79   ; ruido de no
	call 0c872h		;5b7b   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;5b7e   ; limpia el cuadro de texto
	jp tu_golpe		;5b81
lanza_la_tactica:
	ld de,(0696eh)		;5b84   ; la tactica elegida
	ld hl,0696fh		;5b88   ; los MP que cuesta cada tactica
	call byte_de_la_tabla		;5b8b   ; lo que cuesta cada una
	ld e,a			;5b8e
	ld a,(0d0c3h)		;5b8f   ; sus MP
	sub e			;5b92
	jr nc,L_5B9C		;5b93
	ld a,015h		;5b95   ; no le llega
	call 0c872h		;5b97   ; toca lo que diga A y, si es musica, la apunta
	jr elige_tactica		;5b9a
L_5B9C:
	ld (0d0c3h),a		;5b9c   ; sus MP
	ld a,014h		;5b9f   ; ruido de aceptar
	call 0c872h		;5ba1   ; toca lo que diga A y, si es musica, la apunta
	call pon_los_mp		;5ba4
	call 0c80fh		;5ba7   ; limpia el cuadro de texto
	ld de,(0a802h)		;5baa   ; la lista de las tacticas
	ld a,(0696eh)		;5bae   ; la tactica elegida
	call 0c866h		;5bb1   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfa7h),hl		;5bb4   ; el nombre de la tactica
	ld a,02dh		;5bb7   ; texto 2D: ¡¡[táctica]!!
	call dice		;5bb9   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0696eh)		;5bbc   ; la tactica elegida
	cp 004h		;5bbf   ; la quinta cura
	jp z,cura_50		;5bc1
	cp 006h		;5bc4   ; la septima sube la DF
	jp z,sube_la_df		;5bc6   ; solo hasta que acabe el combate
	ld de,(0696eh)		;5bc9   ; la tactica elegida
	ld hl,06976h		;5bcd   ; cuantos dados tira cada una
	call byte_de_la_tabla		;5bd0
	push af			;5bd3
	ld l,a			;5bd4
	ld e,000h		;5bd5
	call escribe_los_dados		;5bd7   ; «nD+n =»
	xor a			;5bda
	ld (069adh),a		;5bdb   ; los puntos fijos
	ld hl,06962h		;5bde   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 1,(hl)		;5be1   ; sin contar la DF
	pop af			;5be3
	jp golpe_al_enemigo		;5be4
cura_50:
	ld b,032h		;5be7   ; cincuenta hombres
	call suma_hombres		;5be9
	jr c,no_hace_falta		;5bec
	ld (0d0c2h),a		;5bee   ; sus hombres
	ld l,b			;5bf1
	call numero_corto		;5bf2
	ld a,02eh		;5bf5   ; texto 2E: ¡Se recuperan [n] soldados!
	ld de,08848h		;5bf7
	call dice_en		;5bfa
	call pon_los_hombres		;5bfd
L_5C00:
	call 0c86fh		;5c00   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5c03   ; limpia el cuadro de texto
	call borra_los_dados		;5c06   ; las seis fichas de los dados, a cero
	call espera_un_cuadro		;5c09
	ld a,(06962h)		;5c0c   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5c0f   ; bit 7: dentro de un combate
	jp nz,siguiente_golpe		;5c11
	ld hl,069bdh		;5c14   ; la orden que borra la ventana de la derecha
	call 0c806h		;5c17   ; da al VDP la orden de 15 bytes de HL
	jp acaba_el_turno		;5c1a
no_hace_falta:
	ld a,033h		;5c1d   ; texto 33: Pero no pasa nada.
	ld de,08848h		;5c1f
	call dice_en		;5c22
	ld a,(06962h)		;5c25   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;5c28   ; dentro de un combate
	jr nz,L_5C00		;5c2a
	call 0c86fh		;5c2c   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;5c2f   ; limpia el cuadro de texto
	jp pide_el_dado		;5c32
suma_hombres:		; B = cuantos. Con acarreo si ya estaban todos
	ld a,(0d0c2h)		;5c35   ; sus hombres
	ld hl,0d0dch		;5c38   ; los que caben
	cp (hl)			;5c3b
	jr z,L_5C4D		;5c3c
	add a,b			;5c3e
	jr c,L_5C44		;5c3f
	cp (hl)			;5c41
	jr c,L_5C4A		;5c42
L_5C44:
	sub b			;5c44   ; no mas de los que caben
	ld b,a			;5c45
	ld a,(hl)			;5c46
	sub b			;5c47   ; los que faltaban
	ld b,a			;5c48
	ld a,(hl)			;5c49
L_5C4A:
	scf			;5c4a
	ccf			;5c4b
	ret			;5c4c
L_5C4D:
	scf			;5c4d
	ret			;5c4e
sube_la_df:		; Solo hasta que acabe el combate
	ld hl,0d0c5h		;5c4f   ; su DF
	ld a,(hl)			;5c52
	cp 0ffh		;5c53
	jr z,L_5C00		;5c55
	inc (hl)			;5c57
	call pon_la_df		;5c58
	jr L_5C00		;5c5b
pon_el_precio:
	ld hl,0696eh		;5c5d   ; la tactica elegida
	ld a,(06962h)		;5c60   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;5c63
	jr nz,L_5C69		;5c64
	ld hl,0697dh		;5c66   ; las dos del mapa
L_5C69:
	ld a,(069cch)		;5c69   ; la opcion senalada
	cp (hl)			;5c6c
	ret z			;5c6d
	ld (hl),a			;5c6e
	ld e,a			;5c6f
	inc hl			;5c70
	call byte_de_la_tabla		;5c71
	ld l,a			;5c74
	ld de,098e8h		;5c75
	jp pon_dos_cifras		;5c78
orden_huir:
	ld a,030h		;5c7b   ; texto 30: ¡[héroe] huye!
	call dice		;5c7d   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;5c80   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06962h)		;5c83   ; contra un jefe no se puede
	bit 0,a		;5c86   ; contra un jefe
	jr nz,no_se_puede_huir		;5c88
	call 0c84eh		;5c8a   ; una de las siete, al azar, menos la que cura
	and 0ffh		;5c8d
	srl a		;5c8f   ; al azar, de 0 a 127
	ld hl,(06a16h)		;5c91   ; su ataque: dados y puntos
	cp l			;5c94   ; tiene que ser mas que el ataque del enemigo
	jp nc,pierde_una_cualidad		;5c95   ; al huir y al caer
no_se_puede_huir:
	ld a,031h		;5c98   ; texto 31: ¡Pero [rival] le corta el paso!
	ld de,08848h		;5c9a
	call dice_en		;5c9d
	jp L_5C00		;5ca0
pierde_una_cualidad:		; Al huir y al caer: una de las tres, un punto menos
	ld hl,06962h		;5ca3   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 2,(hl)		;5ca6   ; ha perdido
	call 0c84eh		;5ca8   ; un numero al azar de 0 a 255, en A
L_5CAB:
	sub 003h		;5cab   ; virtud, inteligencia o fuerza
	jr nc,L_5CAB		;5cad
	add a,009h		;5caf   ; +6, +7 o +8
	ld e,a			;5cb1
	ld d,000h		;5cb2   ; la ficha
	ld hl,0d0c0h		;5cb4   ; la ficha del que juega: su turno, de 1 a 4
	add hl,de			;5cb7   ; el sitio de la cualidad
	ld a,(hl)			;5cb8
	or a			;5cb9
	jr z,L_5CBD		;5cba
	dec (hl)			;5cbc
L_5CBD:
	jp cierra_el_combate		;5cbd
mueve_y_mira:
	call espera_un_cuadro		;5cc0
	call mueve_la_flecha		;5cc3
	ld a,(0cf49h)		;5cc6   ; la barra
	bit 4,a		;5cc9   ; la barra
	jr nz,elige_esta		;5ccb
	bit 5,a		;5ccd   ; SHIFT
	jr nz,deja_el_menu		;5ccf
	jr mueve_y_mira		;5cd1
deja_el_menu:
	ld a,001h		;5cd3
	ld (069cdh),a		;5cd5   ; 1: se ha dejado el menu
	ld a,015h		;5cd8   ; ruido de no
	jp 0c872h		;5cda   ; toca lo que diga A y, si es musica, la apunta
elige_esta:
	xor a			;5cdd
	ld (069cdh),a		;5cde   ; 1: se ha dejado el menu
	ld a,014h		;5ce1   ; ruido de aceptar
	jp 0c872h		;5ce3   ; toca lo que diga A y, si es musica, la apunta
mueve_la_flecha:
	ld a,(0cf49h)		;5ce6   ; lo que se acaba de apretar
	bit 0,a		;5ce9   ; arriba
	jr nz,L_5CFA		;5ceb
	bit 1,a		;5ced   ; abajo
	jr nz,L_5D04		;5cef
	bit 2,a		;5cf1   ; izquierda: la opcion de antes
	jr nz,L_5D12		;5cf3
	bit 3,a		;5cf5   ; derecha
	jr nz,L_5D1A		;5cf7
	ret			;5cf9
L_5CFA:
	ld a,(069cch)		;5cfa   ; la fila de arriba
	ld hl,(069cfh)		;5cfd   ; las opciones del menu
	sub (hl)			;5d00
	jr nc,pon_la_flecha_en		;5d01
	ret			;5d03
L_5D04:
	ld a,(069cch)		;5d04   ; la fila de abajo
	ld hl,(069cfh)		;5d07   ; las opciones del menu
	add a,(hl)			;5d0a
	inc hl			;5d0b
	cp (hl)			;5d0c
	jr c,pon_la_flecha_en		;5d0d
	ld a,(hl)			;5d0f   ; no pasa de la ultima
	jr pon_la_flecha_en		;5d10
L_5D12:
	ld a,(069cch)		;5d12   ; la opcion senalada
	sub 001h		;5d15
	jr nc,pon_la_flecha_en		;5d17
	ret			;5d19
L_5D1A:
	ld a,(069cch)		;5d1a   ; la opcion senalada
	add a,001h		;5d1d
	ld hl,(069cfh)		;5d1f   ; las opciones del menu
	inc hl			;5d22
	cp (hl)			;5d23
	jr c,pon_la_flecha_en		;5d24
	ld a,(hl)			;5d26
pon_la_flecha_en:		; A = la opcion
	ld hl,069cch		;5d27   ; la opcion senalada
	cp (hl)			;5d2a
	jr z,L_5D33		;5d2b
	ld (hl),a			;5d2d
	ld a,013h		;5d2e   ; ruido de mover la flecha
	call 0c872h		;5d30   ; toca lo que diga A y, si es musica, la apunta
L_5D33:
	call borra_la_flecha		;5d33
	ld a,(069cch)		;5d36   ; la opcion senalada
	ld de,(069d1h)		;5d39   ; donde va la flecha en cada opcion
	call 0c866h		;5d3d   ; HL = la entrada A de la lista de direcciones DE
	ld a,l			;5d40
	ld (069b2h),a		;5d41   ; la columna de la flecha
	ld a,h			;5d44
	ld (069b4h),a		;5d45   ; la linea de la flecha
	ld a,0d0h		;5d48
	jr pinta_la_flecha		;5d4a
borra_la_flecha:
	ld a,0c0h		;5d4c
pinta_la_flecha:
	ld (069bch),a		;5d4e   ; si se pinta o se borra
	ld hl,069aeh		;5d51   ; la orden que pinta la flecha
	jp 0c806h		;5d54   ; da al VDP la orden de 15 bytes de HL
abre_el_menu:		; HL = de cuanto en cuanto salta, cuantas opciones y donde va la flecha en cada una
	ld (069aeh),a		;5d57   ; la orden que pinta la flecha
	ld (069cfh),hl		;5d5a   ; las opciones del menu
	inc hl			;5d5d
	inc hl			;5d5e
	ld (069d1h),hl		;5d5f   ; donde va la flecha en cada opcion
	ld a,(hl)			;5d62
	ld (069b2h),a		;5d63   ; la columna de la flecha
	inc hl			;5d66
	ld a,(hl)			;5d67
	ld (069b4h),a		;5d68   ; la linea de la flecha
	ld hl,00000h		;5d6b
	ld (069cch),hl		;5d6e   ; la opcion senalada
	ret			;5d71
trae_al_enemigo:
	ld a,(0699ch)		;5d72   ; que enemigo es
	ld de,(0a806h)		;5d75   ; su nombre
	call 0c866h		;5d79   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;5d7c   ; el nombre del otro
	ld a,(0699ch)		;5d7f   ; que enemigo es
	ld l,007h		;5d82   ; siete bytes cada uno
	call 0c84bh		;5d84   ; A por L, en DE
	ld hl,(0a808h)		;5d87   ; los numeros de los enemigos
	add hl,de			;5d8a
	ld de,06a15h		;5d8b   ; los hombres del enemigo
	ld bc,00007h		;5d8e
	ldir		;5d91   ; 7 bytes
	ld de,068c0h		;5d93
	ld hl,(0cfbbh)		;5d96   ; el nombre del otro
	call 0c854h		;5d99   ; escribe el texto de HL en la columna E y la linea D
	ld de,070c0h		;5d9c
	ld hl,0699fh		;5d9f   ; su nombre, a la derecha
	call 0c854h		;5da2   ; escribe el texto de HL en la columna E y la linea D
	ld de,070e0h		;5da5
	ld hl,(06a15h)		;5da8   ; los hombres del enemigo
	jp pon_tres_cifras		;5dab
escribe_los_dados:		; «nD+n =»
	push de			;5dae
	call numero_corto		;5daf
	ld a,(048aah)		;5db2   ; la ultima cifra
	ld (069a7h),a		;5db5   ; «nD+n =»
	pop hl			;5db8
	call numero_corto		;5db9
	ld a,(048aah)		;5dbc   ; la ultima cifra
	ld (069aah),a		;5dbf   ; los puntos fijos, en letras
	ld hl,069a7h		;5dc2   ; «nD+n =»
	ld de,08848h		;5dc5
	jp 0c854h		;5dc8   ; escribe el texto de HL en la columna E y la linea D
piensa_en_el_combate:
	call 0c86fh		;5dcb   ; los 30 cuadros que el ordenador espera antes de contestar
	xor a			;5dce
	ld (06963h),a		;5dcf   ; lo que quiere hacer el ordenador
	ld a,(0d0deh)		;5dd2   ; los dados de su ataque
	ld l,003h		;5dd5   ; el minimo que quita: un dado por tres
	call 0c84bh		;5dd7   ; A por L, en DE
	ld a,(0d0dfh)		;5dda   ; los puntos fijos de su ataque
	add a,e			;5ddd
	ld e,a			;5dde
	ld a,(06a15h)		;5ddf   ; si con eso cae, que pegue
	cp e			;5de2
	ret z			;5de3
	ret c			;5de4
	ld hl,(0d0dch)		;5de5   ; los hombres que puede llevar
	srl l		;5de8
	srl l		;5dea   ; la cuarta parte de sus hombres
	ld a,(0d0c2h)		;5dec   ; sus hombres
	cp l			;5def
	jr c,se_cura_en_el_combate		;5df0
	jr z,se_cura_en_el_combate		;5df2
	srl e		;5df4
	ld a,(06a18h)		;5df6   ; su DF
	cp e			;5df9
	jr c,L_5E06		;5dfa
	call 0c84eh		;5dfc   ; un numero al azar de 0 a 255, en A
	and 07fh		;5dff   ; a veces, una tactica
	cp 03fh		;5e01
	ret nc			;5e03
	jr L_5E10		;5e04
L_5E06:
	call 0c84eh		;5e06   ; un numero al azar de 0 a 255, en A
	and 07fh		;5e09
	cp 018h		;5e0b
	ret nc			;5e0d
	jr L_5E10		;5e0e
L_5E10:
	ld a,(0d0c3h)		;5e10   ; sus MP
	cp 008h		;5e13
	ret c			;5e15
	ld a,001h		;5e16
	jp elige_por_el		;5e18
se_cura_en_el_combate:
	ld hl,06963h		;5e1b   ; lo que quiere hacer el ordenador
	set 0,(hl)		;5e1e   ; que se cure con un objeto
	ld hl,0d0d2h		;5e20   ; sus siete objetos
	ld b,007h		;5e23
	ld c,001h		;5e25
busca_una_pildora:
	ld a,(hl)			;5e27   ; un hechizo o una pildora
	or a			;5e28
	jr z,L_5E2F		;5e29
	cp 004h		;5e2b
	jr c,abre_los_objetos		;5e2d
L_5E2F:
	inc hl			;5e2f   ; el hueco siguiente
	inc c			;5e30
	djnz busca_una_pildora		;5e31
	ld a,(0d0c3h)		;5e33   ; sus MP
	cp 028h		;5e36   ; 40 MP para la que cura; pero solo la usa si tiene 40 justos
	jr z,abre_las_tacticas		;5e38
	ld a,(06962h)		;5e3a   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 0,a		;5e3d   ; contra un jefe
	jr z,huye		;5e3f
	ld a,(0d0c3h)		;5e41   ; sus MP
	cp 008h		;5e44
	ret c			;5e46
	call 0c84eh		;5e47   ; un numero al azar de 0 a 255, en A
	and 07fh		;5e4a
	cp 018h		;5e4c
	ret nc			;5e4e
	xor a			;5e4f
	ld (06963h),a		;5e50   ; lo que quiere hacer el ordenador
	ld a,001h		;5e53
	jr elige_por_el		;5e55
abre_los_objetos:
	ld a,002h		;5e57
	jr elige_por_el		;5e59
abre_las_tacticas:
	ld a,001h		;5e5b
	jr elige_por_el		;5e5d
huye:
	call 0c84eh		;5e5f   ; un numero al azar de 0 a 255, en A
	and 07fh		;5e62   ; la mitad de las veces, se queda
	cp 03fh		;5e64
	ret c			;5e66
	ld a,003h		;5e67
	jr elige_por_el		;5e69
elige_por_el:
	call pon_la_flecha_en		;5e6b
	jp 0c86fh		;5e6e   ; los 30 cuadros que el ordenador espera antes de contestar
elige_su_tactica:
	call pon_el_precio		;5e71
	call 0c86fh		;5e74   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06963h)		;5e77   ; contra un jefe no se puede
	bit 0,a		;5e7a   ; que se cure con un objeto
	jr nz,la_que_cura		;5e7c
L_5E7E:
	call 0c84eh		;5e7e   ; una de las siete, al azar, menos la que cura
	and 007h		;5e81
	cp 004h		;5e83
	jr z,L_5E7E		;5e85
	cp 007h		;5e87
	jr nz,L_5E8C		;5e89
	xor a			;5e8b
L_5E8C:
	ld e,a			;5e8c
	ld c,a			;5e8d
	ld hl,0696fh		;5e8e   ; los MP que cuesta cada tactica
	call byte_de_la_tabla		;5e91
	ld e,a			;5e94   ; lo que cuesta
	ld a,(0d0c3h)		;5e95   ; sus MP
	sub e			;5e98   ; si no le llega, otra
	jr c,L_5E7E		;5e99
	ld a,c			;5e9b
L_5E9C:
	call pon_la_flecha_en		;5e9c
	call pon_el_precio		;5e9f
	call 0c86fh		;5ea2   ; los 30 cuadros que el ordenador espera antes de contestar
	jp lanza_la_tactica		;5ea5
la_que_cura:
	ld a,004h		;5ea8
	jr L_5E9C		;5eaa
encuentro:		; Al acabar el turno: una de cada ocho veces, un enemigo
	call 0c84eh		;5eac   ; un numero al azar de 0 a 255, en A
	cp 020h		;5eaf   ; 32 de 256
	jp nc,quizas_un_general		;5eb1
L_5EB4:
	call 0c84eh		;5eb4   ; cual de los cinco de la zona
	and 03fh		;5eb7
L_5EB9:
	sub 005h		;5eb9
	jr nc,L_5EB9		;5ebb
	add a,005h		;5ebd
	inc a			;5ebf
	cp 006h		;5ec0
	jr nc,L_5EB4		;5ec2
	ld c,a			;5ec4
	ld b,003h		;5ec5
	ld de,00600h		;5ec7   ; cuatro zonas, segun la fila
L_5ECA:
	ld hl,(0d0d9h)		;5eca   ; en que casilla esta
	xor a			;5ecd
	sbc hl,de		;5ece
	jr nc,sale_un_enemigo		;5ed0
	ex de,hl			;5ed2
	ld de,0fd80h		;5ed3
	add hl,de			;5ed6
	ex de,hl			;5ed7
	ld a,c			;5ed8   ; 16 filas mas arriba
	add a,005h		;5ed9
	ld c,a			;5edb   ; los cinco de la siguiente
	djnz L_5ECA		;5edc
sale_un_enemigo:
	ld a,c			;5ede
	call combate		;5edf
	ret			;5ee2
quizas_un_general:
	call 0c84eh		;5ee3   ; un numero al azar de 0 a 255, en A
	cp 024h		;5ee6   ; 36 de 256
	ret nc			;5ee8
	ld bc,00300h		;5ee9
	ld de,00800h		;5eec   ; empieza por la zona de abajo
L_5EEF:
	ld hl,(0d0d9h)		;5eef   ; en que casilla esta
	xor a			;5ef2
	sbc hl,de		;5ef3
	jr nc,sale_un_general		;5ef5
	ex de,hl			;5ef7
	ld de,0fe00h		;5ef8
	add hl,de			;5efb
	ex de,hl			;5efc
	inc c			;5efd   ; en la zona del norte llega a 3, y la lista solo tiene tres entradas, de la 0 a la 2
	djnz L_5EEF		;5efe
sale_un_general:
	ld a,c			;5f00
	ld de,06009h		;5f01   ; los generales de cada zona
	call 0c866h		;5f04   ; HL = la entrada A de la lista de direcciones DE
	push hl			;5f07
	call 0c84eh		;5f08   ; un numero al azar de 0 a 255, en A
	pop hl			;5f0b
	ld c,(hl)			;5f0c
	inc hl			;5f0d
L_5F0E:
	sub c			;5f0e   ; uno al azar
	jr nc,L_5F0E		;5f0f
	add a,c			;5f11
	ld e,a			;5f12
	call byte_de_la_tabla		;5f13
	cp 05dh		;5f16   ; los dos ultimos, Lu Bu y Jiang Wei, no salen asi
	jr c,L_5F1C		;5f18
	ld a,001h		;5f1a
L_5F1C:
	ld hl,0d0f2h		;5f1c   ; los que ya estan con alguien
	ld bc,00014h		;5f1f
	cpir		;5f22
	ret z			;5f24
	ld hl,0d00ch		;5f25   ; ni los que lleve cualquiera de los cuatro
	ld b,004h		;5f28
mira_los_cinco_de_uno:
	push hl			;5f2a
	push bc			;5f2b
	ld bc,00005h		;5f2c
	cpir		;5f2f   ; los cinco de este jugador
	pop bc			;5f31
	pop hl			;5f32
	ret z			;5f33   ; ya lo tiene alguien
	ld de,00030h		;5f34
	add hl,de			;5f37   ; la ficha siguiente
	djnz mira_los_cinco_de_uno		;5f38
	dec a			;5f3a
	ld (06876h),a		;5f3b   ; que general es
	ld a,002h		;5f3e   ; la lamina 2
	ld bc,00000h		;5f40   ; el dibujo 0, con los textos comunes
	call pon_la_escena		;5f43
	call 0c85ah		;5f46   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c86ch		;5f49   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,L_5F5C		;5f4c
	ld a,(0d0e6h)		;5f4e   ; cuantos generales tiene
	cp 005h		;5f51   ; si ya lleva cinco, el ordenador lo deja
	jr nz,L_5F57		;5f53
	jr L_5F5C		;5f55
L_5F57:
	ld a,001h		;5f57   ; si no, dice que si
	ld (056fch),a		;5f59   ; lo que contestara el ordenador
L_5F5C:
	ld a,01ch		;5f5c   ; texto 1C: Tienes delante a alguien que parece un guerrero sin señor. ¿Le saludas?
	call dice		;5f5e   ; escribe en el cuadro el texto A de la lista de A800
	call 0c80fh		;5f61   ; limpia el cuadro de texto
	ld a,(0cfb1h)		;5f64   ; la respuesta: 0 si, 1 no
	or a			;5f67
	ret nz			;5f68
	call carga_los_generales		;5f69   ; los generales, a 8000
	call lee_al_general		;5f6c   ; su nombre, lo que suma y lo que pide
	ld a,01dh		;5f6f   ; texto 1D: «¿No sois el señor [héroe]? Me llamo [rival] y vivo por aquí. No...
	call dice		;5f71   ; escribe en el cuadro el texto A de la lista de A800
	call espera_la_barra		;5f74   ; el ordenador solo hace una pausa
	call cumple_lo_que_pide		;5f77   ; con acarreo si basta una de las cuatro cualidades
	jr c,acepta		;5f7a
	ld a,01fh		;5f7c   ; «debo servir a otro»
	call dice		;5f7e   ; escribe en el cuadro el texto A de la lista de A800
	jp espera_la_barra		;5f81   ; el ordenador solo hace una pausa
acepta:
	ld a,01eh		;5f84   ; texto 1E: «¡Que me toméis a mí, tan torpe como soy...! Yo, [rival], daré la vida...
	call dice		;5f86   ; escribe en el cuadro el texto A de la lista de A800
entra_a_servir:
	ld hl,06876h		;5f89   ; que general es
	inc (hl)			;5f8c
	ld a,(0d0e6h)		;5f8d   ; cuantos generales tiene
	cp 005h		;5f90
	jr z,echa_a_uno		;5f92   ; con cinco hay que echar a uno
	call suma_al_general		;5f94   ; sus hombres, AT, DF y MP, a los del heroe
	ld hl,0d0e6h		;5f97   ; cuantos generales tiene
	inc (hl)			;5f9a
	jp espera_la_barra		;5f9b   ; el ordenador solo hace una pausa
echa_a_uno:
	xor a			;5f9e   ; los textos comunes
	call pon_los_textos		;5f9f
	ld a,001h		;5fa2   ; ventana de los generales
	ld (06962h),a		;5fa4   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call a_quien_echa		;5fa7
	xor a			;5faa
	ld (06962h),a		;5fab   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	ret			;5fae
lee_al_general:		; Su nombre, lo que suma y lo que pide
	ld a,(06876h)		;5faf   ; que general es
	ld de,(08000h)		;5fb2   ; la lista de los nombres de los generales
	call 0c866h		;5fb6   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;5fb9   ; el nombre del otro
	ld (06877h),hl		;5fbc   ; su nombre
	ld a,(06876h)		;5fbf   ; que general es
	ld l,008h		;5fc2   ; ocho bytes cada uno
	call 0c84bh		;5fc4   ; A por L, en DE
	ld hl,(08002h)		;5fc7   ; los numeros de los generales
	add hl,de			;5fca
	ld (06863h),hl		;5fcb   ; los numeros del general
	ld de,00004h		;5fce   ; los cuatro ultimos: lo que pide
	add hl,de			;5fd1
	ld de,06831h		;5fd2   ; los generales de la lista
	ld bc,00004h		;5fd5
	ldir		;5fd8   ; 4 bytes
	ld hl,(06832h)		;5fda   ; dos de lo que pide el general
	ld a,l			;5fdd
	ld h,l			;5fde
	ld h,a			;5fdf
	ld (06832h),hl		;5fe0   ; el orden de los dos del medio va cambiado
	ret			;5fe3
cumple_lo_que_pide:		; Con acarreo si basta una de las cuatro cualidades
	ld hl,06831h		;5fe4   ; los generales de la lista
	ld de,0d0c6h		;5fe7   ; su virtud
	ld b,004h		;5fea   ; las cuatro
mira_lo_que_pide:
	ld a,(hl)			;5fec   ; 0: eso le da igual
	or a			;5fed   ; 0: eso le da igual
	jr z,L_5FF4		;5fee
	ld a,(de)			;5ff0
	cp (hl)			;5ff1   ; con cumplir una basta
	jr nc,cumple		;5ff2
L_5FF4:
	inc hl			;5ff4
	inc de			;5ff5
	djnz mira_lo_que_pide		;5ff6
	xor a			;5ff8
	ret			;5ff9
cumple:
	scf			;5ffa
	ret			;5ffb
carga_los_generales:
	ld a,001h		;5ffc
	ld (056ech),a		;5ffe   ; 1: en 8000 estan los generales y no la ciudad
	ld hl,0008eh		;6001   ; sector 08E
	ld b,004h		;6004   ; 4 sectores
	jp 0c80ch		;6006   ; B sectores desde el HL, a 8000

; ----------------------------------------------------------------------
; DATOS los_generales_de_cada_zona: Los generales de cada zona
;   0x6009..0x6052  (73 bytes)
DATA_los_generales_de_cada_zona:
	defb 00fh,060h,022h,060h,047h,060h,011h,001h,003h,004h,007h,008h,00bh,00ch,00dh,00eh	; 6009  .`"`G`..........
	defb 00fh,012h,016h,017h,018h,019h,01ah,01ch,01dh,023h,01eh,01fh,020h,021h,022h,023h	; 6019  .........#.. !"#
	defb 025h,027h,028h,02ch,02dh,02fh,031h,032h,033h,034h,035h,036h,037h,038h,03ah,03bh	; 6029  %'(,-/12345678:;
	defb 03ch,03dh,03fh,042h,043h,044h,046h,047h,048h,049h,04ah,04bh,04ch,04fh,009h,050h	; 6039  <=?BCDFGHIJKLO.P
	defb 051h,052h,053h,057h,058h,059h,05ah,05bh,05ch	; 6049  QRSWXYZ[\

; ======================================================================
; CODIGO 0x6052..0x62fc  (682 bytes)
; ======================================================================


menu_de_ordenes:		; SHIFT: tacticas, objetos, generales y mapa
	call 0c80fh		;6052   ; limpia el cuadro de texto
	ld a,03dh		;6055   ; texto 3D: Objeto / Táctica / Ver los vasallos / Ver el mapa
	call dice		;6057   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,06a0bh		;605a   ; donde va la flecha de cada orden
	ld a,020h		;605d
	call abre_el_menu		;605f
	call 0c86ch		;6062   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_en_el_menu		;6065
	call 0c86fh		;6067   ; que piense el ordenador
	ld a,014h		;606a   ; ruido de aceptar
	call 0c872h		;606c   ; toca lo que diga A y, si es musica, la apunta
	ld a,(06963h)		;606f   ; lo que quiere hacer el ordenador
	bit 3,a		;6072   ; que use la tactica que cura
	jp z,orden_objetos		;6074
	ld a,001h		;6077   ; la segunda opcion
	call pon_la_flecha_en		;6079
	call 0c86fh		;607c   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;607f   ; ruido de aceptar
	call 0c872h		;6081   ; toca lo que diga A y, si es musica, la apunta
	jp orden_tacticas		;6084
elige_en_el_menu:
	call mueve_y_mira		;6087
	ld a,(069cdh)		;608a   ; 1: se ha dejado el menu
	or a			;608d
	jr nz,deja_el_menu_de_ordenes		;608e
	ld a,(069cch)		;6090   ; la opcion senalada
	or a			;6093
	jr z,orden_objetos		;6094
	cp 001h		;6096
	jp z,orden_tacticas		;6098
	cp 002h		;609b
	jp z,orden_generales		;609d
	jp mira_el_mapa		;60a0   ; con las flechas se pasea por todo el mapa
deja_el_menu_de_ordenes:
	call 0c80fh		;60a3   ; limpia el cuadro de texto
	ld a,015h		;60a6   ; ruido de no
	call 0c872h		;60a8   ; toca lo que diga A y, si es musica, la apunta
	jp pide_el_dado		;60ab
orden_objetos:
	ld hl,069edh		;60ae   ; menu de los objetos
	ld a,028h		;60b1
	call abre_el_menu		;60b3
	call 0c80fh		;60b6   ; limpia el cuadro de texto
	ld a,0d0h		;60b9
	call pinta_la_flecha		;60bb
	ld hl,0ff00h		;60be
	ld (06896h),hl		;60c1   ; ninguno elegido
	call 0c86ch		;60c4   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr nc,elige_objeto		;60c7
	jp elige_por_el_el_objeto		;60c9
elige_objeto:
	call espera_un_cuadro		;60cc
	call mueve_la_flecha		;60cf
	call nombra_el_objeto		;60d2
	ld a,(0cf49h)		;60d5   ; la barra
	bit 4,a		;60d8   ; la barra
	jr nz,usa_el_objeto		;60da
	bit 5,a		;60dc   ; SHIFT
	jp nz,deja_los_objetos		;60de
	jr elige_objeto		;60e1
usa_el_objeto:
	ld a,(06896h)		;60e3   ; que objeto es
	or a			;60e6
	jr z,L_60F4		;60e7
	ld hl,06962h		;60e9   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,(hl)		;60ec   ; en combate solo valen los tres primeros
	jr z,L_60FB		;60ee
	cp 004h		;60f0
	jr c,L_60FB		;60f2
L_60F4:
	ld a,015h		;60f4   ; ruido de no
	call 0c872h		;60f6   ; toca lo que diga A y, si es musica, la apunta
	jr elige_objeto		;60f9
L_60FB:
	cp 004h		;60fb   ; el cuarto es para guardarlo
	jr z,L_60F4		;60fd
	cp 008h		;60ff   ; las armas tampoco se usan
	jr nc,L_60F4		;6101
lo_usa:
	ld a,014h		;6103   ; ruido de aceptar
	call 0c872h		;6105   ; toca lo que diga A y, si es musica, la apunta
	call borra_la_flecha		;6108
	ld hl,06879h		;610b   ; la orden que borra la descripcion
	call 0c806h		;610e   ; da al VDP la orden de 15 bytes de HL
	ld a,(06896h)		;6111   ; que objeto es
	dec a			;6114
	ld de,(0a804h)		;6115   ; su nombre
	call 0c866h		;6119   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfa5h),hl		;611c   ; el nombre del objeto
	ld a,034h		;611f   ; texto 34: ¡[héroe] usa [objeto]!
	call dice		;6121   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;6124   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06896h)		;6127   ; que objeto es
	dec a			;612a
	ld de,06888h		;612b   ; que hace cada objeto
	call 0c866h		;612e   ; HL = la entrada A de la lista de direcciones DE
	jp (hl)			;6131   ; salta ahi
deja_los_objetos:
	call borra_la_flecha		;6132
L_6135:
	ld a,015h		;6135   ; ruido de no
	call 0c872h		;6137   ; toca lo que diga A y, si es musica, la apunta
	ld hl,06879h		;613a   ; la orden que borra la descripcion
	call 0c806h		;613d   ; da al VDP la orden de 15 bytes de HL
	ld a,(06962h)		;6140   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 7,a		;6143   ; dentro de un combate
	jp nz,tu_golpe		;6145
	jp pide_el_dado		;6148
pildora_de_oro:
	ld b,064h		;614b   ; cien hombres
	jr toma_la_pildora		;614d
pildora_de_plata:
	ld b,032h		;614f   ; cincuenta
	jr toma_la_pildora		;6151
pildora_roja:
	ld b,014h		;6153   ; veinte
toma_la_pildora:
	call suma_hombres		;6155
	jp c,no_hacia_falta		;6158
	ld (0d0c2h),a		;615b   ; sus hombres
	ld l,b			;615e
	call numero_corto		;615f
	ld hl,(0cfbfh)		;6162   ; las cifras del numero
	dec hl			;6165
	ld (0cfbfh),hl		;6166   ; las cifras del numero
	ld a,02eh		;6169   ; texto 2E: ¡Se recuperan [n] soldados!
	ld de,08848h		;616b
	call dice_en		;616e
	call pon_los_hombres		;6171
	ld hl,(0cfbfh)		;6174   ; las cifras del numero
	inc hl			;6177
	ld (0cfbfh),hl		;6178   ; las cifras del numero
lo_gasta:
	call quita_el_objeto		;617b   ; los de detras se corren un sitio
	call pinta_los_objetos		;617e   ; los ocho huecos, en dos filas de cuatro
	jp L_5C00		;6181
no_hacia_falta:
	ld a,(06896h)		;6184   ; que objeto es
	cp 003h		;6187   ; la roja no quita la enfermedad
	jp nc,no_hace_falta		;6189
	ld hl,0d0e2h		;618c   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,(hl)		;618f   ; bit 1: enfermo
	jp z,no_hace_falta		;6191
	res 1,(hl)		;6194   ; curado
	ld hl,06898h		;6196   ; «La enfermedad se ha curado»
	ld de,08848h		;6199
	call 0c854h		;619c   ; escribe el texto de HL en la columna E y la linea D
	jr lo_gasta		;619f
a_quien:		; La carta secreta y el libro de Sun Wu: contra que jugador
	ld a,(069cch)		;61a1   ; la opcion senalada
	ld (069ceh),a		;61a4   ; que objeto era
	ld a,035h		;61a7   ; texto 35: Elige un general.
	ld de,08848h		;61a9
	call dice_en		;61ac
	ld a,0c0h		;61af
	ld (049cbh),a		;61b1   ; la columna de la cara
	ld (049dah),a		;61b4   ; su columna
	add a,020h		;61b7
	ld (049e9h),a		;61b9
	ld hl,0cf55h		;61bc   ; 1: sin animaciones (F2)
	ld a,(hl)			;61bf
	ld (hl),001h		;61c0
	inc hl			;61c2
	ld (hl),a			;61c3
	jp empieza_por_otro		;61c4
elige_a_quien:
	call espera_un_cuadro		;61c7
	ld a,(0cf49h)		;61ca   ; lo que se acaba de apretar
	bit 2,a		;61cd   ; izquierda
	jr nz,el_de_antes		;61cf
	bit 3,a		;61d1   ; derecha
	jr nz,el_siguiente		;61d3
	bit 4,a		;61d5   ; la barra
	jr nz,este_mismo		;61d7
	bit 5,a		;61d9   ; SHIFT
	jr nz,lo_deja		;61db
	jr elige_a_quien		;61dd
lo_deja:
	ld hl,(0d0d9h)		;61df   ; en que casilla esta
	call 0c83fh		;61e2   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;61e5   ; pinta las 7 por 7 baldosas de D6B0
	ld a,(0d0c0h)		;61e8   ; la ficha del que juega: su turno, de 1 a 4
	ld (04daeh),a		;61eb   ; a quien no hay que pintar
	ld bc,(0d0c0h)		;61ee   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_muneco		;61f2
	call 0c85ah		;61f5   ; pasa el dibujo que hay preparado a la ventana grande
	call 0c80fh		;61f8   ; limpia el cuadro de texto
	ld hl,069bdh		;61fb   ; la orden que borra la ventana de la derecha
	call 0c806h		;61fe   ; da al VDP la orden de 15 bytes de HL
	ld a,(0cf56h)		;6201   ; como estaba la F2
	ld (0cf55h),a		;6204   ; 1: sin animaciones (F2)
	jp L_6135		;6207
el_de_antes:
	ld hl,06beeh		;620a   ; cuantos quedan
	ld a,(hl)			;620d
	or a			;620e
	jr z,L_6222		;620f
	dec (hl)			;6211   ; el de la izquierda
L_6212:
	ld e,(hl)			;6212
	ld hl,062fch		;6213   ; el orden de los cuatro
	call byte_de_la_tabla		;6216
	ld b,(hl)			;6219
	ld a,(0d0c0h)		;621a   ; se salta a si mismo
	cp b			;621d
	jr z,el_de_antes		;621e
	jr L_628F		;6220   ; a si mismo no
L_6222:
	ld (hl),003h		;6222
	jr L_6212		;6224
el_siguiente:
	ld hl,06beeh		;6226   ; cuantos quedan
	ld a,(hl)			;6229
	cp 003h		;622a
	jr z,L_623F		;622c
	inc (hl)			;622e   ; el de la derecha
L_622F:
	ld e,(hl)			;622f
	ld hl,062fch		;6230   ; el orden de los cuatro
	call byte_de_la_tabla		;6233
	ld b,(hl)			;6236
	ld a,(0d0c0h)		;6237   ; se salta a si mismo
	cp b			;623a
	jr z,el_siguiente		;623b
	jr L_628F		;623d
L_623F:
	ld (hl),000h		;623f
	jr L_622F		;6241
este_mismo:
	ld a,(0cf56h)		;6243   ; como estaba la F2
	ld (0cf55h),a		;6246   ; 1: sin animaciones (F2)
	ld a,(06896h)		;6249   ; que objeto es
	cp 005h		;624c   ; 5: la carta secreta
	jp z,roba_un_general		;624e   ; la carta secreta
	ld a,014h		;6251   ; ruido de aceptar
	call 0c872h		;6253   ; toca lo que diga A y, si es musica, la apunta
	push ix		;6256
	ld a,001h		;6258   ; un dado
	call echa_los_dados		;625a
	call espera_los_dados		;625d   ; hasta que se paren todos
	call suma_los_dados		;6260
	ld l,005h		;6263   ; por cinco
	call 0c84bh		;6265   ; A por L, en DE
	pop ix		;6268
	ld a,(ix+025h)		;626a   ; los hombres que le costara la emboscada
	add a,e			;626d   ; se suma a lo que ya le esperase
	jr nc,L_6272		;626e
	ld a,0ffh		;6270
L_6272:
	ld (ix+025h),a		;6272   ; bit 3: tiene una emboscada
	set 3,(ix+022h)		;6275   ; aviso 3: le espera una emboscada
	ex de,hl			;6279
	call numero		;627a   ; HL en cinco letras, sin ceros delante
	ld de,09048h		;627d
	ld hl,048a9h		;6280   ; las dos ultimas cifras
	call 0c854h		;6283   ; escribe el texto de HL en la columna E y la linea D
	call quita_el_objeto		;6286   ; los de detras se corren un sitio
	call pinta_los_objetos		;6289   ; los ocho huecos, en dos filas de cuatro
	jp L_5C00		;628c
L_628F:
	call ensena_al_elegido		;628f
L_6292:
	ld a,(ix+000h)		;6292   ; su turno
	ld (04daeh),a		;6295   ; a quien no hay que pintar
	ld l,(ix+019h)		;6298   ; en que casilla esta
	ld h,(ix+01ah)		;629b   ; donde esta
	call 0c83fh		;629e   ; trae del mapa las 7 por 7 casillas de alrededor de HL
	call 0c83ch		;62a1   ; pinta las 7 por 7 baldosas de D6B0
	call pinta_a_los_demas		;62a4   ; A cada uno, si cae dentro de la ventana
	ld b,(ix+001h)		;62a7   ; que heroe es
	call pinta_su_muneco		;62aa
	call 0c85ah		;62ad   ; pasa el dibujo que hay preparado a la ventana grande
	ld c,(ix+001h)		;62b0   ; que heroe es
	xor a			;62b3
	call pinta_la_cara		;62b4
	ld a,(ix+001h)		;62b7   ; que heroe es
	call pinta_su_nombre		;62ba
	call 0c86ch		;62bd   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp nc,elige_a_quien		;62c0
	ld a,(06963h)		;62c3   ; lo que quiere hacer el ordenador
	bit 4,a		;62c6   ; ya tiene a quien
	jp nz,este_mismo		;62c8
	jp elige_a_quien_por_el		;62cb   ; al que vaya mas adelantado
ensena_al_elegido:
	ld a,(06beeh)		;62ce   ; cuantos quedan
	ld l,030h		;62d1   ; su ficha
	call 0c84bh		;62d3   ; A por L, en DE
	ld ix,0d000h		;62d6   ; las fichas de los cuatro
	add ix,de		;62da
	ret			;62dc
empieza_por_otro:
	ld ix,0d000h		;62dd   ; las fichas de los cuatro
	ld de,00030h		;62e1
	ld bc,00400h		;62e4
	ld a,(0d0c1h)		;62e7   ; que heroe es
L_62EA:
	cp (ix+001h)		;62ea   ; que heroe es
	jr nz,L_62F5		;62ed
	add ix,de		;62ef
	inc c			;62f1
	djnz L_62EA		;62f2
	ret			;62f4
L_62F5:
	ld a,c			;62f5
	ld (06beeh),a		;62f6   ; cuantos quedan
	jp L_628F		;62f9

; ----------------------------------------------------------------------
; DATOS el_orden_de_los_cuatro: El orden de los cuatro
;   0x62fc..0x6300  (4 bytes)
DATA_el_orden_de_los_cuatro:
	defb 000h,000h,000h,000h	; 62fc

; ======================================================================
; CODIGO 0x6300..0x6830  (1328 bytes)
; ======================================================================


caballo_veloz:
	call quita_el_objeto		;6300   ; los de detras se corren un sitio
	call pinta_los_objetos		;6303   ; los ocho huecos, en dos filas de cuatro
	call 0c86fh		;6306   ; los 30 cuadros que el ordenador espera antes de contestar
	call 0c80fh		;6309   ; limpia el cuadro de texto
	ld a,002h		;630c   ; dos dados
	call echa_los_dados		;630e
	jp L_416E		;6311
quita_el_objeto:		; Los de detras se corren un sitio
	ld hl,0d0c0h		;6314   ; la ficha del que juega: su turno, de 1 a 4
	ld b,007h		;6317
	ld a,(069cch)		;6319   ; la opcion senalada
	add a,011h		;631c
	cp 018h		;631e
	jr nz,cierra_el_hueco		;6320
	ld hl,0d0d8h		;6322   ; el ultimo de sus objetos
	jr borra_el_ultimo		;6325
cierra_el_hueco:
	ld e,a			;6327
	ld d,000h		;6328
	add hl,de			;632a   ; el hueco
	ex de,hl			;632b
	push de			;632c
	pop hl			;632d
	inc hl			;632e   ; desde el de despues
	ld a,b			;632f
	ld bc,(069cch)		;6330   ; la opcion senalada
	sub c			;6334   ; cuantos hay detras
	ld c,a			;6335
	ld b,000h		;6336
	ldir		;6338   ; todos un sitio
	dec hl			;633a
borra_el_ultimo:
	ld (hl),000h		;633b
	ret			;633d
nombra_el_objeto:
	ld a,(069cch)		;633e   ; la opcion senalada
	ld hl,06897h		;6341   ; cual se ha descrito
	cp (hl)			;6344
	ret z			;6345
	ld (hl),a			;6346
	ld e,a			;6347
	ld hl,0d0d1h		;6348   ; su arma
	call byte_de_la_tabla		;634b
	or a			;634e   ; 0: hueco vacio
	jr z,hueco_vacio		;634f
	ld (06896h),a		;6351   ; que objeto es
	ld hl,06879h		;6354   ; la orden que borra la descripcion
	call 0c806h		;6357   ; da al VDP la orden de 15 bytes de HL
	ld a,(06896h)		;635a   ; que objeto es
	dec a			;635d
	ld de,(0a804h)		;635e   ; su nombre
	call 0c866h		;6362   ; HL = la entrada A de la lista de direcciones DE
	jp 0c851h		;6365   ; escribe el texto de HL en el cuadro
hueco_vacio:
	ld (06896h),a		;6368   ; que objeto es
	ld hl,06879h		;636b   ; la orden que borra la descripcion
	jp 0c806h		;636e   ; da al VDP la orden de 15 bytes de HL
elige_por_el_el_objeto:
	call nombra_el_objeto		;6371
	call 0c86fh		;6374   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,06963h		;6377   ; lo que quiere hacer el ordenador
	ld a,(hl)			;637a
	cp 003h		;637b   ; 3: la carta secreta
	jr z,la_carta		;637d
	bit 0,(hl)		;637f   ; que se cure con un objeto
	jr z,el_que_toque		;6381
	ld hl,0d0d1h		;6383   ; su arma
	ld bc,00800h		;6386
	ld a,(0d0e2h)		;6389   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	bit 1,a		;638c   ; aviso 1: enfermo
	jp nz,busca_para_la_enfermedad		;638e
L_6391:
	ld a,(hl)			;6391   ; un hechizo o una pildora
	or a			;6392
	jr z,L_6399		;6393
	cp 004h		;6395
	jr c,ya_lo_tiene		;6397
L_6399:
	inc hl			;6399   ; el hueco siguiente
	inc c			;639a
	djnz L_6391		;639b
ya_lo_tiene:
	ld a,c			;639d
	call pon_la_flecha_en		;639e
	call nombra_el_objeto		;63a1
	call 0c86fh		;63a4   ; los 30 cuadros que el ordenador espera antes de contestar
	jp lo_usa		;63a7
el_que_toque:
	ld a,006h		;63aa
	bit 1,(hl)		;63ac
	jr nz,L_63B2		;63ae
	ld a,007h		;63b0
L_63B2:
	ld hl,0d0d1h		;63b2   ; su arma
	ld bc,00800h		;63b5
busca_el_objeto:
	cp (hl)			;63b8   ; es el que busca
	jr z,ya_lo_tiene		;63b9
	inc hl			;63bb   ; el hueco siguiente
	inc c			;63bc
	djnz busca_el_objeto		;63bd
	jp ya_lo_tiene		;63bf   ; no lo tiene: usa el que caiga
la_carta:
	ld hl,0d0d1h		;63c2   ; su arma
	ld bc,00800h		;63c5
	ld a,005h		;63c8
	jr busca_el_objeto		;63ca
busca_para_la_enfermedad:
	ld a,(hl)			;63cc
	or a			;63cd
	jr z,L_63D4		;63ce
	cp 003h		;63d0
	jr c,ya_lo_tiene		;63d2
L_63D4:
	inc hl			;63d4
	inc c			;63d5
	djnz busca_para_la_enfermedad		;63d6
	ld hl,0d0d1h		;63d8   ; su arma
	ld bc,00800h		;63db
	jr L_6391		;63de
elige_a_quien_por_el:		; Al que vaya mas adelantado
	ld hl,06963h		;63e0   ; lo que quiere hacer el ordenador
	set 4,(hl)		;63e3   ; ya tiene a quien
	ld b,004h		;63e5
	ld ix,0d000h		;63e7   ; las fichas de los cuatro
	ld de,(0d0d9h)		;63eb   ; en que casilla esta
	ld a,e			;63ef
	and 0e0h		;63f0
	ld e,a			;63f2
L_63F3:
	ld a,(0d0c0h)		;63f3   ; la ficha del que juega: su turno, de 1 a 4
	cp (ix+000h)		;63f6   ; su turno
	jr z,L_6414		;63f9
	ld a,(06963h)		;63fb   ; lo que quiere hacer el ordenador
	cp 003h		;63fe
	jr nz,L_6408		;6400
	ld a,(ix+026h)		;6402   ; cuantos generales tiene
	or a			;6405
	jr z,L_6414		;6406
L_6408:
	ld l,(ix+019h)		;6408   ; lee dos veces el mismo byte: la fila sale mal
	ld h,(ix+019h)		;640b   ; en que casilla esta
	xor a			;640e
	sbc hl,de		;640f
	jp c,L_6292		;6411   ; si no va mas adelantado, el siguiente
L_6414:
	push de			;6414
	ld de,00030h		;6415   ; la ficha siguiente
	add ix,de		;6418
	pop de			;641a
	djnz L_63F3		;641b
al_azar:
	call 0c84eh		;641d   ; un numero al azar de 0 a 255, en A
	and 003h		;6420   ; uno de los cuatro
	ld (06beeh),a		;6422   ; cuantos quedan
	ld l,030h		;6425
	call 0c84bh		;6427   ; A por L, en DE
	ld hl,0d000h		;642a   ; las fichas de los cuatro
	add hl,de			;642d
	ld a,(0d0c0h)		;642e   ; la ficha del que juega: su turno, de 1 a 4
	cp (hl)			;6431
	jr z,al_azar		;6432
	ld a,(06963h)		;6434   ; lo que quiere hacer el ordenador
	cp 003h		;6437
	jp nz,L_628F		;6439
	ld de,00026h		;643c
	add hl,de			;643f
	ld a,(hl)			;6440
	or a			;6441
	jr z,al_azar		;6442
	jp L_628F		;6444
orden_generales:
	ld a,(0d0e6h)		;6447   ; cuantos generales tiene
	or a			;644a
	jp nz,ensena_los_generales		;644b
	call 0c80fh		;644e   ; limpia el cuadro de texto
	ld a,015h		;6451   ; ruido de no
	call 0c872h		;6453   ; toca lo que diga A y, si es musica, la apunta
	ld a,036h		;6456   ; texto 36: No tienes vasallos.
	call dice		;6458   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;645b   ; los 30 cuadros que el ordenador espera antes de contestar
	jp menu_de_ordenes		;645e   ; SHIFT
ensena_los_generales:
	call carga_los_generales		;6461
	ld a,008h		;6464   ; bit 3: solo mirar
	ld (06962h),a		;6466   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	call 0c803h		;6469   ; la vuelve a poner
	call ventana_de_generales		;646c
	call 0c80fh		;646f   ; limpia el cuadro de texto
	xor a			;6472
	ld (06962h),a		;6473   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	jp L_4097		;6476
roba_un_general:		; La carta secreta
	ld a,(ix+026h)		;6479   ; cuantos generales tiene
	or a			;647c
	jr nz,escoge_general		;647d
	ld a,001h		;647f
	ld (0cf55h),a		;6481   ; 1: sin animaciones (F2)
	ld a,015h		;6484   ; ruido de no
	call 0c872h		;6486   ; toca lo que diga A y, si es musica, la apunta
	ld a,036h		;6489   ; texto 36: No tienes vasallos.
	ld de,09048h		;648b
	call dice_en		;648e
	call 0c86fh		;6491   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,090h		;6494
	ld (0cf9ah),a		;6496   ; la linea del cuadro
	ld a,010h		;6499
	ld (0cf9eh),a		;649b   ; el alto del cuadro
	call 0c80fh		;649e   ; limpia el cuadro de texto
	ld a,080h		;64a1
	ld (0cf9ah),a		;64a3   ; la linea del cuadro
	ld a,020h		;64a6
	ld (0cf9eh),a		;64a8   ; el alto del cuadro
	jp elige_a_quien		;64ab
escoge_general:
	ld (06830h),a		;64ae   ; cuantos generales hay en la lista
	push ix		;64b1
	ld a,014h		;64b3   ; ruido de aceptar
	call 0c872h		;64b5   ; toca lo que diga A y, si es musica, la apunta
	pop ix		;64b8
	ld (0686dh),ix		;64ba   ; la ficha del otro
	ld de,0000ch		;64be
	add ix,de		;64c1
	ld (0686fh),ix		;64c3   ; los generales del otro
	ld hl,(0686fh)		;64c7   ; los generales del otro
	ld de,06831h		;64ca   ; los generales de la lista
	ld bc,00005h		;64cd   ; sus cinco
	ldir		;64d0   ; 5 bytes
	call 0c857h		;64d2   ; pasa la ventana de la derecha, columna a columna
	call 0c80fh		;64d5   ; limpia el cuadro de texto
	ld a,037h		;64d8   ; texto 37: ¿A quién te quieres llevar?
	call dice		;64da   ; escribe en el cuadro el texto A de la lista de A800
	call carga_los_generales		;64dd
	call lista_de_generales		;64e0
	xor a			;64e3
	ld (0683bh),a		;64e4   ; el general que se mira
	call ensena_al_general		;64e7   ; la cara y los numeros
	call elige_general		;64ea
	jr nc,lo_intenta		;64ed
	ld a,015h		;64ef   ; ruido de no
	call 0c872h		;64f1   ; toca lo que diga A y, si es musica, la apunta
	call 0c80fh		;64f4   ; limpia el cuadro de texto
	ld a,001h		;64f7
	ld (0cf55h),a		;64f9   ; 1: sin animaciones (F2)
	call 0c857h		;64fc   ; pasa la ventana de la derecha, columna a columna
	ld a,034h		;64ff   ; texto 34: ¡[héroe] usa [objeto]!
	call dice		;6501   ; escribe en el cuadro el texto A de la lista de A800
	ld a,035h		;6504   ; texto 35: Elige un general.
	ld de,08848h		;6506
	call dice_en		;6509
	jp L_628F		;650c
lo_intenta:
	ld hl,(0cfbbh)		;650f   ; el nombre del otro
	ld (06877h),hl		;6512   ; su nombre
	ld a,(069cch)		;6515   ; la opcion senalada
	ld (06875h),a		;6518   ; en que sitio de la lista esta
	call cual_es_este		;651b
	inc a			;651e
	ld (06876h),a		;651f   ; que general es
	ld a,(069ceh)		;6522   ; el objeto que se usa
	ld (069cch),a		;6525   ; la opcion senalada
	call quita_el_objeto		;6528   ; los de detras se corren un sitio
	call pinta_los_objetos		;652b   ; los ocho huecos, en dos filas de cuatro
	ld a,038h		;652e   ; texto 38: [héroe] envía a [rival]: [objeto].
	ld de,08848h		;6530
	call dice_en		;6533
	call 0c84eh		;6536   ; tres de cada ocho veces, acepta
	and 007h		;6539
	cp 003h		;653b
	jr c,se_viene		;653d
	ld a,039h		;653f   ; texto 39: [rival] no acepta cambiar de señor.
	call dice		;6541   ; escribe en el cuadro el texto A de la lista de A800
	jp L_5C00		;6544
se_viene:
	call resta_al_general		;6547
	ld l,030h		;654a
	ld a,(ix+000h)		;654c   ; su turno
	dec a			;654f
	call 0c84bh		;6550   ; A por L, en DE
	ld a,e			;6553
	add a,050h		;6554
	ld e,a			;6556
	ld d,0b0h		;6557
	ld l,(ix+01ch)		;6559   ; los hombres que puede llevar
	call pon_tres_cifras		;655c
	ld a,03ah		;655f   ; texto 3A: [rival] entra al servicio de [héroe].
	call dice		;6561   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e6h		;6564   ; cuantos generales tiene
	ld a,(hl)			;6567
	cp 005h		;6568
	jr z,sin_sitio		;656a
	inc (hl)			;656c
L_656D:
	call suma_al_general		;656d   ; sus hombres, AT, DF y MP, a los del heroe
	call pinta_los_numeros		;6570
	ld a,(06962h)		;6573   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;6576
	ret nz			;6577
	jp L_5C00		;6578
sin_sitio:
	ld hl,(0686dh)		;657b   ; la ficha del otro
	ld (06871h),hl		;657e   ; el otro, guardado
	ld hl,(0686fh)		;6581   ; los generales del otro
	ld (06873h),hl		;6584   ; sus generales, guardado
a_quien_echa:
	call 0c80fh		;6587   ; limpia el cuadro de texto
	ld a,03bh		;658a   ; texto 3B: [héroe] ya no puede tener más vasallos. ¿A quién despides?
	call dice		;658c   ; escribe en el cuadro el texto A de la lista de A800
ventana_de_generales:
	call 0c857h		;658f   ; pasa la ventana de la derecha, columna a columna
	ld ix,0d0c0h		;6592   ; la ficha del que juega: su turno, de 1 a 4
	ld a,(0d0e6h)		;6596   ; cuantos generales tiene
	ld (06830h),a		;6599   ; cuantos generales hay en la lista
	ld hl,0d0cch		;659c   ; las casillas de sucesos van con la partida
	ld de,06831h		;659f   ; los generales de la lista
	ld bc,00005h		;65a2
	ldir		;65a5   ; 5 bytes
	call lista_de_generales		;65a7
	xor a			;65aa
	ld (0683bh),a		;65ab   ; el general que se mira
	call ensena_al_general		;65ae   ; la cara y los numeros
	call elige_general		;65b1
	jr c,no_echa_a_nadie		;65b4
	ld a,(069cch)		;65b6   ; la opcion senalada
	ld (06875h),a		;65b9   ; en que sitio de la lista esta
	ld hl,0d0c0h		;65bc   ; la ficha del que juega: su turno, de 1 a 4
	ld (0686dh),hl		;65bf   ; la ficha del otro
	ld hl,0d0cch		;65c2   ; sus cinco generales
	ld (0686fh),hl		;65c5   ; los generales del otro
	call resta_al_general		;65c8
	ld a,(06876h)		;65cb   ; que general es
	dec a			;65ce
	ld l,008h		;65cf
	call 0c84bh		;65d1   ; A por L, en DE
	ld hl,(08002h)		;65d4   ; los numeros de los generales
	add hl,de			;65d7
	ld (06863h),hl		;65d8   ; los numeros del general
	ld hl,0d0e6h		;65db   ; cuantos generales tiene
	inc (hl)			;65de
	jp L_656D		;65df
no_echa_a_nadie:
	ld hl,06962h		;65e2   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 3,(hl)		;65e5   ; solo mira a sus generales
	ret nz			;65e7
	call 0c80fh		;65e8   ; limpia el cuadro de texto
	ld hl,(06877h)		;65eb   ; su nombre
	ld (0cfbbh),hl		;65ee   ; el nombre del otro
	ld a,03ch		;65f1   ; texto 3C: ¿Dejas sin contratar a [rival]?
	call dice		;65f3   ; escribe en el cuadro el texto A de la lista de A800
	ld a,(0cfb1h)		;65f6   ; la respuesta: 0 si, 1 no
	or a			;65f9
	jp z,L_6600		;65fa
	jp a_quien_echa		;65fd
L_6600:
	ld a,(06962h)		;6600   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	or a			;6603
	ret nz			;6604
	jp L_5C00		;6605
elige_general:
	ld a,(06830h)		;6608   ; cuantos generales hay en la lista
	dec a			;660b
	ld (06a00h),a		;660c   ; cuantos generales
	ld hl,069ffh		;660f   ; menu de los generales
	ld a,020h		;6612
	call abre_el_menu		;6614
	ld a,0d0h		;6617
	call pinta_la_flecha		;6619
	call 0c86ch		;661c   ; con acarreo si el que juega ahora lo lleva el ordenador
	jr c,elige_el_peor		;661f
L_6621:
	call espera_un_cuadro		;6621
	call mueve_la_flecha		;6624
	call cambia_de_general		;6627
	ld a,(0cf49h)		;662a   ; la barra
	bit 4,a		;662d   ; la barra
	jr nz,L_6639		;662f
	bit 5,a		;6631   ; SHIFT
	jr nz,L_6637		;6633
	jr L_6621		;6635
L_6637:
	scf			;6637
	ret			;6638
L_6639:
	ld hl,06962h		;6639   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	bit 3,(hl)		;663c   ; solo mira a sus generales
	jr nz,L_6621		;663e
	xor a			;6640
	ret			;6641
cambia_de_general:
	ld a,(069cch)		;6642   ; la opcion senalada
	ld hl,0683bh		;6645   ; el general que se mira
	cp (hl)			;6648
	ret z			;6649
	ld (hl),a			;664a
	jp ensena_al_general		;664b   ; la cara y los numeros
elige_el_peor:		; El ordenador echa al del numero mas bajo
	call 0c86fh		;664e   ; los 30 cuadros que el ordenador espera antes de contestar
	ld hl,06831h		;6651   ; los generales de la lista
	ld bc,(l682fh)		;6654
	ld e,0ffh		;6658
	ld a,(hl)			;665a
	inc hl			;665b
L_665C:
	inc e			;665c
	cp (hl)			;665d
	jr c,L_6661		;665e
	ld a,(hl)			;6660
L_6661:
	inc hl			;6661   ; el mas bajo hasta ahora
	djnz L_665C		;6662
	ld a,e			;6664
	ld (069cch),a		;6665   ; la opcion senalada
	call pon_la_flecha_en		;6668
	call cambia_de_general		;666b
	call 0c86fh		;666e   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,014h		;6671   ; ruido de aceptar
	call 0c872h		;6673   ; toca lo que diga A y, si es musica, la apunta
	xor a			;6676
	ret			;6677
suma_al_general:		; Sus hombres, AT, DF y MP, a los del heroe
	ld iy,(06863h)		;6678   ; los numeros del general
	ld b,004h		;667c
	ld hl,06865h		;667e   ; a que casillas de la ficha se suman
L_6681:
	ld e,(hl)			;6681   ; a que casilla de la ficha
	inc hl			;6682
	ld d,(hl)			;6683
	inc hl			;6684
	ld a,(de)			;6685   ; se suma
	add a,(iy+000h)		;6686
	ld (de),a			;6689
	inc iy		;668a
	djnz L_6681		;668c
	ld hl,(0d0c4h)		;668e   ; su ataque
	ld h,006h		;6691   ; el ataque, entre 6: los dados
	call 0c842h		;6693   ; L entre H: queda el cociente en L y el resto en H
	ld a,l			;6696
	or a			;6697
	jr nz,L_669B		;6698
	inc a			;669a
L_669B:
	cp 007h		;669b
	jr c,L_66A1		;669d   ; no mas de 6 dados
	ld a,006h		;669f
L_66A1:
	ld (0d0deh),a		;66a1   ; los dados de su ataque
	ld a,(0d0e7h)		;66a4   ; lo que sobra, mas lo del arma
	add a,h			;66a7
	cp 00ah		;66a8
	jr c,L_66AE		;66aa
	ld a,009h		;66ac   ; no mas de 9
L_66AE:
	ld (0d0dfh),a		;66ae   ; los puntos fijos de su ataque
	call pinta_los_numeros		;66b1
	ld hl,0d0cch		;66b4   ; en su ficha, el primer sitio libre
	ld bc,00005h		;66b7
	xor a			;66ba
	cpir		;66bb
	ret nz			;66bd
	dec hl			;66be
	ld a,(06876h)		;66bf   ; que general es
	ld (hl),a			;66c2
	ld hl,0d0f2h		;66c3   ; y en la lista de los que ya no salen
	ld bc,00014h		;66c6
	xor a			;66c9
	cpir		;66ca
	ret nz			;66cc
	dec hl			;66cd
	ld a,(06876h)		;66ce   ; que general es
	ld (hl),a			;66d1
	ret			;66d2
resta_al_general:
	ld hl,06831h		;66d3   ; los generales de la lista
	ld de,(06875h)		;66d6   ; en que sitio de la lista esta
	call byte_de_la_tabla		;66da
	ld hl,0d0f2h		;66dd   ; vuelve a poder salir
	ld bc,00014h		;66e0
	cpir		;66e3
	jr nz,L_66EA		;66e5
	dec hl			;66e7
	ld (hl),000h		;66e8
L_66EA:
	ld hl,06831h		;66ea   ; los generales de la lista
	ld b,004h		;66ed
	ld a,(06875h)		;66ef   ; en que sitio de la lista esta
	ld (069cch),a		;66f2   ; la opcion senalada
	cp 004h		;66f5
	jr nz,L_6701		;66f7
	ld hl,06835h		;66f9   ; el ultimo general de la lista
	call borra_el_ultimo		;66fc
	jr L_6704		;66ff
L_6701:
	call cierra_el_hueco		;6701
L_6704:
	ld hl,06831h		;6704   ; los generales de la lista
	ld de,(0686fh)		;6707   ; los generales del otro
	ld bc,00005h		;670b   ; lo que sumaba, fuera
	ldir		;670e   ; 5 bytes
	ld ix,(0686dh)		;6710   ; la ficha del otro
	dec (ix+026h)		;6714   ; un general menos
	ld hl,(06863h)		;6717   ; los numeros del general
	ld a,(ix+01ch)		;671a   ; los hombres que puede llevar
	sub (hl)			;671d
	inc hl			;671e
	ld (ix+01ch),a		;671f   ; los hombres que puede llevar
	ld a,(ix+004h)		;6722   ; su ataque
	sub (hl)			;6725
	inc hl			;6726
	ld (ix+004h),a		;6727   ; su ataque
	ld a,(ix+005h)		;672a   ; su DF
	sub (hl)			;672d
	inc hl			;672e
	ld (ix+005h),a		;672f   ; su DF
	ld a,(ix+01dh)		;6732   ; los MP que puede llevar
	sub (hl)			;6735
	ld (ix+01dh),a		;6736   ; los MP que puede llevar
	ld l,(ix+004h)		;6739   ; su ataque
	ld h,006h		;673c   ; el ataque, entre 6: los dados
	call 0c842h		;673e   ; L entre H: queda el cociente en L y el resto en H
	ld a,l			;6741
	or a			;6742
	jr nz,L_6746		;6743
	inc a			;6745
L_6746:
	ld (ix+01eh),a		;6746   ; los dados de su ataque
	ld a,h			;6749
	add a,(ix+027h)		;674a   ; lo que suma su arma
	cp 00ah		;674d
	jr c,L_6753		;674f
	ld a,009h		;6751
L_6753:
	ld (ix+01fh),a		;6753   ; los puntos fijos de su ataque
	ld a,(ix+01ch)		;6756   ; los hombres no pasan de los que caben
	cp (ix+002h)		;6759   ; sus hombres
	jr nc,L_6761		;675c
	ld (ix+002h),a		;675e   ; sus hombres
L_6761:
	ld a,(ix+01dh)		;6761   ; los MP que puede llevar
	cp (ix+003h)		;6764   ; sus MP
	ret nc			;6767
	ld (ix+003h),a		;6768   ; sus MP
	ret			;676b
lista_de_generales:
	ld bc,(l682fh)		;676c
	ld ix,06831h		;6770   ; los generales de la lista
	ld a,031h		;6774
	ld (06836h),a		;6776   ; el numero que va delante del nombre
	ld a,050h		;6779
	ld (0683ch),a		;677b   ; la linea del nombre
L_677E:
	push bc			;677e   ; su nombre, en la lista
	ld a,(ix+000h)		;677f   ; su turno
	dec a			;6782
	ld de,(08000h)		;6783   ; la lista de los nombres de los generales
	call 0c866h		;6787   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;678a   ; el nombre del otro
	ld hl,06836h		;678d   ; el numero que va delante del nombre
	ld de,(0683bh)		;6790   ; el general que se mira
	ld e,058h		;6794
	call 0c854h		;6796   ; escribe el texto de HL en la columna E y la linea D
	ld hl,0683ch		;6799   ; ocho lineas mas abajo
	ld a,(hl)			;679c
	add a,008h		;679d
	ld (hl),a			;679f   ; el numero siguiente
	ld hl,06836h		;67a0   ; el numero que va delante del nombre
	inc (hl)			;67a3
	inc ix		;67a4
	pop bc			;67a6
	djnz L_677E		;67a7
	ret			;67a9
ensena_al_general:		; La cara y los numeros
	ld hl,06855h		;67aa   ; «NAME»
	ld de,01050h		;67ad
	call 0c854h		;67b0   ; escribe el texto de HL en la columna E y la linea D
	call cual_es_este		;67b3
	ld de,(08000h)		;67b6   ; la lista de los nombres de los generales
	call 0c866h		;67ba   ; HL = la entrada A de la lista de direcciones DE
	ld (0cfbbh),hl		;67bd   ; el nombre del otro
	ld de,01078h		;67c0
	call 0c854h		;67c3   ; escribe el texto de HL en la columna E y la linea D
	call cual_es_este		;67c6
	ld l,a			;67c9
	ld h,000h		;67ca
	add hl,hl			;67cc   ; cuatro piezas por cara
	add hl,hl			;67cd
	ld de,(08004h)		;67ce   ; las caras de los generales
	add hl,de			;67d2
	ex de,hl			;67d3
	call pinta_una_cara		;67d4   ; la cara de un general son cuatro piezas
	call cual_es_este		;67d7
	ld l,008h		;67da
	call 0c84bh		;67dc   ; A por L, en DE
	ld hl,(08002h)		;67df   ; los numeros de los generales
	add hl,de			;67e2
	ld (06863h),hl		;67e3   ; los numeros del general
	ld iy,(06863h)		;67e6   ; los numeros del general
	ld l,(iy+000h)		;67ea
	ld de,06840h		;67ed   ; sus hombres, en letras
	call dos_cifras		;67f0
	ld l,(iy+003h)		;67f3
	ld de,06846h		;67f6   ; sus MP, en letras
	call dos_cifras		;67f9
	ld l,(iy+001h)		;67fc
	ld de,0684ch		;67ff   ; su ataque, en letras
	call dos_cifras		;6802
	ld l,(iy+002h)		;6805
	ld de,06852h		;6808   ; su DF, en letras
	call dos_cifras		;680b
	ld hl,0683dh		;680e   ; los cuatro numeros del general
	ld de,02078h		;6811
	jp 0c854h		;6814   ; escribe el texto de HL en la columna E y la linea D
dos_cifras:
	push de			;6817
	call numero_corto		;6818
	pop hl			;681b
	ld de,(048a9h)		;681c   ; las dos ultimas cifras
	ld (hl),e			;6820
	inc hl			;6821
	ld (hl),d			;6822
	ret			;6823
cual_es_este:
	ld de,(0683bh)		;6824   ; el general que se mira
	ld hl,06831h		;6828   ; los generales de la lista
	call byte_de_la_tabla		;682b
	dec a			;682e
L_682F:
	ret			;682f

; ----------------------------------------------------------------------
; DATOS cuantos_generales_hay_en_la_lista: Cuantos generales hay en la lista
;   0x6830..0x6831  (1 bytes)
DATA_cuantos_generales_hay_en_la_lista:
	defb 000h	; 6830

; ----------------------------------------------------------------------
; DATOS los_generales_de_la_lista: Los generales de la lista
;   0x6831..0x6832  (1 bytes)
DATA_los_generales_de_la_lista:
	defb 000h	; 6831

; ----------------------------------------------------------------------
; DATOS dos_de_lo_que_pide_el_general: Dos de lo que pide el general
;   0x6832..0x6835  (3 bytes)
DATA_dos_de_lo_que_pide_el_general:
	defb 000h,000h,000h	; 6832

; ----------------------------------------------------------------------
; DATOS el_ultimo_general_de_la_lista: El ultimo general de la lista
;   0x6835..0x6836  (1 bytes)
DATA_el_ultimo_general_de_la_lista:
	defb 000h	; 6835

; ----------------------------------------------------------------------
; DATOS el_numero_que_va_delante_del_nombre: El numero que va delante del
;   nombre
;   0x6836..0x683b  (5 bytes)
DATA_el_numero_que_va_delante_del_nombre:
	defb 031h,03ah,06eh,031h,0ffh	; 6836

; ----------------------------------------------------------------------
; DATOS el_general_que_se_mira: El general que se mira
;   0x683b..0x683c  (1 bytes)
DATA_el_general_que_se_mira:
	defb 000h	; 683b

; ----------------------------------------------------------------------
; DATOS la_linea_del_nombre: La linea del nombre
;   0x683c..0x683d  (1 bytes)
DATA_la_linea_del_nombre:
	defb 000h	; 683c

; ----------------------------------------------------------------------
; DATOS los_cuatro_numeros_del_general: Los cuatro numeros del general
;   0x683d..0x6840  (3 bytes)
DATA_los_cuatro_numeros_del_general:
	defb 048h,050h,03ah	; 683d

; ----------------------------------------------------------------------
; DATOS sus_hombres_en_letras: Sus hombres, en letras
;   0x6840..0x6846  (6 bytes)
DATA_sus_hombres_en_letras:
	defb 030h,030h,040h,04dh,050h,03ah	; 6840

; ----------------------------------------------------------------------
; DATOS sus_mp_en_letras: Sus MP, en letras
;   0x6846..0x684c  (6 bytes)
DATA_sus_mp_en_letras:
	defb 030h,030h,040h,041h,054h,03ah	; 6846

; ----------------------------------------------------------------------
; DATOS su_ataque_en_letras: Su ataque, en letras
;   0x684c..0x6852  (6 bytes)
DATA_su_ataque_en_letras:
	defb 030h,030h,040h,044h,046h,03ah	; 684c

; ----------------------------------------------------------------------
; DATOS su_df_en_letras: Su DF, en letras
;   0x6852..0x6855  (3 bytes)
DATA_su_df_en_letras:
	defb 030h,030h,0ffh	; 6852

; ----------------------------------------------------------------------
; DATOS name: «NAME»
;   0x6855..0x6863  (14 bytes)
DATA_name:
	defb 04eh,041h,04dh,045h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 6855  NAME         .

; ----------------------------------------------------------------------
; DATOS los_numeros_del_general: Los numeros del general
;   0x6863..0x6865  (2 bytes)
DATA_los_numeros_del_general:
	defb 000h,000h	; 6863

; ----------------------------------------------------------------------
; DATOS a_que_casillas_de_la_ficha_se: A que casillas de la ficha se suman
;   0x6865..0x686d  (8 bytes)
DATA_a_que_casillas_de_la_ficha_se:
	defb 0dch,0d0h,0c4h,0d0h,0c5h,0d0h,0ddh,0d0h	; 6865  ........

; ----------------------------------------------------------------------
; DATOS la_ficha_del_otro: La ficha del otro
;   0x686d..0x686f  (2 bytes)
DATA_la_ficha_del_otro:
	defb 000h,000h	; 686d

; ----------------------------------------------------------------------
; DATOS los_generales_del_otro: Los generales del otro
;   0x686f..0x6871  (2 bytes)
DATA_los_generales_del_otro:
	defb 000h,000h	; 686f

; ----------------------------------------------------------------------
; DATOS el_otro_guardado: El otro, guardado
;   0x6871..0x6873  (2 bytes)
DATA_el_otro_guardado:
	defb 000h,000h	; 6871

; ----------------------------------------------------------------------
; DATOS sus_generales_guardado: Sus generales, guardado
;   0x6873..0x6875  (2 bytes)
DATA_sus_generales_guardado:
	defb 000h,000h	; 6873

; ----------------------------------------------------------------------
; DATOS en_que_sitio_de_la_lista_esta: En que sitio de la lista esta
;   0x6875..0x6876  (1 bytes)
DATA_en_que_sitio_de_la_lista_esta:
	defb 000h	; 6875

; ----------------------------------------------------------------------
; DATOS que_general_es: Que general es
;   0x6876..0x6877  (1 bytes)
DATA_que_general_es:
	defb 000h	; 6876

; ----------------------------------------------------------------------
; DATOS su_nombre: Su nombre
;   0x6877..0x6879  (2 bytes)
DATA_su_nombre:
	defb 000h,000h	; 6877

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_descripcion: La orden que borra la descripcion
;   0x6879..0x6888  (15 bytes)
DATA_la_orden_que_borra_la_descripcion:
	defb 000h,000h,000h,000h,048h,000h,080h,000h,040h,000h,008h,000h,000h,000h,0c0h	; 6879  ....H...@......

; ----------------------------------------------------------------------
; DATOS que_hace_cada_objeto: Que hace cada objeto
;   0x6888..0x6896  (14 bytes)
DATA_que_hace_cada_objeto:
	defb 04bh,061h,04fh,061h,053h,061h,04bh,061h,0a1h,061h,000h,063h,0a1h,061h	; 6888  KaOaSaKa.a.c.a

; ----------------------------------------------------------------------
; DATOS que_objeto_es: Que objeto es
;   0x6896..0x6897  (1 bytes)
DATA_que_objeto_es:
	defb 000h	; 6896

; ----------------------------------------------------------------------
; DATOS cual_se_ha_descrito: Cual se ha descrito
;   0x6897..0x6898  (1 bytes)
DATA_cual_se_ha_descrito:
	defb 000h	; 6897

; ----------------------------------------------------------------------
; DATOS la_enfermedad_se_ha_curado: «La enfermedad se ha curado»
;   0x6898..0x68ad  (21 bytes)
DATA_la_enfermedad_se_ha_curado:
	defb 0edh,092h,09ch,0e0h,0e1h,0e9h,020h,0ebh,0deh,08eh,093h,097h,096h,0deh,020h,0e5h	; 6898  ...... ....... .
	defb 095h,08fh,0e0h,021h,0ffh	; 68a8

; ======================================================================
; CODIGO 0x68ad..0x6962  (181 bytes)
; ======================================================================


golpe_del_enemigo:
	ld a,001h		;68ad
	ld (06964h),a		;68af   ; a quien le toca pegar: 0 el jugador
	ld a,032h		;68b2   ; texto 32: ¡[rival] ataca!
	call dice		;68b4   ; escribe en el cuadro el texto A de la lista de A800
	call 0c86fh		;68b7   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(06a17h)		;68ba   ; los dados de su hechizo
	or a			;68bd
	jr z,el_ataque_del_enemigo		;68be
	call 0c84eh		;68c0   ; un numero al azar de 0 a 255, en A
	and 03fh		;68c3   ; al azar, de 0 a 63
	ld b,a			;68c5
	ld a,(06a1bh)		;68c6   ; cada cuanto usa el hechizo
	srl a		;68c9
	cp b			;68cb
	jr c,el_ataque_del_enemigo		;68cc
	ld a,(06a17h)		;68ce   ; los dados del hechizo; pero lo siguiente que hace es cargar otra cosa encima
el_ataque_del_enemigo:
	ld a,(06a16h)		;68d1   ; siempre el ataque normal: el hechizo no llega a usarse nunca
	ld b,a			;68d4
	and 0f0h		;68d5   ; los dados, en los cuatro bits de arriba
	rrca			;68d7
	rrca			;68d8
	rrca			;68d9
	rrca			;68da
	ld l,a			;68db
	ld (04712h),a		;68dc   ; cuantos dados
	ld a,b			;68df
	and 00fh		;68e0   ; y los puntos, en los de abajo
	ld e,a			;68e2
	ld (069adh),a		;68e3   ; los puntos fijos
	call escribe_los_dados		;68e6   ; «nD+n =»
	ld a,(04712h)		;68e9   ; cuantos dados
	call echa_y_suma		;68ec   ; los dados, mas los puntos fijos
	ld hl,(0d0c5h)		;68ef   ; su DF
	ld a,l			;68f2
	ld (0699dh),a		;68f3   ; la DF que queda por quitar
	call numero_corto		;68f6
	ld a,028h		;68f9   ; texto 28: DF de [héroe] = [n]
	ld de,09048h		;68fb
	call dice_en		;68fe
	call 0c86fh		;6901   ; los 30 cuadros que el ordenador espera antes de contestar
	call borra_los_dados		;6904   ; las seis fichas de los dados, a cero
	xor a			;6907
	ld (0699eh),a		;6908   ; los hombres que ha quitado
	call quita_de_uno_en_uno		;690b   ; primero la DF y luego los hombres
	call 0c80fh		;690e   ; limpia el cuadro de texto
	ld a,(0d0c2h)		;6911   ; sus hombres
	or a			;6914   ; le quedan hombres
	jp nz,siguiente_golpe		;6915
	ld hl,06962h		;6918   ; como va el combate: 0 jefe, 1 sin DF, 2 perdido, 3 solo mirar, 6 el ultimo, 7 en combate
	set 2,(hl)		;691b   ; ha perdido
	call 00f87h		;691d   ; calla
	ld a,008h		;6920   ; musica de un golpe malo
	call 0c872h		;6922   ; toca lo que diga A y, si es musica, la apunta
	call derrota		;6925
	jp pierde_una_cualidad		;6928   ; al huir y al caer
derrota:
	xor a			;692b   ; los textos comunes
	call pon_los_textos		;692c
	ld bc,(0d0c1h)		;692f   ; que heroe es
	ld a,003h		;6933   ; cara de vencido
	call pinta_la_cara		;6935
	ld a,03eh		;6938   ; texto 3E: [héroe] cae sin haber cumplido su sueño.
	call dice		;693a   ; escribe en el cuadro el texto A de la lista de A800
	ld hl,0d0e2h		;693d   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	res 1,(hl)		;6940   ; bits 0 y 1: ni retenido ni enfermo
	res 0,(hl)		;6942   ; aviso 0: retenido
	ld a,0c4h		;6944   ; sesenta cuadros
	call 0c839h		;6946   ; espera: A vale 256 menos los cuadros
	ld hl,(0d0e8h)		;6949   ; donde esta la ultima ciudad
	ld (0d0d9h),hl		;694c   ; en que casilla esta
	ld a,(0d0eah)		;694f   ; por donde llego a ella
	ld (0d0dbh),a		;6952   ; hacia donde va
	ld a,(0d0dch)		;6955   ; los hombres que puede llevar
	ld (0d0c2h),a		;6958   ; sus hombres
	ld a,(0d0ddh)		;695b   ; todos los hombres
	ld (0d0c3h),a		;695e   ; sus MP
	ret			;6961

; ----------------------------------------------------------------------
; DATOS como_va_el_combate_0_jefe_1: Como va el combate: 0 jefe, 1 sin DF, 2
;   perdido, 3 solo mirar, 6 el ultimo, 7 en combate
;   0x6962..0x6963  (1 bytes)
DATA_como_va_el_combate_0_jefe_1:
	defb 000h	; 6962

; ----------------------------------------------------------------------
; DATOS lo_que_quiere_hacer_el_ordenador: Lo que quiere hacer el ordenador
;   0x6963..0x6964  (1 bytes)
DATA_lo_que_quiere_hacer_el_ordenador:
	defb 000h	; 6963

; ----------------------------------------------------------------------
; DATOS a_quien_le_toca_pegar_0_el: A quien le toca pegar: 0 el jugador
;   0x6964..0x6965  (1 bytes)
DATA_a_quien_le_toca_pegar_0_el:
	defb 000h	; 6964

; ----------------------------------------------------------------------
; DATOS la_df_que_tenia: La DF que tenia
;   0x6965..0x6966  (1 bytes)
DATA_la_df_que_tenia:
	defb 000h	; 6965

; ----------------------------------------------------------------------
; DATOS que_hace_cada_orden_del_combate: Que hace cada orden del combate
;   0x6966..0x696e  (8 bytes)
DATA_que_hace_cada_orden_del_combate:
	defb 020h,059h,07bh,05ah,0aeh,060h,07bh,05ch	; 6966   Y{Z.`{\

; ----------------------------------------------------------------------
; DATOS la_tactica_elegida: La tactica elegida
;   0x696e..0x696f  (1 bytes)
DATA_la_tactica_elegida:
	defb 000h	; 696e

; ----------------------------------------------------------------------
; DATOS los_mp_que_cuesta_cada_tactica: Los MP que cuesta cada tactica
;   0x696f..0x6976  (7 bytes)
DATA_los_mp_que_cuesta_cada_tactica:
	defb 008h,00dh,014h,023h,028h,032h,00ch	; 696f

; ----------------------------------------------------------------------
; DATOS los_dados_que_tira_cada_tactica: Los dados que tira cada tactica
;   0x6976..0x697d  (7 bytes)
DATA_los_dados_que_tira_cada_tactica:
	defb 001h,002h,003h,004h,000h,005h,001h	; 6976

; ----------------------------------------------------------------------
; DATOS la_tactica_del_mapa_elegida: La tactica del mapa elegida
;   0x697d..0x697e  (1 bytes)
DATA_la_tactica_del_mapa_elegida:
	defb 000h	; 697d

; ----------------------------------------------------------------------
; DATOS los_mp_de_las_dos_tacticas_del: Los MP de las dos tacticas del mapa
;   0x697e..0x6980  (2 bytes)
DATA_los_mp_de_las_dos_tacticas_del:
	defb 00fh,028h	; 697e

; ----------------------------------------------------------------------
; DATOS las_dos_tacticas_del_mapa: Las dos tacticas del mapa
;   0x6980..0x698c  (12 bytes)
DATA_las_dos_tacticas_del_mapa:
	defb 024h,09ch,08dh,098h,0e1h,0eeh,093h,020h,020h,020h,020h,020h	; 6980  $......     

; ----------------------------------------------------------------------
; DATOS tactica_de_los_siete_astros: «Tactica de los Siete Astros»
;   0x698c..0x6995  (9 bytes)
DATA_tactica_de_los_siete_astros:
	defb 09ch,0e1h,09eh,092h,0e8h,0fdh,0eeh,093h,0ffh	; 698c  .........

; ----------------------------------------------------------------------
; DATOS tactica_del_atajo: «Tactica del Atajo»
;   0x6995..0x699c  (7 bytes)
DATA_tactica_del_atajo:
	defb 09ch,08dh,098h,0e1h,0eeh,093h,0ffh	; 6995

; ----------------------------------------------------------------------
; DATOS que_enemigo_es: Que enemigo es
;   0x699c..0x699d  (1 bytes)
DATA_que_enemigo_es:
	defb 000h	; 699c

; ----------------------------------------------------------------------
; DATOS la_df_que_queda_por_quitar: La DF que queda por quitar
;   0x699d..0x699e  (1 bytes)
DATA_la_df_que_queda_por_quitar:
	defb 000h	; 699d

; ----------------------------------------------------------------------
; DATOS los_hombres_que_ha_quitado: Los hombres que ha quitado
;   0x699e..0x699f  (1 bytes)
DATA_los_hombres_que_ha_quitado:
	defb 000h	; 699e

; ----------------------------------------------------------------------
; DATOS hp: «HP:»
;   0x699f..0x69a3  (4 bytes)
DATA_hp:
	defb 048h,050h,03ah,0ffh	; 699f

; ----------------------------------------------------------------------
; DATOS mp: «MP:»
;   0x69a3..0x69a7  (4 bytes)
DATA_mp:
	defb 04dh,050h,03ah,0ffh	; 69a3

; ----------------------------------------------------------------------
; DATOS nd_n: «nD+n =»
;   0x69a7..0x69aa  (3 bytes)
DATA_nd_n:
	defb 020h,044h,02bh	; 69a7

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos_en_letras: Los puntos fijos, en letras
;   0x69aa..0x69ad  (3 bytes)
DATA_los_puntos_fijos_en_letras:
	defb 020h,03dh,0ffh	; 69aa

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos: Los puntos fijos
;   0x69ad..0x69ae  (1 bytes)
DATA_los_puntos_fijos:
	defb 000h	; 69ad

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha: La orden que pinta la flecha
;   0x69ae..0x69b2  (4 bytes)
DATA_la_orden_que_pinta_la_flecha:
	defb 020h,000h,0c0h,000h	; 69ae

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_flecha: La columna de la flecha
;   0x69b2..0x69b4  (2 bytes)
DATA_la_columna_de_la_flecha:
	defb 000h,000h	; 69b2

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_flecha: La linea de la flecha
;   0x69b4..0x69bc  (8 bytes)
DATA_la_linea_de_la_flecha:
	defb 000h,000h,008h,000h,008h,000h,000h,000h	; 69b4  ........

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra: Si se pinta o se borra
;   0x69bc..0x69bd  (1 bytes)
DATA_si_se_pinta_o_se_borra:
	defb 0d0h	; 69bc

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_la_ventana_de: La orden que borra la ventana de la
;   derecha
;   0x69bd..0x69cc  (15 bytes)
DATA_la_orden_que_borra_la_ventana_de:
	defb 000h,000h,000h,000h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0c0h	; 69bd  ........8.p....

; ----------------------------------------------------------------------
; DATOS la_opcion_senalada: La opcion senalada
;   0x69cc..0x69cd  (1 bytes)
DATA_la_opcion_senalada:
	defb 000h	; 69cc

; ----------------------------------------------------------------------
; DATOS 1_se_ha_dejado_el_menu: 1: se ha dejado el menu
;   0x69cd..0x69ce  (1 bytes)
DATA_69CD:
	defb 000h	; 69cd

; ----------------------------------------------------------------------
; DATOS el_objeto_que_se_usa: El objeto que se usa
;   0x69ce..0x69cf  (1 bytes)
DATA_el_objeto_que_se_usa:
	defb 000h	; 69ce

; ----------------------------------------------------------------------
; DATOS las_opciones_del_menu: Las opciones del menu
;   0x69cf..0x69d1  (2 bytes)
DATA_las_opciones_del_menu:
	defb 000h,000h	; 69cf

; ----------------------------------------------------------------------
; DATOS donde_va_la_flecha_en_cada_opcion: Donde va la flecha en cada opcion
;   0x69d1..0x69d3  (2 bytes)
DATA_donde_va_la_flecha_en_cada_opcion:
	defb 000h,000h	; 69d1

; ----------------------------------------------------------------------
; DATOS menu_del_combate: Menu del combate
;   0x69d3..0x69dd  (10 bytes)
DATA_menu_del_combate:
	defb 002h,003h,048h,080h,080h,080h,048h,090h,080h,090h	; 69d3  ..H...H...

; ----------------------------------------------------------------------
; DATOS menu_de_las_tacticas: Menu de las tacticas
;   0x69dd..0x69de  (1 bytes)
DATA_menu_de_las_tacticas:
	defb 002h	; 69dd

; ----------------------------------------------------------------------
; DATOS cuantas_tacticas: Cuantas tacticas
;   0x69de..0x69ed  (15 bytes)
DATA_cuantas_tacticas:
	defb 006h,048h,080h,0a0h,080h,048h,088h,0a0h,088h,048h,090h,0a0h,090h,048h,098h	; 69de  .H...H...H...H.

; ----------------------------------------------------------------------
; DATOS menu_de_los_objetos: Menu de los objetos
;   0x69ed..0x69ff  (18 bytes)
DATA_menu_de_los_objetos:
	defb 004h,007h,008h,080h,018h,080h,028h,080h,038h,080h,008h,090h,018h,090h,028h,090h	; 69ed  ......(.8.....(.
	defb 038h,090h	; 69fd

; ----------------------------------------------------------------------
; DATOS menu_de_los_generales: Menu de los generales
;   0x69ff..0x6a00  (1 bytes)
DATA_menu_de_los_generales:
	defb 001h	; 69ff

; ----------------------------------------------------------------------
; DATOS cuantos_generales: Cuantos generales
;   0x6a00..0x6a0b  (11 bytes)
DATA_cuantos_generales:
	defb 004h,050h,050h,050h,058h,050h,060h,050h,068h,050h,070h	; 6a00  .PPPXP`PhPp

; ----------------------------------------------------------------------
; DATOS menu_de_ordenes: Menu de ordenes
;   0x6a0b..0x6a15  (10 bytes)
DATA_menu_de_ordenes:
	defb 002h,003h,048h,080h,078h,080h,048h,090h,078h,090h	; 6a0b  ..H.x.H.x.

; ----------------------------------------------------------------------
; DATOS los_hombres_del_enemigo: Los hombres del enemigo
;   0x6a15..0x6a16  (1 bytes)
DATA_los_hombres_del_enemigo:
	defb 000h	; 6a15

; ----------------------------------------------------------------------
; DATOS su_ataque_dados_y_puntos: Su ataque: dados y puntos
;   0x6a16..0x6a17  (1 bytes)
DATA_su_ataque_dados_y_puntos:
	defb 000h	; 6a16

; ----------------------------------------------------------------------
; DATOS los_dados_de_su_hechizo: Los dados de su hechizo
;   0x6a17..0x6a18  (1 bytes)
DATA_los_dados_de_su_hechizo:
	defb 000h	; 6a17

; ----------------------------------------------------------------------
; DATOS su_df: Su DF
;   0x6a18..0x6a19  (1 bytes)
DATA_su_df:
	defb 000h	; 6a18

; ----------------------------------------------------------------------
; DATOS el_dinero_que_da: El dinero que da
;   0x6a19..0x6a1b  (2 bytes)
DATA_el_dinero_que_da:
	defb 000h,000h	; 6a19

; ----------------------------------------------------------------------
; DATOS cada_cuanto_usa_el_hechizo: Cada cuanto usa el hechizo
;   0x6a1b..0x6a1c  (1 bytes)
DATA_cada_cuanto_usa_el_hechizo:
	defb 000h	; 6a1b

; ----------------------------------------------------------------------
; DATOS aparece_n1: «Aparece n1»
;   0x6a1c..0x6a28  (12 bytes)
DATA_aparece_n1:
	defb 06eh,031h,096h,0deh,020h,091h,0f7h,0fch,0fah,0e0h,021h,0ffh	; 6a1c  n1.. .....!.

; ----------------------------------------------------------------------
; DATOS el_dibujo_de_cada_enemigo_lamina_y: El dibujo de cada enemigo: lamina
;   y sitio
;   0x6a28..0x6a4a  (34 bytes)
DATA_el_dibujo_de_cada_enemigo_lamina_y:
	defb 071h,074h,061h,066h,060h,062h,067h,063h,070h,065h,054h,053h,050h,055h,064h,051h	; 6a28  qtaf`bgcpeTSPUdQ
	defb 056h,057h,072h,052h,080h,081h,082h,083h,090h,091h,092h,093h,0a0h,0a1h,0a2h,0a3h	; 6a38  VWrR............
	defb 0a4h,073h	; 6a48

; ======================================================================
; CODIGO 0x6a4a..0x6b63  (281 bytes)
; ======================================================================


mueve_los_dados:
	ld a,001h		;6a4a
	ld (06b6dh),a		;6a4c   ; 1: aun no ha sonado
	ld hl,0d200h		;6a4f   ; las fichas de los dados o de las estrellas
	ld a,006h		;6a52   ; las seis fichas
	ld (06beeh),a		;6a54   ; cuantos quedan
L_6A57:
	bit 0,(hl)		;6a57   ; bit 0: rueda
	jr z,L_6A6D		;6a59
	call mueve_un_dado		;6a5b
	ld hl,0d260h		;6a5e   ; el dado que se mueve
	ld de,(06b6bh)		;6a61   ; la ficha del dado que toca
	ld bc,00010h		;6a65   ; dieciseis bytes de ficha
	ldir		;6a68   ; 16 bytes
	ld hl,(06b6bh)		;6a6a   ; la ficha del dado que toca
L_6A6D:
	ld de,00010h		;6a6d   ; la ficha siguiente
	add hl,de			;6a70
	ex de,hl			;6a71
	ld hl,06beeh		;6a72   ; cuantos quedan
	dec (hl)			;6a75
	ex de,hl			;6a76
	jr nz,L_6A57		;6a77
	ld a,001h		;6a79
	ld (06c02h),a		;6a7b   ; 1: hay dados que pintar
	ret			;6a7e
mueve_un_dado:
	ld (06b6bh),hl		;6a7f   ; la ficha del dado que toca
	ld de,0d260h		;6a82   ; el dado que se mueve
	ld bc,00010h		;6a85
	ldir		;6a88   ; 16 bytes
	call anda_de_lado		;6a8a
	call cae		;6a8d
	call cambia_de_cara		;6a90
	ld hl,0d266h		;6a93   ; su velocidad de lado
	ld a,(hl)			;6a96   ; sigue moviendose?
	inc hl			;6a97
	or (hl)			;6a98
	ld c,a			;6a99
	inc hl			;6a9a
	ld a,(hl)			;6a9b
	inc hl			;6a9c
	or (hl)			;6a9d
	or c			;6a9e
	jr nz,mira_el_suelo		;6a9f
	ld a,002h		;6aa1   ; 2: parado
	ld (0d260h),a		;6aa3   ; el dado que se mueve
	call 0c84eh		;6aa6   ; un numero al azar de 0 a 255, en A
	and 07fh		;6aa9
L_6AAB:
	sub 00ch		;6aab   ; una de las doce caras
	jr nc,L_6AAB		;6aad
	add a,00ch		;6aaf
	ld (0d261h),a		;6ab1   ; la cara del dado
	ld hl,06b6dh		;6ab4   ; 1: aun no ha sonado
	dec (hl)			;6ab7
	ret nz			;6ab8
	ld (hl),001h		;6ab9
	ld a,01ah		;6abb   ; ruido del dado que bota
	jp 0c872h		;6abd   ; toca lo que diga A y, si es musica, la apunta
mira_el_suelo:
	ld a,(0d26ch)		;6ac0   ; cuantos botes lleva
	bit 1,a		;6ac3
	ret nz			;6ac5
	ld a,(0d269h)		;6ac6   ; si cae o sube
	bit 7,a		;6ac9
	ret nz			;6acb
	ld a,(0d265h)		;6acc   ; su linea, el byte alto
	ld hl,0d26ah		;6acf   ; si aun no toca el suelo
	cp (hl)			;6ad2
	ret c			;6ad3
	ld a,01ah		;6ad4   ; ruido del rebote
	call 0c872h		;6ad6   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d26ch)		;6ad9   ; cuantos botes lleva
	bit 0,a		;6adc
	jr nz,ya_no_bota		;6ade
	ld a,(0d26ah)		;6ae0   ; la linea del suelo
	sub 020h		;6ae3
	ld (0d26ah),a		;6ae5   ; la linea del suelo
	call 0c84eh		;6ae8   ; un numero al azar de 0 a 255, en A
	and 003h		;6aeb
	ld de,06b63h		;6aed   ; con que fuerza, al azar
	call 0c866h		;6af0   ; HL = la entrada A de la lista de direcciones DE
	ld (0d268h),hl		;6af3   ; su velocidad hacia abajo
	ld a,001h		;6af6
	ld (0d26ch),a		;6af8   ; cuantos botes lleva
	ret			;6afb
ya_no_bota:
	ld a,002h		;6afc
	ld (0d26ch),a		;6afe   ; cuantos botes lleva
	ld hl,0fee0h		;6b01
	ld (0d268h),hl		;6b04   ; su velocidad hacia abajo
	ret			;6b07
cambia_el_signo:		; Nadie la llama
	dec hl			;6b08   ; uno menos
	ld a,l			;6b09
	cpl			;6b0a   ; y del reves, los dos bytes
	ld l,a			;6b0b
	ld a,h			;6b0c
	cpl			;6b0d
	ld h,a			;6b0e
	ret			;6b0f
anda_de_lado:
	ld de,(0d266h)		;6b10   ; su velocidad de lado
	ld a,e			;6b14
	or d			;6b15
	ret z			;6b16
	ld hl,(0d262h)		;6b17   ; la columna, mas la velocidad
	add hl,de			;6b1a
	ld (0d262h),hl		;6b1b   ; la columna del dado
	ld a,(0d26ch)		;6b1e   ; cuantos botes lleva
	bit 1,a		;6b21
	ret z			;6b23
	ex de,hl			;6b24
	ld de,00020h		;6b25   ; pierde fuerza
	add hl,de			;6b28
	jr c,L_6B2F		;6b29
L_6B2B:
	ld (0d266h),hl		;6b2b   ; su velocidad de lado
	ret			;6b2e
L_6B2F:
	ld hl,00000h		;6b2f
	jr L_6B2B		;6b32
cae:
	ld de,(0d268h)		;6b34   ; su velocidad hacia abajo
	ld a,e			;6b38
	or d			;6b39
	ret z			;6b3a
	ld hl,(0d264h)		;6b3b   ; la columna, mas la velocidad
	add hl,de			;6b3e
	ld (0d264h),hl		;6b3f   ; la linea del dado
	ex de,hl			;6b42
	ld de,0002fh		;6b43   ; la gravedad
	ld a,(0d26ch)		;6b46   ; cuantos botes lleva
	bit 1,a		;6b49
	jr nz,L_6B52		;6b4b
	add hl,de			;6b4d   ; cada vez cae mas deprisa
L_6B4E:
	ld (0d268h),hl		;6b4e   ; su velocidad hacia abajo
	ret			;6b51
L_6B52:
	add hl,de			;6b52
	jr nc,L_6B4E		;6b53
	ld hl,00000h		;6b55
	jr L_6B4E		;6b58
cambia_de_cara:
	call 0c84eh		;6b5a   ; un numero al azar de 0 a 255, en A
	and 00fh		;6b5d
	ld (0d261h),a		;6b5f   ; la cara del dado
	ret			;6b62

; ----------------------------------------------------------------------
; DATOS la_fuerza_del_rebote: La fuerza del rebote
;   0x6b63..0x6b6b  (8 bytes)
DATA_la_fuerza_del_rebote:
	defb 080h,0fch,040h,0fch,000h,0fch,0c0h,0fbh	; 6b63  ..@.....

; ----------------------------------------------------------------------
; DATOS la_ficha_del_dado_que_toca: La ficha del dado que toca
;   0x6b6b..0x6b6d  (2 bytes)
DATA_la_ficha_del_dado_que_toca:
	defb 000h,000h	; 6b6b

; ----------------------------------------------------------------------
; DATOS 1_aun_no_ha_sonado: 1: aun no ha sonado
;   0x6b6d..0x6b6e  (1 bytes)
DATA_6B6D:
	defb 001h	; 6b6d

; ======================================================================
; CODIGO 0x6b6e..0x6bee  (128 bytes)
; ======================================================================


pinta_los_dados:		; La llama la interrupcion
	xor a			;6b6e
	ld (06c02h),a		;6b6f   ; 1: hay dados que pintar
	ld ix,0d200h		;6b72   ; las fichas de los dados o de las estrellas
	ld a,006h		;6b76
	ld hl,07285h		;6b78   ; 1: son estrellas y no dados
	bit 0,(hl)		;6b7b
	jr z,L_6B81		;6b7d
	ld a,010h		;6b7f
L_6B81:
	ld (06beeh),a		;6b81   ; seis dados
	ld a,004h		;6b84
	ld (0cf38h),a		;6b86   ; que mitad de la VRAM
	ld hl,0fa00h		;6b89   ; la tabla de sprites
	call 0c827h		;6b8c   ; la tabla de sprites
mira_si_se_ve:
	ld a,(ix+000h)		;6b8f   ; 0 no hay, 1 en marcha, 2 parado
	or a			;6b92
	jr nz,pinta_un_dado		;6b93   ; hay algo que pintar
L_6B95:
	ld de,00010h		;6b95   ; la ficha siguiente
	add ix,de		;6b98
	ld hl,06beeh		;6b9a   ; cuantos quedan
	dec (hl)			;6b9d
	jr nz,mira_si_se_ve		;6b9e
	ld a,0d8h		;6ba0   ; D8: de aqui en adelante, nada
	di			;6ba2
	out (c),a		;6ba3
	ei			;6ba5
	ret			;6ba6
pinta_un_dado:
	ld a,(ix+001h)		;6ba7   ; que dibujo ensena
	ld e,a			;6baa
	ld d,000h		;6bab
	ld hl,06bf0h		;6bad   ; que dibujo lleva cada cara
	add hl,de			;6bb0
	ld e,(hl)			;6bb1
	ld a,(ix+005h)		;6bb2   ; la linea
	sub 008h		;6bb5
el_salto_de_los_creditos:		; En los creditos las estrellas se corrigen con lo que ha subido la pantalla
	ld hl,0728ah		;6bb7   ; lo mismo, el byte alto
	add a,(hl)			;6bba
	cp 0d8h		;6bbb
	jr nz,L_6BC0		;6bbd   ; D8 acabaria la lista de sprites: se queda en D7
	dec a			;6bbf
L_6BC0:
	ld l,a			;6bc0
	di			;6bc1   ; la linea, en la lista de sprites
	out (c),a		;6bc2
	ld a,(ix+003h)		;6bc4   ; la columna
	sub 008h		;6bc7
	ld h,a			;6bc9
	out (c),a		;6bca
	ld a,e			;6bcc
	add a,a			;6bcd   ; cuatro dibujos por sprite
	add a,a			;6bce
	ld e,a			;6bcf   ; cuatro dibujos por sprite
	out (c),a		;6bd0   ; y el color, aparte
	xor a			;6bd2   ; el color va aparte
	out (c),a		;6bd3
	ld a,(07285h)		;6bd5   ; 1: son estrellas y no dados
	or a			;6bd8
	jp nz,L_6B95		;6bd9   ; las estrellas son de un solo sprite
	ld a,l			;6bdc
	out (c),a		;6bdd
	ld a,h			;6bdf
	out (c),a		;6be0
	ld a,e			;6be2
	add a,004h		;6be3   ; otro sprite encima, para los puntos
	out (c),a		;6be5
	xor a			;6be7
	out (c),a		;6be8
	ei			;6bea
	jp L_6B95		;6beb

; ----------------------------------------------------------------------
; DATOS cuantos_quedan: Cuantos quedan
;   0x6bee..0x6bef  (1 bytes)
DATA_cuantos_quedan:
	defb 000h	; 6bee

; ----------------------------------------------------------------------
; DATOS cuantos_lleva: Cuantos lleva
;   0x6bef..0x6bf0  (1 bytes)
DATA_cuantos_lleva:
	defb 000h	; 6bef

; ----------------------------------------------------------------------
; DATOS el_dibujo_de_cada_cara_del_dado: El dibujo de cada cara del dado
;   0x6bf0..0x6c02  (18 bytes)
DATA_el_dibujo_de_cada_cara_del_dado:
	defb 000h,002h,004h,006h,008h,00ah,00ch,00eh,010h,012h,014h,016h,018h,01ah,01ch,01eh	; 6bf0  ................
	defb 000h,001h	; 6c00

; ----------------------------------------------------------------------
; DATOS 1_hay_dados_que_pintar: 1: hay dados que pintar
;   0x6c02..0x6c03  (1 bytes)
DATA_6C02:
	defb 000h	; 6c02

; ======================================================================
; CODIGO 0x6c03..0x6e44  (577 bytes)
; ======================================================================


final:		; Dibujo, estrellas y texto; si gana una persona, ademas, el dibujo se pone sepia, se deshace y pasan los creditos
	ld hl,07349h		;6c03   ; los colores de la partida
	call 0c82dh		;6c06   ; baja los colores de HL hasta el negro
	call 00f87h		;6c09   ; los chips que ha encontrado
	ld hl,07401h		;6c0c   ; los dibujos de las estrellas, para los sprites
	ld de,0f000h		;6c0f
	ld bc,00040h		;6c12
	call 0c815h		;6c15   ; igual, a la segunda mitad (10000 en adelante)
	ld de,07441h		;6c18   ; y sus colores
	ld b,004h		;6c1b
	call colores_de_las_estrellas		;6c1d   ; prepara los colores de los sprites
	ld hl,0729ch		;6c20   ; la orden que coloca el dibujo del final, y la que lo borra a cuadritos
	call 0c806h		;6c23   ; da al VDP la orden de 15 bytes de HL
	ld hl,00008h		;6c26   ; el dibujo, en su sitio
	ld (072a4h),hl		;6c29   ; el ancho
	ld (072a6h),hl		;6c2c   ; el alto
	ld a,(0d0c1h)		;6c2f   ; que heroe es
	ld de,072d1h		;6c32   ; el dibujo del final de cada heroe
	call 0c866h		;6c35   ; HL = la entrada A de la lista de direcciones DE
	ld a,l			;6c38
	ld c,h			;6c39
	ld b,001h		;6c3a
	call pon_la_escena		;6c3c
	ld a,001h		;6c3f
	ld (0cf55h),a		;6c41   ; 1: sin animaciones (F2)
	call 0c85ah		;6c44   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,00342h		;6c47   ; los creditos: sectores 342 y 343 del disco
	ld b,002h		;6c4a   ; 2 sectores
	call 0c80ch		;6c4c   ; B sectores desde el HL, a 8000
	ld hl,0728dh		;6c4f   ; borra las dos paginas del texto
	call 0c806h		;6c52   ; da al VDP la orden de 15 bytes de HL
	ld a,002h		;6c55
	ld (07294h),a		;6c57   ; que pagina
	ld hl,0728dh		;6c5a   ; colores, poco a poco
	call 0c806h		;6c5d   ; da al VDP la orden de 15 bytes de HL
	ld a,001h		;6c60   ; dieciseis sprites en vez de seis
	ld (07285h),a		;6c62   ; 1: son estrellas y no dados
	call prepara_las_estrellas		;6c65
	ld a,(0d0c1h)		;6c68   ; el texto 27 (hex.) y siguientes
	add a,027h		;6c6b
	ld de,(0a800h)		;6c6d   ; los textos: primero, la lista
	call 0c866h		;6c71   ; HL = la entrada A de la lista de direcciones DE
	call escribe_el_final		;6c74
	ld a,(0d0c1h)		;6c77   ; que heroe es
	ld e,a			;6c7a
	ld hl,072cch		;6c7b   ; hasta donde sube cada texto
	call byte_de_la_tabla		;6c7e
	ld (072cbh),a		;6c81   ; hasta donde sube este texto
	ld bc,(00007h)		;6c84   ; puerto de escritura del VDP
	inc c			;6c88
	di			;6c89
	ld a,080h		;6c8a   ; registro 0: modo de pantalla
	out (c),a		;6c8c
	ld a,093h		;6c8e   ; registro 19: en que linea salta el aviso
	out (c),a		;6c90
	ei			;6c92
	call 0c86ch		;6c93   ; con acarreo si el que juega ahora lo lleva el ordenador
	ld a,00dh		;6c96   ; el final malo, si ha ganado el ordenador
	jr nc,L_6C9F		;6c98
	ld a,00ch		;6c9a   ; si ha ganado el ordenador, no hay creditos
	ld (072d0h),a		;6c9c   ; si no es 0, ha ganado el ordenador
L_6C9F:
	call 0c872h		;6c9f   ; toca lo que diga A y, si es musica, la apunta
	ld a,001h		;6ca2   ; que la interrupcion parta la pantalla
	ld (07286h),a		;6ca4   ; 1: la interrupcion parte la pantalla
	ld hl,07349h		;6ca7   ; los colores de la partida
	call prepara_el_fundido		;6caa   ; los colores, poco a poco
bucle_del_final:
	call espera_un_cuadro		;6cad   ; un cuadro
	call mueve_las_estrellas		;6cb0   ; las estrellas
	ld a,(0cf4fh)		;6cb3   ; cambios que faltan del fundido
	or a			;6cb6   ; el fundido
	call nz,fundido_de_fondo		;6cb7   ; un paso del fundido, sin parar lo demas
	ld a,(07286h)		;6cba   ; 0: los creditos ya han empezado
	or a			;6cbd
	jp z,borra_un_cuadrito		;6cbe   ; el dibujo se va a trozos de 8 por 8, en el orden de una lista
	ld hl,(07287h)		;6cc1   ; por donde sube el texto
	ld a,h			;6cc4
	ld hl,072cbh		;6cc5   ; hasta donde sube este texto
	cp (hl)			;6cc8   ; el texto ya ha llegado arriba
	jr z,texto_quieto		;6cc9
	ld hl,(07287h)		;6ccb   ; por donde sube el texto
	ld de,0001ch		;6cce   ; 28 (dec.): un punto cada nueve cuadros
	add hl,de			;6cd1
	ld (07287h),hl		;6cd2   ; por donde sube el texto
	ld a,(072cbh)		;6cd5   ; hasta donde sube este texto
	cp h			;6cd8
	jp nz,bucle_del_final		;6cd9
	ld a,00ch		;6cdc   ; mas despacio
	ld (070e3h),a		;6cde   ; cada cuantos cuadros cambia
	ld hl,07379h		;6ce1   ; el dibujo se queda en sepia
	call prepara_el_fundido		;6ce4
	jp bucle_del_final		;6ce7
texto_quieto:
	ld a,(072d0h)		;6cea   ; el ordenador se queda aqui para siempre
	or a			;6ced
	jp nz,bucle_del_final		;6cee
	ld hl,(06e57h)		;6cf1   ; 480 cuadros de espera
	ld a,l			;6cf4
	or h			;6cf5
	jr z,quita_el_texto		;6cf6
	dec hl			;6cf8
	ld (06e57h),hl		;6cf9   ; cuadros de espera con el texto quieto
	jp bucle_del_final		;6cfc
quita_el_texto:		; Sube el aviso de linea hasta que no queda texto
	ld hl,06e59h		;6cff   ; la linea donde se corta la pantalla
	ld a,(hl)			;6d02
	cp 0bch		;6d03   ; BC: ya no queda sitio
	jr z,empieza_a_borrar_el_dibujo		;6d05
	add a,001h		;6d07
	ld (hl),a			;6d09
	ld bc,(00007h)		;6d0a   ; puerto de escritura del VDP
	inc c			;6d0e
	di			;6d0f
	ld a,(hl)			;6d10
	out (c),a		;6d11
	ld a,093h		;6d13   ; registro 19: en que linea salta el aviso
	out (c),a		;6d15
	ei			;6d17
	jp bucle_del_final		;6d18
empieza_a_borrar_el_dibujo:
	ld bc,(00007h)		;6d1b   ; puerto de escritura del VDP
	inc c			;6d1f
	ld a,(0f3dfh)		;6d20   ; copia del registro 0 del VDP
	and 0efh		;6d23
	di			;6d25
	out (c),a		;6d26
	ld a,080h		;6d28   ; registro 0: modo de pantalla
	out (c),a		;6d2a
	ei			;6d2c
	xor a			;6d2d
	ld (07286h),a		;6d2e   ; 1: la interrupcion parte la pantalla
	ld a,002h		;6d31
	ld (06e5ah),a		;6d33   ; cuadros hasta el cuadrito siguiente
	jp bucle_del_final		;6d36
borra_un_cuadrito:		; El dibujo se va a trozos de 8 por 8, en el orden de una lista
	ld hl,06e5ah		;6d39   ; cuadros hasta el cuadrito siguiente
	dec (hl)			;6d3c
	jp nz,bucle_del_final		;6d3d
	ld (hl),002h		;6d40   ; uno cada dos cuadros
	ld hl,(071bdh)		;6d42   ; por donde va la lista
	ld a,(hl)			;6d45
	cp 0ffh		;6d46   ; FF: no queda ninguno
	jp z,creditos		;6d48
	inc hl			;6d4b
	ld (071bdh),hl		;6d4c   ; por donde va el orden de los cuadritos
	ld c,a			;6d4f
	and 0f0h		;6d50   ; los cuatro bits de arriba: la linea
	srl a		;6d52
	add a,048h		;6d54
	ld (072a0h),a		;6d56   ; el dibujo empieza en la 48 (hex.)
	ld a,c			;6d59
	and 00fh		;6d5a   ; los de abajo: la columna
	rlca			;6d5c
	rlca			;6d5d
	rlca			;6d5e
	add a,008h		;6d5f
	ld (072a2h),a		;6d61   ; la columna
	ld hl,0729ch		;6d64   ; la orden que coloca el dibujo del final, y la que lo borra a cuadritos
	call 0c806h		;6d67   ; da al VDP la orden de 15 bytes de HL
	jp bucle_del_final		;6d6a
creditos:
	ld a,05fh		;6d6d   ; por donde sube la pantalla
	ld (0728ch),a		;6d6f   ; la primera
	ld a,004h		;6d72   ; cada cuatro cuadros, un paso del fundido
	ld (070e3h),a		;6d74   ; cada cuantos cuadros cambia
	ld hl,07349h		;6d77   ; los colores de la partida
	call prepara_el_fundido		;6d7a   ; los colores, poco a poco
sube_los_creditos:
	call espera_un_cuadro		;6d7d
	call mueve_las_estrellas		;6d80   ; las estrellas
	ld a,(0cf4fh)		;6d83   ; cambios que faltan del fundido
	or a			;6d86   ; el fundido, si queda
	call nz,fundido_de_fondo		;6d87   ; solo si queda fundido por hacer
	call escribe_los_creditos		;6d8a   ; lo que toque escribir de la linea siguiente
	ld hl,(06e44h)		;6d8d   ; por donde van los creditos
	ld a,(hl)			;6d90   ; FF: ya no quedan; la pantalla se para
	cp 0ffh		;6d91
	jr z,sube_los_creditos		;6d93
	ld hl,(07289h)		;6d95   ; lo que ha subido la pantalla en los creditos
	ld de,00020h		;6d98   ; 32 (dec.): un punto cada ocho cuadros
	add hl,de			;6d9b
	ld (07289h),hl		;6d9c   ; lo que ha subido la pantalla en los creditos
	jp sube_los_creditos		;6d9f
escribe_los_creditos:		; Cuatro letras cada vez, en la linea que aun no se ve
	ld hl,(0728ah)		;6da2   ; lo mismo, el byte alto
	ld a,(0728bh)		;6da5   ; la ultima linea escrita
	cp l			;6da8
	ret z			;6da9   ; solo si la pantalla ha subido un punto
	ld a,l			;6daa
	ld (0728bh),a		;6dab   ; la ultima linea escrita
	ld a,004h		;6dae   ; cuatro letras
	ld (06e56h),a		;6db0   ; las letras que faltan esta vez
siguiente_letra:
	ld hl,06e55h		;6db3   ; 1: el resto de la linea va en blanco
	bit 0,(hl)		;6db6   ; el resto de la linea, en blanco
	jr nz,blancos_hasta_el_borde		;6db8
	ld hl,(06e44h)		;6dba   ; por donde van los creditos
	ld a,(hl)			;6dbd
	cp 0ffh		;6dbe
	ret z			;6dc0
	inc hl			;6dc1
	ld (06e44h),hl		;6dc2   ; por donde van los creditos
	cp 063h		;6dc5   ; 63 (c): fin de linea
	jr z,blancos_hasta_el_borde		;6dc7
	cp 040h		;6dc9   ; 40 (@): tambien
	jr z,blancos_hasta_el_borde		;6dcb
	sub 020h		;6dcd
	cp 060h		;6dcf
	jr c,L_6DD5		;6dd1
	sub 020h		;6dd3   ; las japonesas, 20 mas abajo
L_6DD5:
	ld c,a			;6dd5
	and 01fh		;6dd6
	rlca			;6dd8
	rlca			;6dd9
	rlca			;6dda
	ld (06e46h),a		;6ddb   ; la orden que pinta una letra de los creditos
	ld a,c			;6dde
	and 0e0h		;6ddf   ; y la fila
	rrca			;6de1
	rrca			;6de2
	add a,0c0h		;6de3
	ld (06e48h),a		;6de5   ; su linea en la lamina
	ld a,0d0h		;6de8
	call pon_la_letra		;6dea
	ld a,(06e56h)		;6ded   ; las letras que faltan esta vez
	or a			;6df0
	ret z			;6df1
	jr siguiente_letra		;6df2
blancos_hasta_el_borde:
	ld hl,06e55h		;6df4   ; 1: el resto de la linea va en blanco
	set 0,(hl)		;6df7
	ld a,0c0h		;6df9
	call pon_la_letra		;6dfb
	ld a,(06e56h)		;6dfe   ; las letras que faltan esta vez
	or a			;6e01
	ret z			;6e02
	ld a,0c0h		;6e03
	call pon_la_letra		;6e05
	ld a,(06e56h)		;6e08   ; las letras que faltan esta vez
	or a			;6e0b
	ret z			;6e0c
	ld a,0c0h		;6e0d
	call pon_la_letra		;6e0f
	ld a,(06e56h)		;6e12   ; las letras que faltan esta vez
	or a			;6e15
	ret z			;6e16
	ld a,0c0h		;6e17
	call pon_la_letra		;6e19
	ret			;6e1c
pon_la_letra:
	ld (06e54h),a		;6e1d   ; letra o blanco
	ld hl,06e56h		;6e20   ; las letras que faltan esta vez
	dec (hl)			;6e23
	ld hl,06e46h		;6e24   ; la orden que pinta una letra de los creditos
	call 0c806h		;6e27   ; da al VDP la orden de 15 bytes de HL
	ld a,(06e4ah)		;6e2a   ; la columna donde va
	add a,008h		;6e2d   ; ocho puntos a la derecha
	ld (06e4ah),a		;6e2f   ; la columna donde va
	jr z,linea_siguiente		;6e32
	ret			;6e34
linea_siguiente:
	ld a,(06e4ch)		;6e35   ; la linea donde va
	add a,008h		;6e38   ; la columna, otra vez al principio
	ld (06e4ch),a		;6e3a   ; la linea donde va
	ld hl,06e55h		;6e3d   ; ya se sabe que la linea esta entera
	res 0,(hl)		;6e40
	pop hl			;6e42   ; no vuelve a donde se escribia
	ret			;6e43

; ----------------------------------------------------------------------
; DATOS por_donde_van_los_creditos: Por donde van los creditos
;   0x6e44..0x6e46  (2 bytes)
DATA_por_donde_van_los_creditos:
	defb 000h,080h	; 6e44

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_una_letra_de: La orden que pinta una letra de los
;   creditos
;   0x6e46..0x6e48  (2 bytes)
DATA_la_orden_que_pinta_una_letra_de:
	defb 000h,000h	; 6e46

; ----------------------------------------------------------------------
; DATOS su_linea_en_la_lamina: Su linea en la lamina
;   0x6e48..0x6e4a  (2 bytes)
DATA_su_linea_en_la_lamina:
	defb 000h,000h	; 6e48

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va: La columna donde va
;   0x6e4a..0x6e4c  (2 bytes)
DATA_la_columna_donde_va:
	defb 000h,000h	; 6e4a

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va: La linea donde va
;   0x6e4c..0x6e54  (8 bytes)
DATA_la_linea_donde_va:
	defb 0c8h,002h,008h,000h,008h,000h,000h,000h	; 6e4c  ........

; ----------------------------------------------------------------------
; DATOS letra_o_blanco: Letra o blanco
;   0x6e54..0x6e55  (1 bytes)
DATA_letra_o_blanco:
	defb 0d0h	; 6e54

; ----------------------------------------------------------------------
; DATOS 1_el_resto_de_la_linea_va: 1: el resto de la linea va en blanco
;   0x6e55..0x6e56  (1 bytes)
DATA_6E55:
	defb 000h	; 6e55

; ----------------------------------------------------------------------
; DATOS las_letras_que_faltan_esta_vez: Las letras que faltan esta vez
;   0x6e56..0x6e57  (1 bytes)
DATA_las_letras_que_faltan_esta_vez:
	defb 000h	; 6e56

; ----------------------------------------------------------------------
; DATOS cuadros_de_espera_con_el_texto_quieto: Cuadros de espera con el texto
;   quieto
;   0x6e57..0x6e59  (2 bytes)
DATA_cuadros_de_espera_con_el_texto_quieto:
	defb 0e0h,001h	; 6e57

; ----------------------------------------------------------------------
; DATOS la_linea_donde_se_corta_la_pantalla: La linea donde se corta la
;   pantalla
;   0x6e59..0x6e5a  (1 bytes)
DATA_la_linea_donde_se_corta_la_pantalla:
	defb 080h	; 6e59

; ----------------------------------------------------------------------
; DATOS cuadros_hasta_el_cuadrito_siguiente: Cuadros hasta el cuadrito
;   siguiente
;   0x6e5a..0x6e5b  (1 bytes)
DATA_cuadros_hasta_el_cuadrito_siguiente:
	defb 002h	; 6e5a

; ======================================================================
; CODIGO 0x6e5b..0x70e3  (648 bytes)
; ======================================================================


con_aviso_de_linea:		; Tampoco la llama nadie
	ld a,(0f3dfh)		;6e5b   ; copia del registro 0 del VDP
	and 0efh		;6e5e
	jr L_6E69		;6e60
sin_aviso_de_linea:
	ld a,(0f3dfh)		;6e62   ; copia del registro 0 del VDP
	or 010h		;6e65
	ld c,000h		;6e67
L_6E69:
	ld (0f3dfh),a		;6e69   ; copia del registro 0 del VDP
	ld e,080h		;6e6c
	di			;6e6e
	ld bc,(00007h)		;6e6f   ; puerto de escritura del VDP
	inc c			;6e73
	out (c),a		;6e74
	out (c),e		;6e76
	ei			;6e78
	ret			;6e79
escribe_el_final:		; Como la biblioteca, pero sin cuadro: a una pagina que no se ve
	ld (0cf7fh),hl		;6e7a   ; por donde va el texto
	xor a			;6e7d
	ld (0cf89h),a		;6e7e   ; la columna donde va
	inc a			;6e81   ; la segunda pagina
	ld (0cf8ch),a		;6e82   ; en que pagina
	ld a,0c8h		;6e85   ; empieza en la linea 200
	ld (0cf8bh),a		;6e87   ; la linea donde va
L_6E8A:
	ld hl,(0cf7fh)		;6e8a   ; por donde va el texto
	ld a,(hl)			;6e8d
	cp 0ffh		;6e8e
	ret z			;6e90
	ld b,a			;6e91
	inc hl			;6e92
	ld (0cf7fh),hl		;6e93   ; por donde va el texto
	cp 040h		;6e96   ; @: linea nueva
	jp z,linea_del_final		;6e98
	sub 020h		;6e9b
	cp 060h		;6e9d
	jr c,L_6EA3		;6e9f
	sub 020h		;6ea1   ; las japonesas, 20 mas abajo
L_6EA3:
	ld c,a			;6ea3
	and 01fh		;6ea4
	rlca			;6ea6
	rlca			;6ea7
	rlca			;6ea8
	ld (0cf85h),a		;6ea9   ; la orden que pinta una letra: su columna en la lamina
	ld a,c			;6eac
	and 0e0h		;6ead   ; y la fila
	rrca			;6eaf
	rrca			;6eb0
	add a,0c0h		;6eb1
	ld (0cf87h),a		;6eb3   ; su linea en la lamina
	ld a,b			;6eb6
	cp 0deh		;6eb7
	jr z,dakuten_del_final		;6eb9
	cp 0dfh		;6ebb
	jr nz,L_6ECF		;6ebd
dakuten_del_final:
	ld a,(0cf83h)		;6ebf   ; la columna de la letra anterior
	ld (0cf89h),a		;6ec2   ; la columna donde va
	ld a,(0cf84h)		;6ec5   ; la linea de la letra anterior
	ld (0cf8bh),a		;6ec8   ; la linea donde va
	ld a,098h		;6ecb
	jr L_6ED1		;6ecd
L_6ECF:
	ld a,0d0h		;6ecf
L_6ED1:
	ld (0cf93h),a		;6ed1   ; D0: copia por bytes; 98: sin tapar
	ld hl,0cf85h		;6ed4   ; la orden que pinta una letra: su columna en la lamina
	call 0c806h		;6ed7   ; da al VDP la orden de 15 bytes de HL
	ld a,(0cf8bh)		;6eda   ; la linea donde va
	ld (0cf84h),a		;6edd   ; la linea de la letra anterior
	ld a,(0cf89h)		;6ee0   ; la columna donde va
	ld (0cf83h),a		;6ee3   ; la columna de la letra anterior
	add a,008h		;6ee6
	ld (0cf89h),a		;6ee8   ; la columna donde va
	jp L_6E8A		;6eeb
linea_del_final:
	ld hl,0cf89h		;6eee   ; la columna donde va
	ld (hl),000h		;6ef1
	inc hl			;6ef3
	inc hl			;6ef4
	ld a,(hl)			;6ef5
	add a,007h		;6ef6
	ld (hl),a			;6ef8
	jp L_6E8A		;6ef9
mueve_las_estrellas:		; Las dieciseis salen del centro hacia fuera, cada vez mas deprisa
	ld ix,0d200h		;6efc   ; las fichas de los dados o de las estrellas
	ld a,010h		;6f00
	ld (06beeh),a		;6f02   ; cuantos quedan
mira_una_estrella:
	ld a,(ix+000h)		;6f05   ; 0 no hay, 1 en marcha, 2 parado
	or a			;6f08
	jr z,la_siguiente		;6f09
	call mueve_una_estrella		;6f0b
la_siguiente:
	ld de,00010h		;6f0e   ; 16 bytes cada una
	add ix,de		;6f11
	ld hl,06beeh		;6f13   ; cuantos quedan
	dec (hl)			;6f16
	jp nz,mira_una_estrella		;6f17   ; las dieciseis
	ld a,001h		;6f1a   ; que la interrupcion las pinte
	ld (06c02h),a		;6f1c   ; 1: hay dados que pintar
	ret			;6f1f
mueve_una_estrella:
	dec (ix+00bh)		;6f20   ; cada cinco cuadros gira un poco
	jr nz,anda_lo_suyo		;6f23
	ld (ix+00bh),005h		;6f25   ; cuadros hasta el cambio
	ld a,(ix+00ah)		;6f29   ; hacia donde sale
	inc a			;6f2c   ; una de 32 direcciones
	and 01fh		;6f2d
	ld (ix+00ah),a		;6f2f   ; hacia donde sale
	dec (ix+00ch)		;6f32   ; la cuenta larga
	jr nz,L_6F3E		;6f35
	ld (ix+00ch),004h		;6f37   ; y cada veinte, va mas rapida
	inc (ix+00dh)		;6f3b   ; lo rapida que va
L_6F3E:
	ld a,(ix+00ah)		;6f3e   ; hacia donde sale
	call da_la_velocidad		;6f41
anda_lo_suyo:
	ld l,(ix+002h)		;6f44   ; la columna, con su fraccion
	ld h,(ix+003h)		;6f47   ; la columna
	ld e,(ix+006h)		;6f4a   ; la velocidad de lado
	ld d,(ix+007h)		;6f4d   ; la velocidad de lado, el byte alto
	add hl,de			;6f50
	ld (ix+002h),l		;6f51   ; se ha movido
	ld (ix+003h),h		;6f54   ; la columna
	ld a,h			;6f57
	cp 004h		;6f58   ; al salir por la izquierda
	jr c,nace_otra		;6f5a
	cp 0fbh		;6f5c   ; el borde de la izquierda
	jr nc,nace_otra		;6f5e   ; y el de la derecha
	ld l,(ix+004h)		;6f60   ; la linea, con su fraccion
	ld h,(ix+005h)		;6f63   ; la linea
	ld e,(ix+008h)		;6f66   ; la velocidad hacia abajo
	ld d,(ix+009h)		;6f69   ; la velocidad hacia abajo, el byte alto
	add hl,de			;6f6c
	ld (ix+004h),l		;6f6d   ; se ha movido
	ld (ix+005h),h		;6f70   ; la linea
	ld a,h			;6f73   ; al llegar abajo
	cp 004h		;6f74
	jr c,nace_otra		;6f76
	cp 0c0h		;6f78   ; el borde de abajo
	jr nc,nace_otra		;6f7a
	ld (ix+001h),010h		;6f7c   ; que dibujo ensena
	ld a,(07286h)		;6f80   ; 1: la interrupcion parte la pantalla
	or a			;6f83
	ret z			;6f84
	ld a,(ix+003h)		;6f85   ; detras del dibujo no se ve
	cp 040h		;6f88
	ret c			;6f8a
	cp 0b8h		;6f8b
	ret nc			;6f8d
	ld a,h			;6f8e
	cp 010h		;6f8f
	ret c			;6f91
	cp 080h		;6f92
	ret nc			;6f94
	ld (ix+001h),011h		;6f95   ; que dibujo ensena
	ret			;6f99
nace_otra:		; En el centro, con otra direccion
	call 0c84eh		;6f9a   ; un numero al azar de 0 a 255, en A
	and 01fh		;6f9d   ; una de 32 direcciones
	ld (ix+00ah),a		;6f9f   ; hacia donde sale
	ld (ix+00dh),002h		;6fa2   ; lo rapida que va
	call da_la_velocidad		;6fa6
	ld (ix+003h),07ch		;6fa9   ; columna 7C
	ld (ix+005h),060h		;6fad   ; linea 60
	ld (ix+00bh),005h		;6fb1   ; cuadros hasta el cambio
	ld (ix+00ch),004h		;6fb5   ; la cuenta larga
	ld (ix+001h),011h		;6fb9   ; que dibujo ensena
	ret			;6fbd
prepara_las_estrellas:
	ld hl,0d200h		;6fbe   ; las dieciseis fichas, a cero
	ld de,0d201h		;6fc1
	ld bc,000ffh		;6fc4
	ld (hl),000h		;6fc7
	ldir		;6fc9   ; las dieciseis fichas, a cero
	ld hl,0d200h		;6fcb   ; las fichas de los dados o de las estrellas
	ld (0466bh),hl		;6fce   ; por que sprite va
	ld b,010h		;6fd1
	ld ix,0733bh		;6fd3   ; la ficha de una estrella, al empezar
L_6FD7:
	push bc			;6fd7
	call 0c84eh		;6fd8   ; un numero al azar de 0 a 255, en A
	and 003h		;6fdb   ; lo rapida que sale: de 1 a 4
	inc a			;6fdd
	ld (ix+00dh),a		;6fde   ; lo rapida que va
	call 0c84eh		;6fe1   ; un numero al azar de 0 a 255, en A
	and 01fh		;6fe4
	ld (ix+00ah),a		;6fe6   ; hacia donde sale
	call da_la_velocidad		;6fe9
	ld (ix+003h),07ch		;6fec   ; la columna
	ld (ix+005h),060h		;6ff0   ; la linea
	ld (ix+00bh),005h		;6ff4   ; cuadros hasta el cambio
	ld (ix+00ch),004h		;6ff8   ; la cuenta larga
	ld (ix+001h),011h		;6ffc   ; que dibujo ensena
	ld hl,0733bh		;7000   ; la ficha de una estrella, al empezar
	ld de,(0466bh)		;7003   ; por que sprite va
	ld bc,00010h		;7007   ; dieciseis bytes de ficha
	ldir		;700a   ; 16 bytes
	ld hl,(0466bh)		;700c   ; por que sprite va
	ld de,00010h		;700f   ; la ficha siguiente
	add hl,de			;7012
	ld (0466bh),hl		;7013   ; por que sprite va
	pop bc			;7016
	djnz L_6FD7		;7017
	ret			;7019
prepara_el_fundido:		; Nadie la llama en este disco: es de los finales de los otros dos
	ld de,0d690h		;701a   ; los colores a los que se va
	ld bc,00020h		;701d   ; 32 bytes de colores
	ldir		;7020   ; 32 bytes
	ld a,001h		;7022   ; primero, el verde
	ld (0cf4eh),a		;7024   ; primero, el verde
	ld a,015h		;7027   ; 21 cambios
	ld (0cf4fh),a		;7029   ; cambios que faltan del fundido
	ld a,004h		;702c   ; cada cuatro cuadros
	ld (0cf50h),a		;702e   ; cuadros hasta el cambio siguiente
	ret			;7031
fundido_de_fondo:		; Un paso del fundido, sin parar lo demas. Aqui no la llama nadie
	ld hl,0cf4dh		;7032   ; 1: hay colores que pasar al VDP
espera_al_vdp:
	ld a,(hl)			;7035
	or a			;7036   ; los colores anteriores aun no estan puestos
	jr nz,espera_al_vdp		;7037
	ld hl,0cf50h		;7039   ; aun no toca
	dec (hl)			;703c   ; aun no toca
	ret nz			;703d
	ld a,(070e3h)		;703e   ; cada cuantos cuadros cambia
	ld (hl),a			;7041
	ld hl,0cf4fh		;7042   ; cambios que faltan del fundido
	dec (hl)			;7045
	ld hl,0d670h		;7046   ; los colores que se estan viendo
	ld de,0d690h		;7049   ; los colores a los que se va
	ld a,(0cf4eh)		;704c   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	bit 0,a		;704f   ; bit 0: el verde
	jp nz,el_verde		;7051
	bit 1,a		;7054   ; bit 1: el rojo
	jp nz,el_rojo		;7056
	bit 2,a		;7059   ; bit 2: el azul
	jp nz,el_azul		;705b
	ret			;705e
el_verde:
	inc hl			;705f
	inc de			;7060
	exx			;7061
	ld b,010h		;7062
un_verde:
	exx			;7064
	ld a,(de)			;7065   ; el que tiene que haber
	and 00fh		;7066
	ld c,a			;7068
	ld a,(hl)			;7069   ; y el que hay
	and 00fh		;706a
	cp c			;706c
	jr z,L_7076		;706d
	jr c,L_7074		;706f
	dec a			;7071
	jr guarda_el_verde		;7072
L_7074:
	inc a			;7074
guarda_el_verde:
	ld (hl),a			;7075
L_7076:
	inc hl			;7076
	inc hl			;7077
	inc de			;7078
	inc de			;7079
	exx			;707a
	djnz un_verde		;707b
	exx			;707d
	ld a,002h		;707e
	ld (0cf4eh),a		;7080   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;7083
	ld (0cf4dh),a		;7085   ; 1: hay colores que pasar al VDP
	ret			;7088
el_rojo:
	exx			;7089
	ld b,010h		;708a
un_rojo:
	exx			;708c
	ld a,(de)			;708d   ; el que tiene que haber
	and 0f0h		;708e
	ld c,a			;7090
	ld a,(hl)			;7091   ; y el que hay
	and 0f0h		;7092
	cp c			;7094
	jr z,L_70A5		;7095
	jr c,L_709D		;7097
	sub 010h		;7099
	jr guarda_el_rojo		;709b
L_709D:
	add a,010h		;709d
guarda_el_rojo:
	ld c,a			;709f
	ld a,(hl)			;70a0
	and 00fh		;70a1
	or c			;70a3
	ld (hl),a			;70a4
L_70A5:
	inc hl			;70a5
	inc hl			;70a6
	inc de			;70a7
	inc de			;70a8
	exx			;70a9
	djnz un_rojo		;70aa
	exx			;70ac
	ld a,004h		;70ad
	ld (0cf4eh),a		;70af   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld a,001h		;70b2
	ld (0cf4dh),a		;70b4   ; 1: hay colores que pasar al VDP
	ret			;70b7
el_azul:
	exx			;70b8
	ld b,010h		;70b9
un_azul:
	exx			;70bb
	ld a,(de)			;70bc   ; el que tiene que haber
	and 00fh		;70bd
	ld c,a			;70bf
	ld a,(hl)			;70c0   ; y el que hay
	and 00fh		;70c1
	cp c			;70c3
	jr z,L_70D2		;70c4
	jr c,L_70CB		;70c6
	dec a			;70c8
	jr guarda_el_azul		;70c9
L_70CB:
	inc a			;70cb
guarda_el_azul:
	ld c,a			;70cc
	ld a,(hl)			;70cd
	and 0f0h		;70ce
	or c			;70d0
	ld (hl),a			;70d1
L_70D2:
	inc hl			;70d2
	inc hl			;70d3
	inc de			;70d4
	inc de			;70d5
	exx			;70d6
	djnz un_azul		;70d7
	exx			;70d9
	ld a,001h		;70da
	ld (0cf4eh),a		;70dc   ; que color toca en el fundido: 1 verde, 2 rojo, 4 azul
	ld (0cf4dh),a		;70df   ; 1: hay colores que pasar al VDP
	ret			;70e2

; ----------------------------------------------------------------------
; DATOS cada_cuantos_cuadros_cambia: Cada cuantos cuadros cambia
;   0x70e3..0x70e5  (2 bytes)
DATA_cada_cuantos_cuadros_cambia:
	defb 004h,087h	; 70e3

; ======================================================================
; CODIGO 0x70e5..0x713d  (88 bytes)
; ======================================================================


da_la_velocidad:		; A = direccion, de 0 a 31; +0D = cuantas veces. Deja en la ficha lo que anda de lado y hacia abajo
	add a,a			;70e5   ; cuatro bytes cada direccion
	add a,a			;70e6
	and 07ch		;70e7
	add a,03dh		;70e9   ; la tabla, en 713D
	ld l,a			;70eb
	ld a,071h		;70ec
	adc a,000h		;70ee
	ld h,a			;70f0
	ld e,(hl)			;70f1   ; lo que anda hacia abajo
	inc hl			;70f2
	ld d,(hl)			;70f3
	inc hl			;70f4
	ld c,(hl)			;70f5
	inc hl			;70f6   ; lo que anda de lado
	ld h,(hl)			;70f7
	ld l,c			;70f8
	ld a,(ix+00dh)		;70f9   ; lo rapida que va
	bit 6,a		;70fc   ; bit 6: cinco veces mas
	jr z,mira_el_bit_5		;70fe
	ld b,h			;7100
	add hl,hl			;7101
	add hl,hl			;7102
	add hl,bc			;7103
	ex de,hl			;7104
	ld c,l			;7105
	ld b,h			;7106
	add hl,hl			;7107
	add hl,hl			;7108
	add hl,bc			;7109
	ex de,hl			;710a
mira_el_bit_5:
	bit 5,a		;710b
	jr z,mira_el_bit_7		;710d
	add hl,hl			;710f   ; bit 5: el doble
	ex de,hl			;7110
	add hl,hl			;7111
	ex de,hl			;7112
mira_el_bit_7:
	bit 7,a		;7113
	jr z,multiplica_la_velocidad		;7115
	add hl,hl			;7117   ; bit 7: ocho veces mas
	add hl,hl			;7118
	add hl,hl			;7119
	ex de,hl			;711a
	add hl,hl			;711b
	add hl,hl			;711c
	add hl,hl			;711d
	ex de,hl			;711e
multiplica_la_velocidad:
	and 01fh		;711f   ; y los cinco de abajo, cuantas veces
	ld b,a			;7121
	push hl			;7122
	ld hl,00000h		;7123
L_7126:
	add hl,de			;7126
	djnz L_7126		;7127
	ld (ix+008h),l		;7129   ; la velocidad hacia abajo
	ld (ix+009h),h		;712c   ; la velocidad hacia abajo, el byte alto
	pop de			;712f
	ld h,b			;7130
	ld l,b			;7131
	ld b,a			;7132
L_7133:
	add hl,de			;7133
	djnz L_7133		;7134
	ld (ix+006h),l		;7136   ; la velocidad de lado
	ld (ix+007h),h		;7139   ; la velocidad de lado, el byte alto
	ret			;713c

; ----------------------------------------------------------------------
; DATOS lo_que_anda_una_estrella_en_cada: Lo que anda una estrella en cada una
;   de las 32 direcciones: hacia abajo y de lado
;   0x713d..0x71bd  (128 bytes)
DATA_lo_que_anda_una_estrella_en_cada:
	defb 000h,000h,078h,000h,017h,000h,075h,000h,02dh,000h,06eh,000h,042h,000h,063h,000h	; 713d  ..x...u.-.n.B.c.
	defb 054h,000h,054h,000h,063h,000h,042h,000h,06eh,000h,02dh,000h,075h,000h,017h,000h	; 714d  T.T.c.B.n.-.u...
	defb 078h,000h,000h,000h,075h,000h,0e9h,0ffh,06eh,000h,0d3h,0ffh,063h,000h,0beh,0ffh	; 715d  x...u...n...c...
	defb 054h,000h,0ach,0ffh,042h,000h,09dh,0ffh,02dh,000h,092h,0ffh,017h,000h,08bh,0ffh	; 716d  T...B...-.......
	defb 000h,000h,088h,0ffh,0e9h,0ffh,08bh,0ffh,0d3h,0ffh,092h,0ffh,0beh,0ffh,09dh,0ffh	; 717d  ................
	defb 0ach,0ffh,0ach,0ffh,09dh,0ffh,0beh,0ffh,092h,0ffh,0d3h,0ffh,08bh,0ffh,0e9h,0ffh	; 718d  ................
	defb 088h,0ffh,000h,000h,08bh,0ffh,017h,000h,092h,0ffh,02dh,000h,09dh,0ffh,042h,000h	; 719d  ..........-...B.
	defb 0ach,0ffh,054h,000h,0beh,0ffh,063h,000h,0d3h,0ffh,06eh,000h,0e9h,0ffh,075h,000h	; 71ad  ..T...c...n...u.

; ----------------------------------------------------------------------
; DATOS por_donde_va_el_orden_de_los: Por donde va el orden de los cuadritos
;   0x71bd..0x71bf  (2 bytes)
DATA_por_donde_va_el_orden_de_los:
	defb 0bfh,071h	; 71bd

; ----------------------------------------------------------------------
; DATOS en_que_orden_se_borran_los_196: En que orden se borran los 196
;   cuadritos del dibujo: linea y columna
;   0x71bf..0x7285  (198 bytes)
DATA_en_que_orden_se_borran_los_196:
	defb 001h,082h,057h,0bah,06ch,02dh,0b6h,088h,043h,028h,0cch,075h,050h,09dh,0c8h,002h	; 71bf  ..W.l-..C(.uP...
	defb 0d5h,0c2h,070h,00bh,0b3h,059h,0ddh,05dh,004h,097h,020h,047h,008h,0d9h,067h,03bh	; 71cf  ..p..Y.].. G..g;
	defb 0b0h,045h,006h,08ah,052h,0d3h,090h,07dh,094h,024h,00dh,06ah,031h,0b7h,064h,02ah	; 71df  .E..R..}.$.j1.d*
	defb 0d7h,005h,036h,0abh,058h,0d0h,0a8h,084h,04ch,0bdh,071h,0b6h,076h,022h,038h,08bh	; 71ef  ..6.X...L.q.v"8.
	defb 009h,062h,0d1h,055h,03dh,080h,096h,026h,019h,087h,04ah,000h,0dbh,0a2h,027h,092h	; 71ff  .b.U=..&..J...'.
	defb 078h,01ch,0c4h,013h,007h,018h,054h,0a9h,015h,053h,086h,0a5h,079h,060h,0d4h,09ch	; 720f  x.....T..S..y`..
	defb 011h,01dh,056h,032h,035h,098h,049h,0adh,0a1h,016h,051h,068h,0aah,05bh,0c6h,041h	; 721f  ..V25.I...Qh.[.A
	defb 077h,033h,039h,01ah,0c9h,091h,073h,0bbh,012h,003h,0c1h,05ah,040h,0dah,04dh,072h	; 722f  w39...s....Z@.Mr
	defb 037h,030h,085h,0bch,017h,0d2h,0a0h,0b5h,0cah,07bh,00ah,0b2h,034h,09ah,042h,01bh	; 723f  70.......{..4.B.
	defb 0b4h,00ch,048h,0c0h,0cdh,083h,0d6h,06bh,025h,0d8h,095h,029h,07ah,063h,0dch,046h	; 724f  ..H....k%..)zc.F
	defb 0a4h,08ch,061h,0a6h,0b8h,065h,06dh,023h,07ch,03ah,066h,0a3h,0a7h,0b9h,014h,044h	; 725f  ..a..em#|:f....D
	defb 02ch,074h,0c3h,093h,069h,04bh,0b1h,089h,0cbh,08dh,02bh,0c7h,03ch,081h,0c5h,0ach	; 726f  ,t..iK....+.<...
	defb 099h,05ch,09bh,010h,021h,0ffh	; 727f

; ----------------------------------------------------------------------
; DATOS 1_son_estrellas_y_no_dados: 1: son estrellas y no dados
;   0x7285..0x7286  (1 bytes)
DATA_7285:
	defb 000h	; 7285

; ----------------------------------------------------------------------
; DATOS 1_la_interrupcion_parte_la_pantalla: 1: la interrupcion parte la
;   pantalla
;   0x7286..0x7287  (1 bytes)
DATA_7286:
	defb 000h	; 7286

; ----------------------------------------------------------------------
; DATOS por_donde_sube_el_texto: Por donde sube el texto
;   0x7287..0x7288  (1 bytes)
DATA_por_donde_sube_el_texto:
	defb 000h	; 7287

; ----------------------------------------------------------------------
; DATOS la_linea_del_texto: La linea del texto
;   0x7288..0x7289  (1 bytes)
DATA_la_linea_del_texto:
	defb 000h	; 7288

; ----------------------------------------------------------------------
; DATOS lo_que_ha_subido_la_pantalla_en: Lo que ha subido la pantalla en los
;   creditos
;   0x7289..0x728a  (1 bytes)
DATA_lo_que_ha_subido_la_pantalla_en:
	defb 000h	; 7289

; ----------------------------------------------------------------------
; DATOS lo_mismo_el_byte_alto: Lo mismo, el byte alto
;   0x728a..0x728b  (1 bytes)
DATA_lo_mismo_el_byte_alto:
	defb 000h	; 728a

; ----------------------------------------------------------------------
; DATOS la_ultima_linea_escrita: La ultima linea escrita
;   0x728b..0x728c  (1 bytes)
DATA_la_ultima_linea_escrita:
	defb 000h	; 728b

; ----------------------------------------------------------------------
; DATOS la_primera: La primera
;   0x728c..0x728d  (1 bytes)
DATA_la_primera:
	defb 01fh	; 728c

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_las_paginas_del: La orden que borra las paginas del
;   texto
;   0x728d..0x7294  (7 bytes)
DATA_la_orden_que_borra_las_paginas_del:
	defb 000h,000h,000h,000h,000h,000h,000h	; 728d

; ----------------------------------------------------------------------
; DATOS que_pagina: Que pagina
;   0x7294..0x729c  (8 bytes)
DATA_que_pagina:
	defb 001h,000h,001h,000h,001h,000h,000h,0c0h	; 7294  ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_coloca_el_dibujo_del: La orden que coloca el dibujo del
;   final, y la que lo borra a cuadritos
;   0x729c..0x72a0  (4 bytes)
DATA_la_orden_que_coloca_el_dibujo_del:
	defb 000h,000h,000h,000h	; 729c

; ----------------------------------------------------------------------
; DATOS la_linea: La linea
;   0x72a0..0x72a2  (2 bytes)
DATA_la_linea:
	defb 000h,000h	; 72a0

; ----------------------------------------------------------------------
; DATOS la_columna: La columna
;   0x72a2..0x72a4  (2 bytes)
DATA_la_columna:
	defb 000h,000h	; 72a2

; ----------------------------------------------------------------------
; DATOS el_ancho: El ancho
;   0x72a4..0x72a6  (2 bytes)
DATA_el_ancho:
	defb 000h,001h	; 72a4

; ----------------------------------------------------------------------
; DATOS el_alto: El alto
;   0x72a6..0x72ab  (5 bytes)
DATA_el_alto:
	defb 0c0h,000h,000h,000h,0c0h	; 72a6

; ----------------------------------------------------------------------
; DATOS las_velocidades_de_las_estrellas_de_la: Las velocidades de las
;   estrellas de la otra historia: aqui no se leen
;   0x72ab..0x72cb  (32 bytes)
DATA_las_velocidades_de_las_estrellas_de_la:
	defb 040h,0ffh,030h,0ffh,020h,0ffh,010h,0ffh,000h,0ffh,0f0h,0feh,0e0h,0feh,0d0h,0feh	; 72ab  @.0. ...........
	defb 0c0h,0feh,0b0h,0feh,0a0h,0feh,090h,0feh,080h,0feh,070h,0feh,060h,0feh,050h,0feh	; 72bb  ..........p.`.P.

; ----------------------------------------------------------------------
; DATOS hasta_donde_sube_este_texto: Hasta donde sube este texto
;   0x72cb..0x72cc  (1 bytes)
DATA_hasta_donde_sube_este_texto:
	defb 000h	; 72cb

; ----------------------------------------------------------------------
; DATOS hasta_donde_sube_cada_texto: Hasta donde sube cada texto
;   0x72cc..0x72d0  (4 bytes)
DATA_hasta_donde_sube_cada_texto:
	defb 0d0h,0d8h,0cch,0c8h	; 72cc

; ----------------------------------------------------------------------
; DATOS si_no_es_0_ha_ganado_el: Si no es 0, ha ganado el ordenador
;   0x72d0..0x72d1  (1 bytes)
DATA_si_no_es_0_ha_ganado_el:
	defb 000h	; 72d0

; ----------------------------------------------------------------------
; DATOS el_dibujo_del_final_de_cada_heroe: El dibujo del final de cada heroe
;   0x72d1..0x72d9  (8 bytes)
DATA_el_dibujo_del_final_de_cada_heroe:
	defb 011h,000h,011h,001h,012h,001h,012h,000h	; 72d1  ........

; ----------------------------------------------------------------------
; DATOS las_fichas_de_los_cuatro: Las fichas de los cuatro
;   0x72d9..0x72e1  (8 bytes)
DATA_las_fichas_de_los_cuatro:
	defb 000h,0d0h,030h,0d0h,060h,0d0h,090h,0d0h	; 72d9  ..0.`...

; ----------------------------------------------------------------------
; DATOS guardas: «Guardas?»
;   0x72e1..0x72ec  (11 bytes)
DATA_guardas:
	defb 053h,041h,056h,045h,09ch,0efh,09dh,096h,03fh,02ah,0ffh	; 72e1  SAVE....?*.

; ----------------------------------------------------------------------
; DATOS quita_la_proteccion: «Quita la proteccion»
;   0x72ec..0x7310  (36 bytes)
DATA_quita_la_proteccion:
	defb 0d7h,0b2h,0c4h,0cch,0dfh,0dbh,0c3h,0b8h,0c4h,086h,020h,0eah,09dh,0deh,09ch,0e3h	; 72ec  .......... .....
	defb 040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h,0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh	; 72fc  @........ ......
	defb 09bh,092h,0a1h,0ffh	; 730c

; ----------------------------------------------------------------------
; DATOS mete_el_disco: «Mete el disco»
;   0x7310..0x732e  (30 bytes)
DATA_mete_el_disco:
	defb 044h,049h,053h,04bh,033h,086h,020h,092h,0fah,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh	; 7310  DISK3. ...@.....
	defb 0b7h,0b0h,086h,020h,095h,09ch,0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh	; 7320  ... ..........

; ----------------------------------------------------------------------
; DATOS la_ficha_de_un_dado_al_salir: La ficha de un dado, al salir
;   0x732e..0x7334  (6 bytes)
DATA_la_ficha_de_un_dado_al_salir:
	defb 001h,000h,000h,0e8h,000h,0a0h	; 732e

; ----------------------------------------------------------------------
; DATOS su_velocidad_de_lado: Su velocidad de lado
;   0x7334..0x7336  (2 bytes)
DATA_su_velocidad_de_lado:
	defb 020h,0feh	; 7334

; ----------------------------------------------------------------------
; DATOS su_velocidad_hacia_abajo: Su velocidad hacia abajo
;   0x7336..0x7338  (2 bytes)
DATA_su_velocidad_hacia_abajo:
	defb 000h,0fah	; 7336

; ----------------------------------------------------------------------
; DATOS su_suelo: Su suelo
;   0x7338..0x733b  (3 bytes)
DATA_su_suelo:
	defb 088h,002h,000h	; 7338

; ----------------------------------------------------------------------
; DATOS la_ficha_de_una_estrella_al_empezar: La ficha de una estrella, al
;   empezar
;   0x733b..0x7349  (14 bytes)
DATA_la_ficha_de_una_estrella_al_empezar:
	defb 001h,010h,000h,0f8h,000h,000h,000h,000h,000h,000h,000h,03ch,000h,000h	; 733b  ...........<..

; ----------------------------------------------------------------------
; DATOS los_colores_de_la_partida: Los colores de la partida
;   0x7349..0x7369  (32 bytes)
DATA_los_colores_de_la_partida:
	defb 000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h,070h,005h	; 7349  ............@.p.
	defb 071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h,077h,007h	; 7359  q.p. .Q.r.3.U.w.

; ----------------------------------------------------------------------
; DATOS los_ocho_tonos_sepia: Los ocho tonos sepia
;   0x7369..0x7379  (16 bytes)
DATA_los_ocho_tonos_sepia:
	defb 000h,000h,010h,000h,020h,001h,031h,002h,042h,003h,053h,004h,064h,005h,075h,006h	; 7369  .... .1.B.S.d.u.

; ----------------------------------------------------------------------
; DATOS los_colores_del_dibujo_en_sepia: Los colores del dibujo, en sepia
;   0x7379..0x73a8  (47 bytes)
DATA_los_colores_del_dibujo_en_sepia:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7379  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7389  ................
	defb 000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h,000h,000h,000h,0c0h	; 7399  ....H..... ....

; ----------------------------------------------------------------------
; DATOS la_columna_del_enemigo_en_la_lamina: La columna del enemigo en la
;   lamina
;   0x73a8..0x73b7  (15 bytes)
DATA_la_columna_del_enemigo_en_la_lamina:
	defb 000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h,000h,000h,0d0h	; 73a8  ........8.X....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_muneco: La orden que pinta el muneco
;   0x73b7..0x73b9  (2 bytes)
DATA_la_orden_que_pinta_el_muneco:
	defb 0e0h,000h	; 73b7

; ----------------------------------------------------------------------
; DATOS que_heroe: Que heroe
;   0x73b9..0x73c6  (13 bytes)
DATA_que_heroe:
	defb 000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h	; 73b9  ....0........

; ----------------------------------------------------------------------
; DATOS la_orden_que_ensena_la_ventana: La orden que ensena la ventana
;   0x73c6..0x73d5  (15 bytes)
DATA_la_orden_que_ensena_la_ventana:
	defb 090h,000h,000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h,0d0h	; 73c6  ....H...p.p....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_muneco_de: La orden que pinta el muneco de otro
;   0x73d5..0x73e4  (15 bytes)
DATA_la_orden_que_pinta_el_muneco_de:
	defb 0e0h,000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h	; 73d5  ......0........

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_heroes: Los nombres de los heroes
;   0x73e4..0x7401  (29 bytes)
DATA_los_nombres_de_los_heroes:
	defb 0ech,073h,0f1h,073h,0f6h,073h,0fch,073h,09ah,093h,0f2h,092h,0ffh,09fh,0fdh,099h	; 73e4  .s.s.s.s........
	defb 0fdh,0ffh,0f6h,093h,096h,0deh,092h,0ffh,0f3h,093h,096h,098h,0ffh	; 73f4  .............

; ----------------------------------------------------------------------
; DATOS los_dibujos_de_las_estrellas: Los dibujos de las estrellas
;   0x7401..0x7441  (64 bytes)
DATA_los_dibujos_de_las_estrellas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7401  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7411  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7421  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7431  ................

; ----------------------------------------------------------------------
; DATOS los_colores_de_las_estrellas: Los colores de las estrellas
;   0x7441..0x7481  (64 bytes)
DATA_los_colores_de_las_estrellas:
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 7441  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 7451  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; 7461  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 7471  ................

; ======================================================================
; CODIGO 0x7481..0x7514  (147 bytes)
; ======================================================================


que_chips_hay:		; Deja en A que chips tiene: bit 7 MSX-MUSIC, bit 5 MSX-AUDIO
	push af			;7481
	call busca_el_msx_audio		;7482
	jr c,sin_audio		;7485
	pop af			;7487   ; bits 7 y 5
	or 0a0h		;7488
	ret			;748a
sin_audio:
	call busca_el_fm		;748b   ; con acarreo si no hay
	jr c,sin_nada		;748e
	pop af			;7490
	or 080h		;7491   ; bit 7
	ret			;7493
sin_nada:
	pop af			;7494
	sub a			;7495
	ret			;7496
busca_el_fm:		; Con acarreo si no hay
	ld ix,07514h		;7497   ; el letrero que hay que buscar
	ld hl,04018h		;749b
	ld b,008h		;749e
	call recorre_las_ranuras		;74a0
	scf			;74a3
	ccf			;74a4
	ei			;74a5
	ret z			;74a6
	ld ix,07518h		;74a7   ; el letrero que hay que buscar: «OPLL»
	ld hl,0401ch		;74ab
	ld b,004h		;74ae
	call recorre_las_ranuras		;74b0
	scf			;74b3
	ei			;74b4
	ret nz			;74b5
	ld hl,07ff6h		;74b6   ; el cartucho hay que encenderlo
	ld e,001h		;74b9
	call 00014h		;74bb   ; BIOS WRSLT - Writes a value to an address in another slot
	or 0ffh		;74be
	ei			;74c0
	ret			;74c1
recorre_las_ranuras:
	ld de,0fcc1h		;74c2   ; que ranuras estan partidas
	ld c,000h		;74c5
mira_una_ranura:
	ld a,(de)			;74c7
	and a			;74c8   ; bit 7: tiene subranuras
	jp m,con_subranuras		;74c9
	ld a,c			;74cc
	call compara_el_letrero		;74cd
	ret z			;74d0
	jr siguiente_ranura		;74d1
con_subranuras:
	ld a,c			;74d3   ; la primera subranura
	or 080h		;74d4
	call compara_el_letrero		;74d6   ; bit 7: es una ranura partida
	ret z			;74d9   ; ahi estaba
	ld a,c			;74da   ; la segunda
	or 084h		;74db
	call compara_el_letrero		;74dd
	ret z			;74e0
	ld a,c			;74e1   ; la tercera
	or 088h		;74e2
	call compara_el_letrero		;74e4
	ret z			;74e7
	ld a,c			;74e8   ; la cuarta
	or 08ch		;74e9
	call compara_el_letrero		;74eb
	ret z			;74ee
siguiente_ranura:
	inc de			;74ef   ; la ranura siguiente
	inc c			;74f0
	ld a,c			;74f1
	cp 004h		;74f2   ; solo hay cuatro
	jr nz,mira_una_ranura		;74f4
	and a			;74f6   ; sin acarreo: no esta
	ret			;74f7
compara_el_letrero:
	push bc			;74f8
	push de			;74f9
	push hl			;74fa
	push ix		;74fb
compara_un_byte:
	ld c,a			;74fd
	push bc			;74fe
	call 0000ch		;74ff   ; BIOS RDSLT - Reads the value of an address in another slot | lee un byte de otra ranura
	pop bc			;7502
	cp (ix+000h)		;7503   ; 0 no hay, 1 en marcha, 2 parado
	jr nz,L_750E		;7506
	inc hl			;7508
	inc ix		;7509
	ld a,c			;750b
	djnz compara_un_byte		;750c
L_750E:
	pop ix		;750e
	pop hl			;7510
	pop de			;7511
	pop bc			;7512
	ret			;7513

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar: El letrero que hay que buscar
;   0x7514..0x7518  (4 bytes)
DATA_el_letrero_que_hay_que_buscar:
	defb 041h,050h,052h,04ch	; 7514

; ----------------------------------------------------------------------
; DATOS el_letrero_que_hay_que_buscar_opll: El letrero que hay que buscar:
;   «OPLL»
;   0x7518..0x751c  (4 bytes)
DATA_el_letrero_que_hay_que_buscar_opll:
	defb 04fh,050h,04ch,04ch	; 7518

; ======================================================================
; CODIGO 0x751c..0x7588  (108 bytes)
; ======================================================================


busca_el_msx_audio:		; Por la BIOS ampliada. Con acarreo si no hay
	ld a,(0fb20h)		;751c   ; bit 0: hay BIOS ampliada
	and 001h		;751f
	scf			;7521
	ret z			;7522
	ld hl,(0fd9ah)		;7523   ; los dos ganchos, guardados
	ld a,(0fd9fh)		;7526   ; gancho del cuadro
	ld h,a			;7529
	ld a,0c9h		;752a
	ld (0fd9ah),a		;752c   ; un `ret` en cada uno mientras pregunta
	ld (0fd9fh),a		;752f   ; gancho del cuadro
	push hl			;7532
	push hl			;7533
	push hl			;7534
	ld hl,00000h		;7535
	add hl,sp			;7538
	push hl			;7539
	ld a,h			;753a
	rlca			;753b
	rlca			;753c   ; en que pagina esta la pila
	and 003h		;753d
	ld d,a			;753f
	ld e,a			;7540
	call 00138h		;7541   ; BIOS RSLREG - Reads the primary slot register
L_7544:
	dec d			;7544
	jp m,L_754C		;7545
	rrca			;7548
	rrca			;7549
	jr L_7544		;754a
L_754C:
	and 003h		;754c
	ld c,a			;754e
	ld b,000h		;754f   ; y en que ranura
	ld hl,0fcc1h		;7551   ; que ranuras estan partidas
	add hl,bc			;7554
	ld a,(hl)			;7555
	and 080h		;7556
	or c			;7558
	ld c,a			;7559
	inc hl			;755a
	inc hl			;755b
	inc hl			;755c
	inc hl			;755d
	ld a,(hl)			;755e
L_755F:
	dec e			;755f
	jp m,L_7567		;7560
	rrca			;7563
	rrca			;7564
	jr L_755F		;7565
L_7567:
	rlca			;7567
	rlca			;7568
	and 00ch		;7569
	or c			;756b
	ld b,a			;756c
	pop hl			;756d   ; aparato 0A: el MSX-AUDIO
	push hl			;756e
	ld d,00ah		;756f
	ld e,000h		;7571
	call 0ffcah		;7573   ; BIOS ampliada
	pop de			;7576
	ex de,hl			;7577
	and a			;7578   ; si ha escrito algo, es que esta
	sbc hl,de		;7579
	pop hl			;757b
	pop hl			;757c
	pop hl			;757d
	ld a,l			;757e
	ld (0fd9ah),a		;757f   ; gancho de la interrupcion
	ld a,h			;7582
	ld (0fd9fh),a		;7583   ; gancho del cuadro
	ccf			;7586
	ret			;7587

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   trozos de los datos de antes y de este mismo programa
;   0x7588..0x8000  (2680 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7588  ................
	defb 000h,000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h,000h,000h,000h,0c0h	; 7598  .....H..... ....
	defb 000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h,000h,000h,0d0h,0e0h	; 75a8  ........8.X.....
	defb 000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h,090h,000h	; 75b8  .....0..........
	defb 000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h,0d0h,0e0h,000h,000h	; 75c8  ..H...p.p.......
	defb 003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h,0ech,073h,0f1h,073h	; 75d8  ...0.........s.s
	defb 0f6h,073h,0fch,073h,09ah,093h,0f2h,092h,0ffh,09fh,0fdh,099h,0fdh,0ffh,0f6h,093h	; 75e8  .s.s............
	defb 096h,0deh,092h,0ffh,0f3h,093h,096h,098h,092h,0ffh,0beh,0ffh,09dh,0ffh,0ach,0ffh	; 75f8  ................
	defb 0ach,0ffh,09dh,0ffh,0beh,0ffh,092h,0ffh,0d3h,0ffh,08bh,0ffh,0e9h,0ffh,088h,0ffh	; 7608  ................
	defb 000h,000h,08bh,0ffh,017h,000h,092h,0ffh,02dh,000h,09dh,0ffh,042h,000h,0ach,0ffh	; 7618  ........-...B...
	defb 054h,000h,0beh,0ffh,063h,000h,0d3h,0ffh,06eh,000h,0e9h,0ffh,075h,000h,038h,076h	; 7628  T...c...n...u.8v
	defb 001h,082h,057h,0bah,06ch,02dh,0b6h,088h,043h,028h,0cch,075h,050h,09dh,0c8h,002h	; 7638  ..W.l-..C(.uP...
	defb 0d5h,0c2h,070h,00bh,0b3h,059h,0ddh,05dh,004h,097h,020h,047h,008h,0d9h,067h,03bh	; 7648  ..p..Y.].. G..g;
	defb 0b0h,045h,006h,08ah,052h,0d3h,090h,07dh,094h,024h,00dh,06ah,031h,0b7h,064h,02ah	; 7658  .E..R..}.$.j1.d*
	defb 0d7h,005h,036h,0abh,058h,0d0h,0a8h,084h,04ch,0bdh,071h,0b6h,076h,022h,038h,08bh	; 7668  ..6.X...L.q.v"8.
	defb 009h,062h,0d1h,055h,03dh,080h,096h,026h,019h,087h,04ah,000h,0dbh,0a2h,027h,092h	; 7678  .b.U=..&..J...'.
	defb 078h,01ch,0c4h,013h,007h,018h,054h,0a9h,015h,053h,086h,0a5h,079h,060h,0d4h,09ch	; 7688  x.....T..S..y`..
	defb 011h,01dh,056h,032h,035h,098h,049h,0adh,0a1h,016h,051h,068h,0aah,05bh,0c6h,041h	; 7698  ..V25.I...Qh.[.A
	defb 077h,033h,039h,01ah,0c9h,091h,073h,0bbh,012h,003h,0c1h,05ah,040h,0dah,04dh,072h	; 76a8  w39...s....Z@.Mr
	defb 037h,030h,085h,0bch,017h,0d2h,0a0h,0b5h,0cah,07bh,00ah,0b2h,034h,09ah,042h,01bh	; 76b8  70.......{..4.B.
	defb 0b4h,00ch,048h,0c0h,0cdh,083h,0d6h,06bh,025h,0d8h,095h,029h,07ah,063h,0dch,046h	; 76c8  ..H....k%..)zc.F
	defb 0a4h,08ch,061h,0a6h,0b8h,065h,06dh,023h,07ch,03ah,066h,0a3h,0a7h,0b9h,014h,044h	; 76d8  ..a..em#|:f....D
	defb 02ch,074h,0c3h,093h,069h,04bh,0b1h,089h,0cbh,08dh,02bh,0c7h,03ch,081h,0c5h,0ach	; 76e8  ,t..iK....+.<...
	defb 099h,05ch,09bh,010h,021h,0ffh,000h,000h,000h,000h,000h,000h,000h,01fh,000h,000h	; 76f8  .\..!...........
	defb 000h,000h,000h,000h,000h,001h,000h,001h,000h,001h,000h,000h,0c0h,000h,000h,000h	; 7708  ................
	defb 000h,000h,000h,000h,000h,000h,001h,0c0h,000h,000h,000h,0c0h,040h,0ffh,030h,0ffh	; 7718  ............@.0.
	defb 020h,0ffh,010h,0ffh,000h,0ffh,0f0h,0feh,0e0h,0feh,0d0h,0feh,0c0h,0feh,0b0h,0feh	; 7728   ...............
	defb 0a0h,0feh,090h,0feh,080h,0feh,070h,0feh,060h,0feh,050h,0feh,000h,0d0h,0d8h,0cch	; 7738  ......p.`.P.....
	defb 0c8h,000h,000h,0d0h,030h,0d0h,060h,0d0h,090h,0d0h,053h,041h,056h,045h,09ch,0efh	; 7748  ....0.`...SAVE..
	defb 09dh,096h,03fh,02ah,0ffh,0d7h,0b2h,0c4h,0cch,0dfh,0dbh,0c3h,0b8h,0c4h,086h,020h	; 7758  ..?*........... 
	defb 0eah,09dh,0deh,09ch,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h,0b0h,086h,020h,095h	; 7768  .....@........ .
	defb 09ch,0e3h,098h,0e0h,0deh,09bh,092h,0a1h,0ffh,044h,049h,053h,04bh,033h,086h,020h	; 7778  .........DISK3. 
	defb 092h,0fah,0e3h,040h,0bdh,0cdh,0dfh,0b0h,0bdh,0b7h,0b0h,086h,020h,095h,09ch,0e3h	; 7788  ...@........ ...
	defb 098h,0e0h,0deh,09bh,092h,0a1h,0ffh,001h,000h,000h,0e8h,000h,0a0h,020h,0feh,000h	; 7798  ............. ..
	defb 0fah,088h,002h,000h,001h,010h,000h,0f8h,000h,000h,000h,000h,000h,000h,000h,03ch	; 77a8  ...............<
	defb 000h,000h,000h,000h,000h,000h,000h,006h,000h,004h,007h,001h,003h,000h,040h,000h	; 77b8  ..............@.
	defb 070h,005h,071h,001h,070h,007h,020h,000h,051h,002h,072h,004h,033h,003h,055h,005h	; 77c8  p.q.p. .Q.r.3.U.
	defb 077h,007h,000h,000h,010h,000h,020h,001h,031h,002h,042h,003h,053h,004h,064h,005h	; 77d8  w..... .1.B.S.d.
	defb 075h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77e8  u...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 77f8  ................
	defb 000h,000h,000h,000h,000h,000h,048h,000h,080h,000h,0b0h,000h,020h,000h,000h,000h	; 7808  ......H..... ...
	defb 0c0h,000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,058h,000h,000h,000h,0d0h	; 7818  .........8.X....
	defb 0e0h,000h,000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h,090h	; 7828  ......0.........
	defb 000h,000h,002h,048h,000h,008h,000h,070h,000h,070h,000h,000h,000h,0d0h,0e0h,000h	; 7838  ...H...p.p......
	defb 000h,003h,0c0h,000h,030h,002h,010h,000h,010h,000h,000h,000h,098h,05dh,078h,062h	; 7848  ....0........]xb
	defb 078h,067h,078h,06dh,078h,09ah,093h,0f2h,092h,0ffh,09fh,0fdh,099h,0fdh,0ffh,0f6h	; 7858  xgxmx...........
	defb 093h,096h,0deh,092h,0ffh,0f3h,093h,096h,098h,0ffh,000h,000h,000h,000h,000h,000h	; 7868  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h	; 7878  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7888  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7898  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh,00fh,00fh,00fh,00fh	; 78a8  ................
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,008h,008h,008h,008h,008h,008h	; 78b8  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,009h,009h,009h,009h,009h,009h	; 78c8  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,004h,004h,004h,004h,004h,004h	; 78d8  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,001h,000h,019h,01eh,006h,001h	; 78e8  ................
	defb 006h,008h,004h,008h,0f4h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 78f8  ................
	defb 000h,000h,000h,03bh,00bh,044h,019h,01eh,001h,000h,000h,000h,000h,000h,000h,000h	; 7908  ...;.D..........
	defb 000h,000h,03bh,00bh,044h,000h,001h,000h,000h,000h,002h,001h,01eh,014h,006h,000h	; 7918  ..;.D...........
	defb 005h,008h,004h,006h,0f4h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7928  ................
	defb 000h,000h,000h,084h,00bh,088h,01eh,014h,001h,000h,000h,000h,000h,000h,000h,000h	; 7938  ................
	defb 000h,000h,084h,00bh,088h,000h,001h,000h,000h,000h,003h,002h,028h,00fh,006h,000h	; 7948  ............(...
	defb 006h,004h,007h,004h,058h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7958  ....X...........
	defb 000h,000h,000h,005h,00ah,088h,028h,00fh,001h,000h,000h,000h,000h,000h,000h,000h	; 7968  ......(.........
	defb 000h,000h,005h,00ah,088h,000h,001h,000h,000h,000h,004h,003h,032h,00ah,006h,001h	; 7978  ............2...
	defb 005h,003h,00ah,005h,02ch,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7988  ....,...........
	defb 000h,000h,000h,0ech,00ah,022h,032h,00ah,001h,000h,000h,000h,000h,000h,000h,000h	; 7998  ....."2.........
	defb 000h,000h,0ech,00ah,022h,000h,001h,000h,000h,000h,0f5h,0cdh,04dh,07ah,038h,004h	; 79a8  ....".......Mz8.
	defb 0f1h,0f6h,0a0h,0c9h,0cdh,0c8h,079h,038h,004h,0f1h,0f6h,080h,0c9h,0f1h,097h,0c9h	; 79b8  ......y8........
	defb 0ddh,021h,045h,07ah,021h,018h,040h,006h,008h,0cdh,0f3h,079h,037h,03fh,0fbh,0c8h	; 79c8  .!Ez!.@....y7?..
	defb 0ddh,021h,049h,07ah,021h,01ch,040h,006h,004h,0cdh,0f3h,079h,037h,0fbh,0c0h,021h	; 79d8  .!Iz!.@....y7..!
	defb 0f6h,07fh,01eh,001h,0cdh,014h,000h,0f6h,0ffh,0fbh,0c9h,011h,0c1h,0fch,00eh,000h	; 79e8  ................
	defb 01ah,0a7h,0fah,004h,07ah,079h,0cdh,029h,07ah,0c8h,018h,01ch,079h,0f6h,080h,0cdh	; 79f8  ....zy.)z...y...
	defb 029h,07ah,0c8h,079h,0f6h,084h,0cdh,029h,07ah,0c8h,079h,0f6h,088h,0cdh,029h,07ah	; 7a08  )z.y...)z.y...)z
	defb 0c8h,079h,0f6h,08ch,0cdh,029h,07ah,0c8h,013h,00ch,079h,0feh,004h,020h,0d1h,0a7h	; 7a18  .y...)z...y.. ..
	defb 0c9h,0c5h,0d5h,0e5h,0ddh,0e5h,04fh,0c5h,0cdh,00ch,000h,0c1h,0ddh,0beh,000h,020h	; 7a28  ......O........ 
	defb 006h,023h,0ddh,023h,079h,010h,0efh,0ddh,0e1h,0e1h,0d1h,0c1h,0c9h,041h,050h,052h	; 7a38  .#.#y........APR
	defb 04ch,04fh,050h,04ch,04ch,03ah,020h,0fbh,0e6h,001h,037h,0c8h,02ah,09ah,0fdh,03ah	; 7a48  LOPLL: ...7.*..:
	defb 09fh,0fdh,067h,03eh,0c9h,032h,09ah,0fdh,032h,09fh,0fdh,0e5h,0e5h,0e5h,021h,000h	; 7a58  ..g>.2..2.....!.
	defb 000h,039h,0e5h,07ch,007h,007h,0e6h,003h,057h,05fh,0cdh,038h,001h,015h,0fah,07dh	; 7a68  .9.|....W_.8...}
	defb 07ah,00fh,00fh,018h,0f8h,0e6h,003h,04fh,006h,000h,021h,0c1h,0fch,009h,07eh,0e6h	; 7a78  z......O..!...~.
	defb 080h,0b1h,04fh,023h,023h,023h,023h,07eh,01dh,0fah,098h,07ah,00fh,00fh,018h,0f8h	; 7a88  ..O####~...z....
	defb 007h,007h,0e6h,00ch,0b1h,047h,0e1h,0e5h,016h,00ah,01eh,000h,0cdh,0cah,0ffh,0d1h	; 7a98  .....G..........
	defb 0ebh,0a7h,0edh,052h,0e1h,0e1h,0e1h,07dh,032h,09ah,0fdh,07ch,032h,09fh,0fdh,03fh	; 7aa8  ...R...}2..|2..?
	defb 0c9h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,008h,008h,008h,008h,008h,008h	; 7ab8  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,009h,009h,009h,009h,009h,009h	; 7ac8  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,004h,004h,004h,004h,004h,004h	; 7ad8  ................
	defb 004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,001h,000h,019h,01eh,006h,001h	; 7ae8  ................
	defb 006h,008h,004h,008h,0f4h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7af8  ................
	defb 000h,000h,000h,03bh,00bh,044h,019h,01eh,001h,000h,000h,000h,000h,000h,000h,000h	; 7b08  ...;.D..........
	defb 000h,000h,03bh,00bh,044h,000h,001h,000h,000h,000h,002h,001h,01eh,014h,006h,000h	; 7b18  ..;.D...........
	defb 005h,008h,004h,006h,0f4h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b28  ................
	defb 000h,000h,000h,084h,00bh,088h,01eh,014h,001h,000h,000h,000h,000h,000h,000h,000h	; 7b38  ................
	defb 000h,000h,084h,00bh,088h,000h,001h,000h,000h,000h,003h,002h,028h,00fh,006h,000h	; 7b48  ............(...
	defb 006h,004h,007h,004h,058h,002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b58  ....X...........
	defb 000h,000h,000h,005h,00ah,088h,028h,00fh,001h,000h,000h,000h,000h,000h,000h,000h	; 7b68  ......(.........
	defb 000h,000h,005h,00ah,088h,000h,001h,000h,000h,000h,004h,003h,032h,00ah,006h,001h	; 7b78  ............2...
	defb 005h,003h,00ah,005h,02ch,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b88  ....,...........
	defb 000h,000h,000h,0ech,00ah,022h,032h,00ah,001h,000h,000h,000h,000h,000h,000h,000h	; 7b98  ....."2.........
	defb 000h,000h,0ech,00ah,022h,000h,001h,000h,000h,000h,0f5h,0cdh,04dh,07ah,038h,004h	; 7ba8  ....".......Mz8.
	defb 0f1h,0f6h,0a0h,0c9h,0cdh,0c8h,079h,038h,004h,0f1h,0f6h,080h,0c9h,0f1h,097h,0c9h	; 7bb8  ......y8........
	defb 0ddh,021h,045h,07ah,021h,018h,040h,006h,008h,0cdh,0f3h,079h,037h,03fh,0fbh,0c8h	; 7bc8  .!Ez!.@....y7?..
	defb 0ddh,021h,049h,07ah,021h,01ch,040h,006h,004h,0cdh,0f3h,079h,037h,0fbh,0c0h,021h	; 7bd8  .!Iz!.@....y7..!
	defb 0f6h,07fh,01eh,001h,0cdh,014h,000h,0f6h,0ffh,0fbh,0c9h,011h,0c1h,0fch,00eh,000h	; 7be8  ................
	defb 01ah,0a7h,0fah,004h,07ah,079h,0cdh,029h,0b7h,0cch,0b7h,022h,0bbh,0b6h,0bbh,0b6h	; 7bf8  ....zy.)..."....
	defb 06bh,0bbh,0b6h,084h,0bbh,006h,066h,0bbh,0bbh,066h,0bbh,0b6h,083h,0bbh,008h,066h	; 7c08  k.....f..f.....f
	defb 012h,032h,022h,0bbh,066h,0bbh,066h,087h,0bbh,00dh,066h,0bbh,0bbh,0b6h,0bbh,0b6h	; 7c18  .2".f.f...f.....
	defb 0bbh,06bh,0bbh,061h,032h,022h,0b6h,083h,0bbh,002h,0b6h,06bh,084h,0bbh,002h,0b6h	; 7c28  .k.a2".....k....
	defb 06bh,083h,0bbh,001h,06bh,085h,0bbh,001h,0b6h,084h,0bbh,001h,06bh,085h,0bbh,00ah	; 7c38  k...k.......k...
	defb 022h,06bh,0bbh,06bh,066h,0bbh,0bbh,066h,0bbh,066h,083h,0bbh,008h,066h,012h,032h	; 7c48  "k.kf..f.f...f.2
	defb 0bbh,0b6h,0bbh,0bbh,066h,083h,0bbh,087h,022h,004h,021h,022h,022h,01bh,085h,0bbh	; 7c58  ....f...".!""...
	defb 002h,022h,021h,086h,0bbh,002h,023h,06bh,084h,0bbh,008h,06bh,0bbh,0bbh,0b6h,06bh	; 7c68  ."!...#k...k...k
	defb 0bbh,0bbh,0b6h,084h,0bbh,007h,06bh,0bbh,0b6h,0b1h,012h,022h,023h,089h,0bbh,004h	; 7c78  ......k...."#...
	defb 06bh,0bbh,0bbh,0b6h,084h,0bbh,00ah,06bh,0bbh,0bbh,0b6h,013h,032h,0bbh,0b6h,0bbh	; 7c88  k......k....2...
	defb 066h,083h,0bbh,002h,066h,066h,083h,0bbh,003h,066h,0bbh,06bh,084h,0bbh,001h,06bh	; 7c98  f...ff...f.k...k
	defb 088h,0bbh,001h,0b6h,083h,0bbh,006h,023h,06bh,06bh,0bbh,0bbh,0b6h,087h,0bbh,005h	; 7ca8  .......#kk......
	defb 0b6h,012h,022h,0b6h,06bh,086h,0bbh,087h,022h,015h,021h,022h,022h,017h,0cch,0b7h	; 7cb8  ..".k...".!""...
	defb 0cch,0b7h,0cch,022h,021h,0b7h,0cch,0b7h,0cch,0b7h,0cch,023h,036h,0bbh,066h,083h	; 7cc8  ..."!......#6.f.
	defb 0bbh,007h,06bh,0b6h,06bh,0bbh,06bh,0bbh,0bbh,083h,06bh,00bh,0bbh,0bbh,066h,0bbh	; 7cd8  ..k.k.k...k...f.
	defb 063h,033h,022h,023h,03bh,0bbh,06bh,083h,0bbh,011h,06bh,0b6h,06bh,0bbh,06bh,0bbh	; 7ce8  c3"#;.k...k.k.k.
	defb 0bbh,06bh,06bh,0bbh,06bh,0bbh,0bbh,0b6h,0b1h,063h,022h,090h,0bbh,002h,0b6h,06bh	; 7cf8  .kk.k....c"....k
	defb 084h,0bbh,004h,0b6h,06bh,0b6h,06bh,084h,0bbh,004h,0b6h,06bh,023h,036h,084h,0bbh	; 7d08  ....k.k....k#6..
	defb 01dh,06bh,06bh,0b6h,06bh,0bbh,06bh,0bbh,063h,033h,022h,0bbh,0bbh,0b6h,06bh,0bbh	; 7d18  .kk.k.k.c3"...k.
	defb 066h,0bbh,06bh,022h,022h,011h,022h,011h,022h,011h,021h,022h,022h,01bh,085h,0bbh	; 7d28  f.k"".".".!""...
	defb 002h,022h,021h,086h,011h,005h,022h,036h,0bbh,0bbh,06bh,087h,0bbh,001h,06bh,084h	; 7d38  ."!..."6..k...k.
	defb 0bbh,001h,06bh,083h,0bbh,008h,063h,013h,032h,022h,03bh,0bbh,0bbh,06bh,087h,0bbh	; 7d48  ..k...c.2";..k..
	defb 001h,06bh,083h,0bbh,008h,0b6h,06bh,0bbh,066h,0bbh,0b6h,013h,022h,091h,0bbh,005h	; 7d58  .k....k.f..."...
	defb 0b6h,06bh,0bbh,06bh,066h,084h,0bbh,00bh,066h,0b6h,0bbh,0b6h,06bh,0bbh,022h,036h	; 7d68  .k.kf...f...k."6
	defb 0bbh,0b6h,06bh,087h,0bbh,004h,06bh,063h,013h,032h,084h,0bbh,001h,06bh,083h,0bbh	; 7d78  ..k...kc.2...k..
	defb 012h,022h,022h,016h,011h,0cbh,011h,0cbh,011h,022h,022h,017h,0b7h,0cch,0b7h,0cch	; 7d88  .""......"".....
	defb 0b7h,032h,023h,086h,033h,010h,023h,026h,06bh,0bbh,0bbh,0b6h,0bbh,066h,0bbh,0b6h	; 7d98  .2#.3.#&k....f..
	defb 06bh,0bbh,0bbh,0b6h,0bbh,0b6h,085h,0bbh,005h,011h,032h,022h,023h,02bh,083h,0bbh	; 7da8  k.........2"#+..
	defb 001h,0b6h,083h,0bbh,01dh,0b6h,06bh,0bbh,0bbh,0b6h,0bbh,0b6h,0bbh,0b6h,06bh,0bbh	; 7db8  ......k.......k.
	defb 0bbh,061h,032h,022h,0bbh,0bbh,066h,0b6h,0bbh,0b6h,06bh,0bbh,0bbh,0b6h,06bh,0bbh	; 7dc8  .a2"..f...k...k.
	defb 06bh,066h,092h,0bbh,006h,023h,026h,06bh,0bbh,0bbh,0b6h,083h,0bbh,009h,0b6h,06bh	; 7dd8  kf...#&k.......k
	defb 0bbh,0bbh,0b6h,032h,022h,0bbh,0b6h,083h,0bbh,007h,0b6h,0bbh,0bbh,022h,022h,011h	; 7de8  ...2"........"".
	defb 01bh,083h,0bbh,004h,0b1h,022h,022h,01bh,085h,0bbh,003h,022h,023h,031h,085h,033h	; 7df8  .....""...."#1.3
	defb 005h,022h,03bh,0b6h,06bh,06bh,083h,0bbh,005h,0b6h,0bbh,0b6h,06bh,0b6h,083h,0bbh	; 7e08  .";.kk......k...
	defb 00bh,0b6h,0bbh,066h,0bbh,016h,0b1h,033h,032h,022h,03bh,066h,085h,0bbh,004h,0b6h	; 7e18  ...f...32";f....
	defb 0bbh,0b6h,06bh,084h,0bbh,00ah,0b6h,0bbh,0b6h,06bh,0b6h,0b6h,033h,032h,0b6h,06bh	; 7e28  ..k......k..32.k
	defb 084h,0bbh,004h,0b6h,06bh,0b6h,06bh,084h,0bbh,004h,0b6h,06bh,0bbh,066h,08ch,0bbh	; 7e38  ....k.k....k.f..
	defb 015h,066h,0bbh,022h,03bh,0b6h,06bh,0b6h,06bh,0bbh,0bbh,0b6h,06bh,0bbh,0bbh,0b6h	; 7e48  .f.";.k.k...k...
	defb 0b1h,033h,032h,0bbh,0bbh,066h,085h,0bbh,003h,022h,022h,016h,085h,011h,008h,022h	; 7e58  .32..f...""...."
	defb 023h,017h,0cch,0b7h,0cch,0b7h,0cch,083h,022h,001h,023h,084h,022h,002h,032h,016h	; 7e68  #.......".#.".2.
	defb 083h,0bbh,01bh,066h,0b6h,061h,066h,0b6h,06bh,0b6h,06bh,066h,0b6h,061h,066h,0bbh	; 7e78  ...f.af.k.kf.af.
	defb 0bbh,0b6h,011h,011h,013h,022h,032h,06bh,0bbh,0bbh,06bh,0bbh,0bbh,066h,087h,0bbh	; 7e88  ....."2k..k..f..
	defb 001h,066h,085h,0bbh,003h,066h,013h,022h,084h,0bbh,001h,0b6h,086h,0bbh,001h,06bh	; 7e98  .f...f.".......k
	defb 084h,0bbh,001h,066h,083h,0bbh,008h,066h,0bbh,06bh,0bbh,0bbh,0b6h,0bbh,066h,083h	; 7ea8  ...f...f.k....f.
	defb 0bbh,003h,066h,032h,06bh,085h,0bbh,001h,066h,086h,0bbh,002h,013h,022h,084h,0bbh	; 7eb8  ..f2k...f...."..
	defb 006h,0b6h,06bh,0bbh,066h,022h,022h,086h,011h,003h,022h,023h,01bh,085h,0bbh,089h	; 7ec8  ..k.f""..."#....
	defb 022h,01bh,031h,016h,066h,016h,036h,061h,061h,011h,061h,066h,061h,016h,036h,061h	; 7ed8  ".1.f.6aa.afa.6a
	defb 061h,011h,061h,066h,061h,0b1h,011h,032h,023h,022h,036h,0bbh,06bh,084h,0bbh,001h	; 7ee8  a.afa..2#"6.k...
	defb 066h,083h,0bbh,001h,066h,083h,0bbh,002h,066h,0b6h,083h,0bbh,006h,063h,032h,023h	; 7ef8  f...f...f....c2#
	defb 0bbh,0bbh,06bh,08ah,0bbh,007h,0b6h,0bbh,0bbh,011h,0bbh,0b6h,06bh,083h,0bbh,002h	; 7f08  ..k.........k...
	defb 06bh,0b6h,083h,0bbh,008h,0b6h,06bh,0bbh,011h,022h,036h,0bbh,06bh,084h,0bbh,00ch	; 7f18  k.....k.."6.k...
	defb 066h,0bbh,0bbh,06bh,0bbh,0b6h,032h,023h,06bh,0b6h,0bbh,06bh,084h,0bbh,004h,022h	; 7f28  f..k..2#k..k..."
	defb 022h,01bh,016h,083h,066h,009h,061h,022h,021h,07ch,0b7h,0cch,0b7h,0cch,0b7h,087h	; 7f38  "...f.a"!|......
	defb 022h,010h,032h,022h,013h,016h,011h,033h,013h,011h,012h,013h,013h,021h,013h,033h	; 7f48  ".2"...3.....!.3
	defb 013h,011h,083h,013h,001h,021h,083h,013h,004h,033h,022h,023h,063h,083h,0bbh,001h	; 7f58  .....!...3"#c...
	defb 066h,084h,0bbh,004h,066h,0bbh,0bbh,066h,084h,0bbh,006h,066h,0bbh,0bbh,031h,033h	; 7f68  f...f..f...f..13
	defb 022h,083h,0bbh,00ah,066h,0bbh,0bbh,066h,0bbh,0bbh,066h,0bbh,0bbh,066h,083h,0bbh	; 7f78  "...f..f..f..f..
	defb 002h,013h,01bh,083h,0bbh,001h,066h,084h,0bbh,001h,066h,083h,0bbh,008h,0b1h,031h	; 7f88  ......f...f....1
	defb 023h,06bh,066h,0bbh,0bbh,066h,084h,0bbh,006h,066h,0bbh,0bbh,061h,033h,022h,085h	; 7f98  #kf..f...f..a3".
	defb 0bbh,007h,066h,0bbh,0bbh,022h,022h,011h,016h,084h,066h,002h,022h,021h,086h,0bbh	; 7fa8  ..f..""...f."!..
	defb 001h,023h,083h,022h,001h,023h,084h,022h,020h,023h,033h,033h,022h,032h,033h,022h	; 7fb8  .#.".#." #33"23"
	defb 022h,032h,032h,023h,022h,032h,033h,022h,022h,032h,032h,023h,023h,032h,023h,022h	; 7fc8  "22#"23""22##2#"
	defb 022h,033h,0bbh,0b6h,0bbh,0bbh,0b6h,06bh,0b6h,08ah,0bbh,00bh,0b6h,0b6h,033h,013h	; 7fd8  "3.....k......3.
	defb 022h,0b6h,06bh,0bbh,0bbh,0b6h,06bh,084h,0bbh,00bh,0b6h,06bh,0bbh,0bbh,0b6h,06bh	; 7fe8  ".k...k....k...k
	defb 032h,033h,06bh,0b6h,06bh,086h,0bbh,00ah	; 7ff8  23k.k...
