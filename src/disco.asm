; ==========================================================================
; Rune Master III - lectura y grabacion de sectores (disco 1, sector 003, se ejecuta en C100)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c100


; ======================================================================
; CODIGO 0xc100..0xc148  (72 bytes)
; ======================================================================


v_avisos:		; Con acarreo, HL = a donde ir si falla el disco; sin el, que no avise
	jp pon_el_aviso_de_error		;c100   ; pon el aviso de error
v_lee:		; B sectores desde HL en DE; A = unidad, 0 la de ahora
	jp lee_directo		;c103   ; lee directo
v_escribe:
	jp escribe_sectores_2		;c106   ; escribe sectores 2
v_lee_en_otra_ranura:		; Igual, y C = ranura de la memoria
	jp lee_en_otra_ranura		;c109
v_escribe_desde_otra_ranura:
	jp escribe_sectores		;c10c   ; escribe sectores
v_elige_unidad:
	jp elige_unidad		;c10f   ; elige unidad
v_que_unidad:
	jp que_unidad		;c112   ; que unidad
v_reinicia_el_disco:
	jp reinicia_el_disco		;c115   ; reinicia el disco
v_que_unidades_hay:
	jp nada_3		;c118   ; nada 3
v_forma_del_disco:
	jp forma_del_disco		;c11b   ; forma del disco
v_sin_comprobacion:
	jp sin_comprobacion		;c11e   ; sin comprobacion
v_con_comprobacion:
	jp con_comprobacion		;c121   ; con comprobacion
v_ranura_de_ahora:
	jp que_ranura_hay		;c124   ; la de la pagina donde cae A
v_ranura_de_la_direccion:
	jp ranura_de_la_direccion		;c127   ; ranura de la direccion
v_copia_a_otra_ranura:
	jp copia_a_otra_ranura		;c12a   ; copia a otra ranura
v_copia_desde_otra_ranura:
	jp copia_desde_otra_ranura		;c12d   ; copia desde otra ranura
v_nada:
	jp nada_4		;c130   ; nada 4
v_al_dos:
	jp vacia_las_teclas		;c133   ; lee teclas hasta que no quede ninguna, tres veces seguidas
v_apaga_el_motor:
	jp para_el_motor		;c136   ; para el motor
v_nada_2:
	jp nada		;c139   ; nada
v_pone_una_ranura:
	jp pone_la_ranura_2		;c13c   ; A = ranura, H = pagina: lo que hace ENASLT, sin la BIOS
v_llama_a_otra_ranura:		; IY = ranura, IX = direccion. Con ella se llama a la musica
	jp llama_a_otra_ranura		;c13f   ; lo que hace CALSLT, con la ranura en IY
v_sector_de_paso:
	jp busca_la_RAM		;c142   ; en las cuatro paginas
v_sin_rutina:		; Apunta a donde solo hay ceros
	jp L_C647		;c145   ; a dice la unidad

; ----------------------------------------------------------------------
; DATOS la_fecha_89_10_13_pochi_13: La fecha: «89/10/13-pochi», 13 de octubre
;   de 1989
;   0xc148..0xc156  (14 bytes)
DATA_la_fecha_89_10_13_pochi_13:
	defb 038h,039h,02fh,031h,030h,02fh,031h,033h,02dh,070h,06fh,063h,068h,069h	; c148  89/10/13-pochi

; ======================================================================
; CODIGO 0xc156..0xc22a  (212 bytes)
; ======================================================================


pone_la_ranura_2:		; A = ranura, H = pagina: lo que hace ENASLT, sin la BIOS
	push hl			;c156
	push de			;c157
	push bc			;c158
	di			;c159   ; sin interrupciones mientras cambian las ranuras
	push af			;c15a
	ld b,h			;c15b
	ld h,a			;c15c   ; los dos bits de abajo de la ranura: la ranura
	and 003h		;c15d   ; la pagina, de la direccion que venga en H
	ld l,a			;c15f   ; la ranura, aqui
	ld a,h			;c160   ; los dos siguientes: la subranura
	rrca			;c161   ; entre 4
	rrca			;c162
	and 003h		;c163   ; y la subranura
	ld h,a			;c165
	ld a,b			;c166   ; la pagina, de los dos bits altos de la direccion
	rlca			;c167
	rlca			;c168
	and 003h		;c169   ; los dos bits de abajo
	inc a			;c16b
	ld b,a			;c16c
	ld a,0fch		;c16d   ; la mascara de los dos bits de esa pagina
	ld de,0fcc5h		;c16f   ; donde guarda la BIOS las subranuras
	jr pagina_siguiente		;c172   ; empieza a contar por la mascara
corre_dos_bits:
	rlca			;c174   ; una pagina mas: dos bits mas alla
	rlca			;c175
	add hl,hl			;c176
	add hl,hl			;c177
	inc de			;c178
pagina_siguiente:
	djnz corre_dos_bits		;c179   ; y el siguiente, hasta que no quede ninguno
	ld c,a			;c17b
	pop af			;c17c   ; quita la que hubiera en esa pagina
	ld b,a			;c17d
	bit 7,a		;c17e   ; no esta partida en cuatro
	jr z,pone_la_ranura		;c180
	ld a,(de)			;c182   ; la copia de la subranura elegida
	and c			;c183
	or h			;c184
	ld (de),a			;c185
	ld a,(0ffffh)		;c186   ; el registro de subranuras se lee al reves
	cpl			;c189   ; el registro de subranuras se lee al reves
	and c			;c18a
	or h			;c18b
	ld (0ffffh),a		;c18c   ; las subranuras
pone_la_ranura:
	in a,(0a8h)		;c18f   ; las ranuras de ahora
	and c			;c191   ; lo mismo en el registro de ranuras
	or l			;c192   ; y las ranuras
	out (0a8h),a		;c193   ; cambia las ranuras
	pop bc			;c195
	pop de			;c196
	pop hl			;c197
	ret			;c198
llama_a_otra_ranura:		; Lo que hace CALSLT, con la ranura en IY
	exx			;c199   ; los otros registros
	ex af,af'			;c19a   ; los otros registros
	push ix		;c19b   ; los registros del que llama, en los otros
	push ix		;c19d
	pop af			;c19f
	call que_ranura_hay		;c1a0   ; la de la pagina donde cae A
	push af			;c1a3   ; la guarda para despues
	push iy		;c1a4
	push ix		;c1a6
	pop hl			;c1a8
	pop af			;c1a9
	call pone_la_ranura_2		;c1aa   ; A = ranura, H = pagina: lo que hace ENASLT, sin la BIOS
	ex af,af'			;c1ad   ; los otros registros
	exx			;c1ae   ; los otros registros
	call salta_a_IX		;c1af   ; la rutina
	exx			;c1b2   ; los otros registros
	ex af,af'			;c1b3   ; los otros registros
	pop af			;c1b4
	pop hl			;c1b5
	call pone_la_ranura_2		;c1b6   ; y se repone la pagina
	ex af,af'			;c1b9   ; los otros registros
	exx			;c1ba   ; los otros registros
	ret			;c1bb
salta_a_IX:
	jp (ix)		;c1bc   ; salta ahi
que_ranura_hay:		; La de la pagina donde cae A
	rlca			;c1be   ; los dos bits altos dicen la pagina
	rlca			;c1bf
	and 003h		;c1c0   ; los dos bits de abajo
	ld b,a			;c1c2
	di			;c1c3   ; sin que se cuele una interrupcion en medio
	in a,(0a8h)		;c1c4   ; las ranuras de ahora
	inc b			;c1c6
	ld c,b			;c1c7
	jr su_ranura		;c1c8
corre_dos_bits_2:
	rrca			;c1ca   ; a su sitio
	rrca			;c1cb   ; la pagina, a los bits de abajo
su_ranura:
	djnz corre_dos_bits_2		;c1cc   ; corre la pagina que toca
	and 003h		;c1ce   ; la ranura
	ld e,a			;c1d0
	ld d,000h		;c1d1
	ld hl,0fcc1h		;c1d3   ; las ranuras, si llevan otras dentro
	add hl,de			;c1d6   ; a la entrada que toca
	ld a,(hl)			;c1d7
	and 080h		;c1d8   ; bit 7: lleva subranuras
	ld a,e			;c1da
	jr z,ya_esta		;c1db   ; no tiene subranuras
	inc hl			;c1dd   ; cuatro mas alla, lo que hay en ellas
	inc hl			;c1de   ; cuatro mas alla estan las subranuras
	inc hl			;c1df
	inc hl			;c1e0
	ld a,(hl)			;c1e1
	ld b,c			;c1e2
	jr su_subranura_2		;c1e3
corre_dos_bits_2_2:
	rrca			;c1e5   ; a su sitio
	rrca			;c1e6   ; la pagina, a los bits de abajo
su_subranura_2:
	djnz corre_dos_bits_2_2		;c1e7   ; corre hasta la pagina que toca
	and 003h		;c1e9   ; los dos bits de abajo
	rlca			;c1eb   ; a su sitio en el byte
	rlca			;c1ec
	or 080h		;c1ed   ; bit 7: con subranura
	or e			;c1ef   ; avisa de que hay subranura
ya_esta:
	ret			;c1f0
vacia_las_teclas:		; Lee teclas hasta que no quede ninguna, tres veces seguidas
	call guarda_los_registros		;c1f1   ; guarda los registros
llama_al_DOS:
	push af			;c1f4
	xor a			;c1f5
	ld (0c0e3h),a		;c1f6   ; si ha habido error
	call ganchos_del_disco		;c1f9   ; los ganchos de la interrupcion que quiere el disco
	pop af			;c1fc
	call 0f37dh		;c1fd   ; el DOS
	push af			;c200
	ld a,(0c0e3h)		;c201   ; si ha habido error
	or a			;c204   ; el salto de error lo habra cambiado
	jr nz,ha_fallado		;c205   ; ha saltado el error critico
	call ganchos_del_juego		;c207   ; y los del juego
	pop af			;c20a
	and a			;c20b   ; Z: ha ido bien
	ret			;c20c
ha_fallado:
	call repone_las_ranuras		;c20d   ; sus ranuras
	call ganchos_del_juego		;c210   ; ganchos del juego
	call limpia_los_errores		;c213   ; gancho del programa
	ld sp,(0c0ebh)		;c216   ; guardado: la pila
	ld a,(0c0e4h)		;c21a   ; guardado: A
	ld bc,(0c0e5h)		;c21d   ; guardado: BC
	ld de,(0c0e7h)		;c221   ; guardado: DE
	ld hl,(0c0e9h)		;c225   ; guardado: HL
	scf			;c228   ; C: ha fallado
	ret			;c229

; ----------------------------------------------------------------------
; DATOS la_direccion_que_se_le_da_al: La direccion que se le da al DOS para
;   los errores: C22C
;   0xc22a..0xc22c  (2 bytes)
DATA_la_direccion_que_se_le_da_al:
	defb 02ch,0c2h	; c22a

; ======================================================================
; CODIGO 0xc22c..0xc69a  (1134 bytes)
; ======================================================================


ha_fallado_el_disco:
	call 00000h		;c22c   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
	push af			;c22f   ; viene del DOS: C dice que error es
	ld a,(0c0e3h)		;c230
	or a			;c233
	jp nz,ha_fallado		;c234   ; ya se habia fallado
	push bc			;c237
	ld a,c			;c238   ; que error ha dado
	and 0feh		;c239   ; sin el bit de lectura o escritura
	ld c,001h		;c23b   ; 1: protegido
	jr z,avisa_y_reintenta		;c23d   ; 0: protegido
	inc c			;c23f
	cp 002h		;c240   ; 2: no esta el disco
	jr z,avisa_y_reintenta		;c242   ; que clase de error, de 1 a 4
	inc c			;c244
	cp 080h		;c245   ; de ahi en adelante, los datos
	jr c,avisa_y_reintenta		;c247
	inc c			;c249   ; 80 o mas: la tabla del disco
avisa_y_reintenta:
	ld a,c			;c24a
	pop bc			;c24b
	call 0c0e0h		;c24c   ; el aviso del programa
	ld (0c0e3h),a		;c24f
	ld c,004h		;c252   ; que lo vuelva a intentar
	pop af			;c254
	ret			;c255
guarda_los_registros:
	ld (0c0e4h),a		;c256   ; guardado: A
	ld (0c0e5h),bc		;c259   ; guardado: BC
	ld (0c0e7h),de		;c25d   ; guardado: DE
	ld (0c0e9h),hl		;c261   ; guardado: HL
	pop hl			;c264   ; la direccion a la que volver
	ld (0c0ebh),sp		;c265   ; guardado: la pila
	push hl			;c269
	ld hl,(0c0e9h)		;c26a   ; guardado: HL
	ret			;c26d
reintenta:
	ex af,af'			;c26e   ; los otros registros
	ld a,(0c0e3h)		;c26f   ; si ha habido error
	or a			;c272
	jr nz,el_disco_otra_vez		;c273   ; la vez anterior fallo
	ex af,af'			;c275   ; los otros registros
	ret			;c276
el_disco_otra_vez:
	ex af,af'			;c277   ; los otros registros
	push hl			;c278
	push de			;c279
	push bc			;c27a
	push af			;c27b
	call disco_nuevo		;c27c   ; olvida el disco que habia
	pop af			;c27f   ; sigue el mismo trabajo, con el dato siguiente
	push af			;c280
	call elige_la_unidad		;c281   ; y mira como es el que hay ahora
	pop af			;c284
	pop bc			;c285
	pop de			;c286
	pop hl			;c287
	ret			;c288
escribe_sectores:
	call guarda_los_registros		;c289   ; guarda los registros
	call reintenta		;c28c   ; reintenta
	ld (0c0d6h),a		;c28f   ; la unidad de disco
	ld a,b			;c292
	ld (0c0d8h),a		;c293   ; cuantos sectores quedan
	ld a,c			;c296
	ld (0c0d7h),a		;c297   ; en que ranura se deja
	ld (0c0dch),hl		;c29a   ; donde se deja
	ld (0c0dah),de		;c29d   ; el sector siguiente
un_trozo_de_escribir:
	ld a,001h		;c2a1   ; de uno en uno
	ld bc,(0c0d8h)		;c2a3   ; cuantos quedan
	cp c			;c2a7
	jr c,un_sector_o_dos		;c2a8   ; queda alguno
	ld a,c			;c2aa
un_sector_o_dos:
	ld (0c0d9h),a		;c2ab   ; cuantos se leen de una vez
	ld b,a			;c2ae
	sla b		;c2af
	ld c,000h		;c2b1
	ld de,busca_la_RAM		;c2b3   ; el sector pasa por aqui: el disco no ve todas las ranuras
	ld hl,(0c0dch)		;c2b6   ; donde se deja
	ld a,(0c0d7h)		;c2b9   ; en que ranura se deja
	call copia_desde_otra_ranura		;c2bc   ; copia desde otra ranura
	ld (0c0dch),hl		;c2bf   ; donde se deja
	ld bc,(0c0d8h)		;c2c2   ; cuantos sectores quedan
	ld de,(0c0dah)		;c2c6   ; el sector siguiente
	ld hl,busca_la_RAM		;c2ca
	ld a,(0c0d6h)		;c2cd   ; la unidad de disco
	call escribe_sin_mirar		;c2d0   ; escribe directo sin guardar
	ld hl,(0c0dah)		;c2d3   ; el siguiente
	ld bc,(0c0d9h)		;c2d6   ; cuantos se leen de una vez
	ld b,000h		;c2da
	add hl,bc			;c2dc   ; a la entrada que toca
	ld (0c0dah),hl		;c2dd   ; el sector siguiente
	ld a,(0c0d8h)		;c2e0   ; cuantos sectores quedan
	sub c			;c2e3   ; uno menos
	ld (0c0d8h),a		;c2e4   ; cuantos sectores quedan
	jp nz,un_trozo_de_escribir		;c2e7   ; quedan
	and a			;c2ea
	call limpia_los_errores		;c2eb   ; limpia los errores
	ret			;c2ee
lee_en_otra_ranura:
	call guarda_los_registros		;c2ef   ; reintenta
	call reintenta		;c2f2   ; una operacion mas
	ld (0c0d6h),a		;c2f5   ; la unidad de disco
	ld a,b			;c2f8
	ld (0c0d8h),a		;c2f9   ; cuantos sectores quedan
	ld a,c			;c2fc
	ld (0c0d7h),a		;c2fd   ; en que ranura se deja
	ld (0c0dch),de		;c300   ; donde se deja
	ld (0c0dah),hl		;c304   ; el sector siguiente
un_trozo_de_leer:
	call lee_un_sector		;c307   ; a su propia memoria
	ld bc,(0c0d8h)		;c30a   ; lo mismo al leer
	sla b		;c30e   ; 512 bytes por sector
	ld c,000h		;c310
	ld hl,busca_la_RAM		;c312
	ld de,(0c0dch)		;c315   ; donde se deja
	ld a,(0c0d7h)		;c319   ; en que ranura se deja
	call copia_a_otra_ranura		;c31c   ; y de ahi a donde sea
	ld (0c0dch),de		;c31f   ; donde se deja
	call al_sector_siguiente		;c323   ; al sector siguiente
	jp nz,un_trozo_de_leer		;c326   ; quedan
	and a			;c329
	call limpia_los_errores		;c32a   ; limpia los errores
	ret			;c32d
nada:
	ret			;c32e
lee_un_sector:
	ld a,001h		;c32f   ; de uno en uno
	ld bc,(0c0d8h)		;c331   ; cuantos quedan
	cp c			;c335
	jr c,un_sector_solo		;c336   ; queda alguno
	ld a,c			;c338
un_sector_solo:
	ld (0c0d9h),a		;c339   ; cuantos se leen de una vez
	ld b,a			;c33c
	ld de,busca_la_RAM		;c33d
	ld hl,(0c0dah)		;c340   ; el sector siguiente
	ld a,(0c0d6h)		;c343   ; la unidad de disco
	call lee_sin_mirar		;c346   ; lee directo sin guardar
	ret			;c349
al_sector_siguiente:
	ld hl,(0c0dah)		;c34a   ; por que sector iba
	ld bc,(0c0d9h)		;c34d
	ld b,000h		;c351
	add hl,bc			;c353
	ld (0c0dah),hl		;c354   ; el sector siguiente
	ld a,(0c0d8h)		;c357   ; cuantos sectores quedan
	sub c			;c35a   ; cuantos faltan
	ld (0c0d8h),a		;c35b   ; cuantos sectores quedan
	ret			;c35e
apunta_a_la_vram:
	ld hl,(0c0dch)		;c35f
	ld e,l			;c362
	res 7,e		;c363   ; bits 0 a 6 en el primer byte
	set 6,e		;c365   ; y para escribir
	add hl,hl			;c367   ; los tres de arriba, a R#14
	add hl,hl			;c368
	ld a,(0c0d7h)		;c369
	ld bc,(0c0fah)		;c36c
	inc c			;c370
	ld b,08eh		;c371   ; registro 14
	di			;c373
	out (c),h		;c374
	out (c),b		;c376
	out (c),a		;c378
	out (c),e		;c37a   ; el byte alto, para escribir
	dec c			;c37c
	ret			;c37d
lee_directo:
	call guarda_los_registros		;c37e   ; guarda los registros
	call reintenta		;c381   ; reintenta
	call lee_sin_mirar		;c384   ; el motor, en marcha
	call limpia_los_errores		;c387   ; pone los ganchos y para lo que haga falta
	ret			;c38a
lee_sin_mirar:
	ld (0c0d6h),a		;c38b   ; la unidad de disco
	push hl			;c38e
	push bc			;c38f
	ld c,01ah		;c390   ; adonde
	call llama_al_DOS		;c392   ; llama y mira el error
	pop hl			;c395
	pop de			;c396
	ld a,(0c0d6h)		;c397   ; la unidad de disco
	call unidad_o_la_de_ahora		;c39a   ; unidad o la de ahora
	ld l,a			;c39d   ; L es la unidad
	ld c,02fh		;c39e   ; funcion 2F: leer
	call llama_al_DOS		;c3a0   ; llama y mira el error
	and a			;c3a3   ; NC: bien
	ret			;c3a4
escribe_sectores_2:
	call guarda_los_registros		;c3a5   ; guarda los registros
	call reintenta		;c3a8   ; reintenta
	call escribe_sin_mirar		;c3ab   ; escribe sin mirar
	call limpia_los_errores		;c3ae   ; limpia los errores
	ret			;c3b1
escribe_sin_mirar:
	ld (0c0d6h),a		;c3b2   ; la unidad de disco
	ex de,hl			;c3b5   ; HL y DE al reves que al leer
	push hl			;c3b6
	push bc			;c3b7
	ld c,01ah		;c3b8   ; funcion 1A: de donde
	call llama_al_DOS		;c3ba   ; llama y mira el error
	pop hl			;c3bd
	pop de			;c3be
	ld a,(0c0d6h)		;c3bf   ; la unidad de disco
	call unidad_o_la_de_ahora		;c3c2   ; unidad o la de ahora
	ld l,a			;c3c5   ; L es la unidad
	ld c,030h		;c3c6   ; funcion 30: escribir
	call llama_al_DOS		;c3c8   ; llama y mira el error
	and a			;c3cb   ; Z: ha ido bien
	ret			;c3cc
reinicia_el_disco:
	call guarda_los_registros		;c3cd   ; guarda los registros
disco_nuevo:
	ld c,00dh		;c3d0   ; el disco puede ser otro
	call llama_al_DOS		;c3d2   ; llama y mira el error
	ld de,busca_la_RAM		;c3d5
	ld c,01ah		;c3d8   ; funcion 1A: a donde se lee
	call llama_al_DOS		;c3da   ; llama y mira el error
	ret			;c3dd
nada_3:
	ret			;c3de
elige_unidad:
	call guarda_los_registros		;c3df   ; guarda los registros
	ld (0c0d6h),a		;c3e2   ; la unidad de disco
	dec a			;c3e5   ; el DOS cuenta desde 0
	ld e,a			;c3e6
	ld c,00eh		;c3e7   ; funcion 0E: elige unidad
	call llama_al_DOS		;c3e9   ; llama y mira el error
	and a			;c3ec
	ret			;c3ed
que_unidad:
	call guarda_los_registros		;c3ee   ; guarda los registros
	ld c,019h		;c3f1   ; funcion 19: cual es
	call llama_al_DOS		;c3f3   ; llama y mira el error
	inc a			;c3f6   ; de 1 en adelante, que 0 es la de ahora
	ld (0c0d6h),a		;c3f7   ; la unidad de disco
	and a			;c3fa
	ret			;c3fb
con_comprobacion:
	call guarda_los_registros		;c3fc   ; guarda los registros
	ld e,0ffh		;c3ff   ; con comprobacion
	jr comprobar_o_no		;c401
sin_comprobacion:
	call guarda_los_registros		;c403   ; guarda los registros
	ld e,000h		;c406   ; sin ella
comprobar_o_no:
	ld c,02eh		;c408   ; funcion 2E: si se comprueba lo escrito
	call llama_al_DOS		;c40a   ; llama y mira el error
	ret			;c40d
forma_del_disco:
	call guarda_los_registros		;c40e   ; guarda los registros
elige_la_unidad:
	ld (0c0d6h),a		;c411   ; la unidad de disco
	ld e,a			;c414   ; la unidad
	ld c,01bh		;c415   ; FF si no se ha podido
	call llama_al_DOS		;c417   ; llama y mira el error
	cp 0ffh		;c41a   ; FF: no hay tal unidad
	ccf			;c41c   ; C: mal
	ret			;c41d
unidad_o_la_de_ahora:
	or a			;c41e   ; cero: la de ahora
	jr z,la_unidad_de_ahora		;c41f
	dec a			;c421   ; el DOS cuenta desde 0
	ret			;c422
la_unidad_de_ahora:
	push bc			;c423
	push de			;c424
	push hl			;c425
	ld c,019h		;c426   ; funcion 19: cual es
	call llama_al_DOS		;c428   ; llama y mira el error
	pop hl			;c42b
	pop de			;c42c   ; sigue el mismo trabajo, con el dato siguiente
	pop bc			;c42d
	ret			;c42e
pon_el_aviso_de_error:
	ld a,0c9h		;c42f   ; un RET, si no hay que avisar
	jr nc,pon_el_aviso		;c431
	ld a,0c3h		;c433   ; o un JP, si si
pon_el_aviso:
	ld (0c0e0h),a		;c435   ; el salto al aviso de cambio de disco
	ld (0c0e1h),hl		;c438   ; adonde salta ese aviso
	ld hl,(0c0deh)		;c43b   ; donde guarda el DOS la direccion de los errores
	di			;c43e   ; sin que se cuele una interrupcion en medio
	ld (hl),02ah		;c43f
	inc hl			;c441
	ld (hl),0c2h		;c442
	ld a,(0c0d0h)		;c444   ; unidad de disco
	or a			;c447   ; la primera vez se buscan las ranuras
	jr z,empieza_a_reintentar		;c448   ; ranura que se prueba es 0: por otro lado
	ld de,(0c0e7h)		;c44a   ; guardado: DE
	ld (0c22dh),de		;c44e   ; la rutina de error, a la suya
	call busca_la_RAM		;c452   ; y busca donde hay RAM
	xor a			;c455
	ld (0c0d0h),a		;c456   ; unidad de disco
	ld a,(0fcc1h)		;c459   ; si la ranura esta partida
	ld (0c0fbh),a		;c45c
	ld a,(0c0d3h)		;c45f   ; donde esta la RAM que se ve en la pagina 1
	ld (0c0fch),a		;c462
	ld hl,0fd9ah		;c465   ; guarda los ganchos que pusieron las ROM
	ld de,0c0efh		;c468
	ld bc,00005h		;c46b   ; 5 bytes
	ldir		;c46e   ; 5 bytes
	ld a,(0fcc1h)		;c470   ; si la ranura esta partida
	ld h,000h		;c473
	call pone_la_ranura_2		;c475   ; la BIOS, otra vez en la pagina 0
	ld hl,(00006h)		;c478   ; donde guarda la BIOS los puertos del VDP
	ld (0c0f9h),hl		;c47b
empieza_a_reintentar:
	ld hl,00003h		;c47e   ; bits 0 y 1: parar el motor y esperar
	ld (0c0edh),hl		;c481
	ld a,0ffh		;c484
	ld (0c0e3h),a		;c486   ; si ha habido error
repone_las_ranuras:
	ld a,(0c0fbh)		;c489
	ld h,000h		;c48c
	call pone_la_ranura_2		;c48e   ; la BIOS, en la pagina 0
	ld a,(0c0fch)		;c491
	ld h,040h		;c494
	call pone_la_ranura_2		;c496   ; y la memoria, en la 1
	ret			;c499   ; sigue el mismo trabajo, con el dato siguiente
copia_desde_otra_ranura:
	push hl			;c49a   ; IY, la ficha
	pop iy		;c49b   ; la ranura en la que se deja
	cp 0ffh		;c49d   ; FF: la de la RAM
	jr nz,copia_de_golpe		;c49f   ; FF: donde este la RAM
	ld a,h			;c4a1
	call ranura_de_la_direccion		;c4a2   ; ranura de la direccion
	jr copia_de_golpe		;c4a5   ; sigue el mismo trabajo, con el dato siguiente
copia_a_otra_ranura:
	push de			;c4a7
	pop iy		;c4a8
	cp 0ffh		;c4aa   ; FF: la de la RAM
	jr nz,copia_de_golpe		;c4ac
	ld a,d			;c4ae
	call ranura_de_la_direccion		;c4af   ; ranura de la direccion
copia_de_golpe:
	push hl			;c4b2
	push de			;c4b3   ; los registros que quiere `ldir`
	push bc			;c4b4
	push iy		;c4b5
	pop hl			;c4b7
	push hl			;c4b8
	push af			;c4b9
	ld a,h			;c4ba   ; la pagina de donde sale
	call que_ranura_hay		;c4bb   ; la que hay puesta en esa pagina
	ld (0c0d1h),a		;c4be   ; ranura de la musica
	pop af			;c4c1
	pop hl			;c4c2
	push hl			;c4c3
	call pone_la_ranura_2		;c4c4   ; pone la otra
	pop hl			;c4c7
	exx			;c4c8   ; los otros registros
	pop bc			;c4c9
	pop de			;c4ca
	pop hl			;c4cb
	ldir		;c4cc   ; y copia
	push hl			;c4ce
	push de			;c4cf
	exx			;c4d0   ; los otros registros
	ld a,(0c0d1h)		;c4d1   ; ranura de la musica
	call pone_la_ranura_2		;c4d4   ; A = ranura, H = pagina: lo que hace ENASLT, sin la BIOS
	pop de			;c4d7
	pop hl			;c4d8
	ret			;c4d9
para_el_motor:
	ld hl,(0c0edh)		;c4da
	ld a,l			;c4dd
	ld (0c0eeh),a		;c4de
	call limpia_los_errores		;c4e1   ; limpia los errores
	ld (0c0edh),hl		;c4e4
	ret			;c4e7
limpia_los_errores:
	push af			;c4e8
	push bc			;c4e9
	push de			;c4ea
	push hl			;c4eb
	ld a,(0c0eeh)		;c4ec
	push af			;c4ef
	call ganchos_del_disco		;c4f0   ; ganchos del disco
	pop af			;c4f3
	rrca			;c4f4   ; bit 0: parar el motor con la ROM del disco
	push af			;c4f5
	ld iy,(0f347h)		;c4f6
	ld ix,04029h		;c4fa
	call c,llama_a_otra_ranura		;c4fe   ; lo que hace CALSLT, con la ranura en IY
	pop af			;c501
	rrca			;c502   ; bit 1
	push af			;c503
	call c,un_segundo_de_espera		;c504   ; un segundo de espera
	pop af			;c507
	rrca			;c508   ; bit 2
	call c,ranura_propia_2		;c509   ; ranura propia 2
	call ganchos_del_juego		;c50c   ; y al salir, los del juego
	pop hl			;c50f
	pop de			;c510
	pop bc			;c511
	pop af			;c512
	ret			;c513
un_segundo_de_espera:
	ld h,03ch		;c514   ; espera un segundo antes de apagar el motor
	inc h			;c516   ; sesenta cuadros
ranura_propia:
	dec h			;c517
	ret z			;c518
	call espera_la_interrupcion		;c519   ; espera la interrupcion
	halt			;c51c   ; un cuadro
	jr ranura_propia		;c51d
ranura_propia_2:
	ld b,0f0h		;c51f   ; 240 vueltas del reloj del disco
ranura_propia_3:
	push bc			;c521
	call la_guarda		;c522   ; la guarda
	call 0fd9ah		;c525   ; BIOS HOOKS - System hooks
	call 0fd9fh		;c528
	pop bc			;c52b
	djnz ranura_propia_3		;c52c   ; y el siguiente, hasta que no quede ninguno
	ret			;c52e
la_guarda:
	ld bc,(0c0fah)		;c52f
	inc c			;c533   ; el puerto de los registros: el de datos mas uno
	ld b,081h		;c534
	ld a,(0f3e0h)		;c536   ; copia del registro 1 del VDP
	and 0dfh		;c539   ; sin interrupcion de cuadro mientras se espera
	di			;c53b   ; sin que se cuele una interrupcion en medio
	out (c),a		;c53c
	out (c),b		;c53e
	ret			;c540
espera_la_interrupcion:
	ld bc,(0c0fah)		;c541
	inc c			;c545   ; el puerto de los registros: el de datos mas uno
	ld b,081h		;c546   ; registro 1
	ld a,(0f3e0h)		;c548   ; la copia de R#1
	or 020h		;c54b   ; con interrupcion de cuadro
	di			;c54d   ; sin que se cuele una interrupcion en medio
	out (c),a		;c54e
	out (c),b		;c550
	ld (0f3e0h),a		;c552   ; la copia de R#1
	ld a,(0f3dfh)		;c555   ; la copia de R#0
	and 0cfh		;c558
	ld (0f3dfh),a		;c55a   ; copia del registro 0
	out (c),a		;c55d
	ld a,080h		;c55f   ; registro 0: modo de pantalla
	out (c),a		;c561
	ei			;c563   ; ya puede haber interrupciones
	ret			;c564
ganchos_del_juego:
	ex af,af'			;c565   ; los otros registros
	exx			;c566   ; los otros registros
	ld hl,0c0f4h		;c567
	jr cambia_el_gancho		;c56a   ; el del programa
ganchos_del_disco:
	ex af,af'			;c56c   ; los otros registros
	exx			;c56d   ; guarda los del juego
	ld hl,0fd9ah		;c56e   ; H.KEYI, el gancho de la interrupcion
	ld de,0c0f4h		;c571
	ld bc,00005h		;c574   ; cinco bytes
	ldir		;c577   ; 8 bytes
	ld hl,0c0efh		;c579
cambia_el_gancho:
	ld de,0fd9ah		;c57c   ; gancho de la interrupcion
	ld bc,00005h		;c57f   ; cinco bytes
	di			;c582   ; sin que se cuele una interrupcion en medio
	ldir		;c583   ; copia 5 bytes
	exx			;c585   ; sin tocar ningun registro
	ex af,af'			;c586   ; los otros registros
	ret			;c587
ranura_de_la_direccion:
	cp 040h		;c588   ; pagina 0
	jr c,fin_de_la_copia		;c58a   ; pagina 0
	cp 080h		;c58c   ; pagina 1
	jr c,pagina_1		;c58e   ; pagina 1
	cp 0c0h		;c590   ; pagina 2
	jr c,pagina_2		;c592   ; pagina 2
	ld a,(0c0d5h)		;c594   ; la ranura de la pagina 3
	ret			;c597
pagina_2:
	ld a,(0c0d4h)		;c598   ; la ranura de la pagina 2
	ret			;c59b
pagina_1:
	ld a,(0c0d3h)		;c59c   ; donde esta la RAM que se ve en la pagina 1
	ret			;c59f
fin_de_la_copia:
	ld a,(0c0d2h)		;c5a0   ; donde esta la RAM que se ve en la pagina 0
	ret			;c5a3
nada_4:
	ret			;c5a4
busca_la_RAM:		; En las cuatro paginas
	ld a,000h		;c5a5
	call ram_en_la_pagina		;c5a7   ; ram en la pagina
	ld (0c0d2h),a		;c5aa   ; donde esta la RAM que se ve en la pagina 0
	ld a,040h		;c5ad
	call ram_en_la_pagina		;c5af   ; ram en la pagina
	ld (0c0d3h),a		;c5b2   ; donde esta la RAM que se ve en la pagina 1
	ld a,080h		;c5b5   ; las otras dos ya las puso el DOS
	call que_ranura_hay		;c5b7   ; la de la pagina donde cae A
	ld (0c0d4h),a		;c5ba   ; la ranura de la pagina 2
	ld a,0c0h		;c5bd
	call que_ranura_hay		;c5bf   ; la de la pagina donde cae A
	ld (0c0d5h),a		;c5c2   ; la ranura de la pagina 3
	and a			;c5c5   ; sin carry: las cuatro
	ret			;c5c6
ram_en_la_pagina:
	ld (0c0d1h),a		;c5c7   ; ranura de la musica
	call que_ranura_hay		;c5ca   ; la de ahora, para volver a ponerla
	push af			;c5cd   ; se guarda la ranura que habia
	ld a,00fh		;c5ce   ; de la 3-3 hacia atras
	ld (0c0d0h),a		;c5d0   ; unidad de disco
sin_partir:
	call lleva_subranuras		;c5d3   ; lleva subranuras
	jr c,corre_dos_bits_3		;c5d6
	call es_RAM		;c5d8   ; se puede escribir?
	jr nc,su_subranura		;c5db
corre_dos_bits_3:
	ld a,(0c0d0h)		;c5dd   ; unidad de disco
	and 00fh		;c5e0   ; la siguiente
	dec a			;c5e2   ; la ranura anterior
	ld (0c0d0h),a		;c5e3   ; unidad de disco
	jp p,sin_partir		;c5e6   ; sin partir
su_subranura:
	pop af			;c5e9
	ld hl,(0c0d0h)		;c5ea   ; unidad de disco
	call pone_la_ranura_2		;c5ed   ; A = ranura, H = pagina: lo que hace ENASLT, sin la BIOS
	ld a,(0c0d0h)		;c5f0   ; unidad de disco
	ret			;c5f3   ; la ranura encontrada
lleva_subranuras:
	ld a,(0c0d0h)		;c5f4   ; unidad de disco
	ld c,a			;c5f7
	and 003h		;c5f8   ; la ranura
	ld e,a			;c5fa
	ld d,000h		;c5fb
	ld hl,0fcc1h		;c5fd   ; las ranuras, si llevan otras dentro
	add hl,de			;c600   ; a la entrada que toca
	or (hl)			;c601   ; el bit 7 dice si esta partida
	jp p,ranura_sin_partir		;c602   ; no lleva subranuras
	ld a,c			;c605
	or 080h		;c606   ; bit 7: si
esta_vale:
	ld (0c0d0h),a		;c608   ; unidad de disco
	and a			;c60b
	ret			;c60c
ranura_sin_partir:
	ld a,c			;c60d
	cp 004h		;c60e   ; solo existe la subranura 0
	jr c,esta_vale		;c610   ; la 0 vale siempre
	scf			;c612   ; las demas no existen
	ret			;c613
es_RAM:
	ld hl,(0c0d0h)		;c614   ; unidad de disco
	ld l,000h		;c617   ; la pone un momento
	push hl			;c619
	ld a,(0c0d0h)		;c61a   ; unidad de disco
	call pone_la_ranura_2		;c61d   ; A = ranura, H = pagina: lo que hace ENASLT, sin la BIOS
	pop hl			;c620   ; las letras AB son de un cartucho
	ld a,(hl)			;c621
	cp 041h		;c622   ; AB: es un cartucho, ni tocarlo
	jr nz,prueba_a_escribir		;c624
	inc hl			;c626
	ld a,(hl)			;c627
	cp 042h		;c628
	jr z,no_es_ram		;c62a
	dec hl			;c62c
prueba_a_escribir:
	ld b,004h		;c62d   ; a saltos de 4 KB
prueba_un_byte:
	ld a,(hl)			;c62f
	cpl			;c630   ; lo escribe del reves
	ld (hl),a			;c631
	ld d,(hl)			;c632
	cpl			;c633   ; y se deja como estaba
	ld (hl),a			;c634
	ld e,(hl)			;c635   ; sigue el mismo trabajo, con el dato siguiente
	cp e			;c636   ; ha cambiado?
	jr nz,no_es_ram		;c637   ; no cambia: no es RAM
	cpl			;c639
	cp d			;c63a
	jr nz,no_es_ram		;c63b
	ld a,h			;c63d
	add a,010h		;c63e   ; 4 KB mas alla
	ld h,a			;c640
	djnz prueba_un_byte		;c641   ; y el siguiente, hasta que no quede ninguno
	and a			;c643   ; NC: si lo es
	ret			;c644
no_es_ram:
	scf			;c645   ; C: no
	ret			;c646
L_C647:
	or a			;c647   ; lo que sigue sobra: es un trozo repetido de mas arriba, al grabar los sectores
	jr z,L_C67E		;c648
	ld de,(0c0e7h)		;c64a   ; guardado: DE
	ld (0c22dh),de		;c64e   ; la rutina de error
	call busca_la_RAM		;c652   ; en las cuatro paginas
	xor a			;c655
	ld (0c0d0h),a		;c656
	ld a,(0fcc1h)		;c659   ; la ranura de la BIOS
	ld (0c0fbh),a		;c65c
	ld a,(0c0d3h)		;c65f   ; la ranura de la RAM de la pagina 1
	ld (0c0fch),a		;c662
	ld hl,0fd9ah		;c665   ; el gancho de la interrupcion, guardado
	ld de,0c0efh		;c668
	ld bc,00005h		;c66b   ; 5 bytes
	ldir		;c66e   ; 5 bytes
	ld a,(0fcc1h)		;c670   ; la ranura de la BIOS
	ld h,000h		;c673
	call pone_la_ranura_2		;c675
	ld hl,(00006h)		;c678   ; puerto del VDP para leer
	ld (0c0f9h),hl		;c67b
L_C67E:
	ld hl,00003h		;c67e
	ld (0c0edh),hl		;c681
	ld a,0ffh		;c684   ; marca de que hay error por mirar
	ld (0c0e3h),a		;c686   ; si ha habido error
	ld a,(0c0fbh)		;c689   ; las ranuras, como estaban
	ld h,000h		;c68c
	call pone_la_ranura_2		;c68e   ; sigue el mismo trabajo, con el dato siguiente
	ld a,(0c0fch)		;c691
	ld h,040h		;c694
	call pone_la_ranura_2		;c696
	ret			;c699

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   otro trozo de este mismo programa
;   0xc69a..0xc700  (102 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 0e5h,0fdh,0e1h,0feh,0ffh,020h,011h,07ch,0cdh,088h,0c5h,018h,00bh,0d5h,0fdh,0e1h	; c69a  ..... .|........
	defb 0feh,0ffh,020h,004h,07ah,0cdh,088h,0c5h,0e5h,0d5h,0c5h,0fdh,0e5h,0e1h,0e5h,0f5h	; c6aa  .. .z...........
	defb 07ch,0cdh,0beh,0c1h,032h,0d1h,0c0h,0f1h,0e1h,0e5h,0cdh,056h,0c1h,0e1h,0d9h,0c1h	; c6ba  |...2......V....
	defb 0d1h,0e1h,0edh,0b0h,0e5h,0d5h,0d9h,03ah,0d1h,0c0h,0cdh,056h,0c1h,0d1h,0e1h,0c9h	; c6ca  .......:...V....
	defb 02ah,0edh,0c0h,07dh,032h,0eeh,0c0h,0cdh,0e8h,0c4h,022h,0edh,0c0h,0c9h,0f5h,0c5h	; c6da  *..}2.....".....
	defb 0d5h,0e5h,03ah,0eeh,0c0h,0f5h,0cdh,06ch,0c5h,0f1h,00fh,0f5h,0fdh,02ah,047h,0f3h	; c6ea  ..:....l.....*G.
	defb 0ddh,021h,029h,040h,0dch,099h	; c6fa
