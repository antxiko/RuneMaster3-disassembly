; ==========================================================================
; Rune Master III - biblioteca (disco 1, sector 008, se ejecuta en C800)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c800


; ======================================================================
; CODIGO 0xc800..0xcf37  (1847 bytes)
; ======================================================================


v_apaga_el_barrido:		; Quita la interrupcion de cuadro en R#1
	jp apaga_el_barrido		;c800
v_enciende_el_barrido:		; La vuelve a poner
	jp enciende_el_barrido		;c803
v_orden:		; Da al VDP la orden de 15 bytes de HL
	jp orden		;c806   ; quince bytes de HL a R#32 y siguientes
v_espera_orden:		; Espera a que el VDP acabe la orden
	jp espera_orden		;c809
v_lee_sectores:		; B sectores desde el HL, a 8000
	jp lee_sectores		;c80c   ; B sectores desde el HL, a 8000
v_borra_el_cuadro:		; Limpia el cuadro de texto
	jp borra_el_cuadro		;c80f
v_a_la_vram:		; BC bytes de HL a la VRAM, DE; primera mitad
	jp a_la_vram		;c812
v_a_la_vram_alta:		; Igual, a la segunda mitad (10000 en adelante)
	jp a_la_vram_alta		;c815
v_de_la_vram:		; BC bytes de la VRAM a la memoria
	jp de_la_vram		;c818
v_de_la_vram_alta:		; Igual, desde la segunda mitad
	jp de_la_vram_alta		;c81b
v_apunta_para_leer:		; Prepara la VRAM para leer desde HL
	jp apunta_para_leer		;c81e
v_suelta:		; Descomprime HL en la VRAM, DE; primera mitad
	jp suelta		;c821
v_suelta_alta:		; Descomprime en la segunda mitad
	jp suelta_alta		;c824
v_apunta_para_escribir:		; Prepara la VRAM para escribir desde HL
	jp apunta_para_escribir		;c827
v_mira_los_mandos:		; Deja en CF48 lo apretado y en CF49 lo recien apretado
	jp mira_los_mandos		;c82a   ; bits
v_funde_a_negro:		; Baja los colores de HL hasta el negro
	jp funde_a_negro		;c82d   ; diez y siete pasos, uno cada cuatro cuadros
v_sube_los_colores:		; Sube los colores desde lo que haya hasta los de HL
	jp sube_los_colores		;c830
v_pone_colores:		; Pone de golpe los 32 bytes de colores de HL
	jp pone_colores		;c833
v_colores_al_vdp:		; Pasa al VDP los colores de D670
	jp colores_al_vdp		;c836
v_espera_cuadros:		; Espera: A vale 256 menos los cuadros
	jp espera_cuadros		;c839
v_pinta_la_ventana:		; Pinta las 7 por 7 baldosas de D6B0
	jp pinta_la_ventana		;c83c   ; siete por siete baldosas de D6B0, en una pagina que no se ve
v_lee_la_ventana:		; Trae del mapa las 7 por 7 casillas de alrededor de HL
	jp lee_la_ventana		;c83f
v_divide_corto:		; L entre H: queda el cociente en L y el resto en H
	jp divide_corto		;c842
v_divide:		; HL entre DE: cociente en HL, resto en DE
	jp divide		;c845
v_multiplica:		; HL por DE
	jp multiplica		;c848
v_multiplica_corto:		; A por L, en DE
	jp multiplica_corto		;c84b
v_azar:		; Un numero al azar de 0 a 255, en A
	jp azar		;c84e
v_escribe:		; Escribe el texto de HL en el cuadro
	jp escribe		;c851   ; dentro del texto
v_escribe_en:		; Escribe el texto de HL en la columna E y la linea D
	jp escribe_en		;c854
v_cortina_de_lado:		; Pasa la ventana de la derecha, columna a columna
	jp cortina_de_lado		;c857   ; trae el dibujo preparado de la ventana estrecha, de dentro afuera
v_cortina:		; Pasa el dibujo que hay preparado a la ventana grande
	jp cortina_grande		;c85a
v_ram_en_la_pagina_0:		; Pone la RAM donde esta la BIOS
	jp ram_en_la_pagina_0		;c85d
v_bios_en_la_pagina_0:		; Vuelve a poner la BIOS
	jp bios_en_la_pagina_0		;c860
v_contesta:		; Da por contestado el si o no
	jp contesta		;c863
v_de_la_lista:		; HL = la entrada A de la lista de direcciones DE
	jp de_la_lista		;c866
v_salta_a_hl:		; Para llamar a la rutina que diga HL
	jp salta_a_hl		;c869   ; se llama aqui para saltar a donde diga HL
v_es_el_ordenador:		; Con acarreo si el que juega ahora lo lleva el ordenador
	jp es_el_ordenador		;c86c
v_pausa_del_ordenador:		; Los 30 cuadros que el ordenador espera antes de contestar
	jp pausa_del_ordenador		;c86f
v_suena:		; Toca lo que diga A y, si es musica, la apunta
	jp suena		;c872   ; toca lo que diga A y, si es musica, la apunta en CF37
salta_a_hl:		; Se llama aqui para saltar a donde diga HL
	jp (hl)			;c875   ; salta ahi
suena:		; Toca lo que diga A y, si es musica, la apunta en CF37
	cp 007h		;c876   ; las musicas del mapa son las menores de 7
	jr c,L_C87D		;c878
	jp 00fc3h		;c87a   ; un efecto: se toca y ya esta
L_C87D:
	ld (0cf37h),a		;c87d   ; la musica que habra que volver a poner al acabar
	jp 00fc3h		;c880   ; toca lo que diga A
lee_sectores:		; B sectores desde el HL, a 8000. Si falla, insiste
	ld (0cfaeh),hl		;c883   ; apunta el sector, por si hay que repetir
	ld a,b			;c886
	ld (0cfb0h),a		;c887   ; cuantos sectores
	call bios_en_la_pagina_0		;c88a   ; el disco necesita la BIOS
L_C88D:
	ld hl,(0cfaeh)		;c88d   ; el sector que se lee
	ld a,(0cfb0h)		;c890   ; cuantos sectores
	ld b,a			;c893
	ld de,08000h		;c894   ; a 8000
	xor a			;c897   ; la unidad de ahora
	call 0c103h		;c898   ; lee B sectores desde el HL en DE
	jr c,L_C88D		;c89b   ; si falla, otra vez, sin fin
	jp ram_en_la_pagina_0		;c89d
apaga_el_barrido:
	ld a,(0f3e0h)		;c8a0   ; copia del registro 1 del VDP
	and 0dfh		;c8a3   ; bit 5: la interrupcion de cuadro
	jr escribe_r1		;c8a5
enciende_el_barrido:
	ld a,(0f3e0h)		;c8a7   ; copia del registro 1 del VDP
	or 020h		;c8aa   ; bit 5: la interrupcion de cuadro
	jr escribe_r1		;c8ac
escribe_r1:
	ld e,081h		;c8ae   ; registro 1
	ld (0f3e0h),a		;c8b0   ; copia del registro 1 del VDP
L_C8B3:
	di			;c8b3
	ld bc,(00007h)		;c8b4   ; puerto de escritura del VDP
	inc c			;c8b8   ; el puerto de los registros
	out (c),a		;c8b9   ; el valor
	out (c),e		;c8bb   ; y a que registro
	ei			;c8bd
	ret			;c8be
escribe_r8:		; Nadie la llama
	ld (0ffe7h),a		;c8bf   ; la copia de R#8
	ld e,088h		;c8c2   ; registro 8
	jp L_C8B3		;c8c4
orden:		; Quince bytes de HL a R#32 y siguientes: de donde, a donde, cuanto y que hacer
	call espera_orden		;c8c7   ; la orden anterior puede seguir en marcha
	di			;c8ca
	ld a,020h		;c8cb   ; desde el registro 32
	out (c),a		;c8cd
	ld a,091h		;c8cf   ; registro 17: a cual se escribe, y que pase solo al siguiente
	out (c),a		;c8d1
	ei			;c8d3
	inc c			;c8d4   ; dos puertos mas alla: el de escribir registros seguidos
	inc c			;c8d5
	ld b,00fh		;c8d6   ; la orden entera
	otir		;c8d8   ; cada byte va a su registro
	ret			;c8da
espera_orden:
	ld bc,(00007h)		;c8db   ; el puerto de lectura del VDP
	inc c			;c8df
L_C8E0:
	di			;c8e0
	ld b,002h		;c8e1   ; estado 2
	out (c),b		;c8e3   ; estado 2: donde esta el bit de orden en marcha
	ld b,08fh		;c8e5   ; registro 15: que estado se lee
	out (c),b		;c8e7
	in a,(c)		;c8e9
	ld b,000h		;c8eb   ; estado 0
	out (c),b		;c8ed   ; deja puesto el estado 0, el que mira la interrupcion
	ld b,08fh		;c8ef   ; registro 15: que estado se lee
	out (c),b		;c8f1
	and 001h		;c8f3   ; bit 0: el VDP sigue con la orden
	ei			;c8f5
	ret z			;c8f6
	jr L_C8E0		;c8f7   ; otra vez
a_la_vram:
	xor a			;c8f9   ; primera mitad de la VRAM
	jr copia_a_la_vram		;c8fa
a_la_vram_alta:
	ld a,004h		;c8fc   ; segunda mitad: el bit 16 de la direccion
copia_a_la_vram:
	ld (0cf38h),a		;c8fe   ; que mitad de la VRAM
	push bc			;c901
	push hl			;c902
	ld bc,(00007h)		;c903   ; el bit 14 y el 15 de la direccion
	inc c			;c907
	ld a,d			;c908
	rlca			;c909
	rlca			;c90a
	and 003h		;c90b   ; los dos bits altos de la direccion
	ld l,a			;c90d
	ld a,(0cf38h)		;c90e   ; que mitad de la VRAM
	or l			;c911
	di			;c912
	out (c),a		;c913
	ld a,08eh		;c915   ; registro 14
	out (c),a		;c917
	out (c),e		;c919
	ld a,d			;c91b
	and 03fh		;c91c
	or 040h		;c91e   ; bit 6: para escribir
	out (c),a		;c920   ; y la direccion ya esta puesta
	ei			;c922
	dec c			;c923
	pop hl			;c924
	pop de			;c925   ; los bytes, de 256 en 256
	ld b,e			;c926
	inc b			;c927
	dec b			;c928   ; si no hay un resto, no hace falta la vuelta de mas
	jr z,L_C92C		;c929
	inc d			;c92b
L_C92C:
	otir		;c92c   ; el dato va por HL
	dec d			;c92e
	jr nz,L_C92C		;c92f
	ret			;c931
de_la_vram:
	xor a			;c932
	jr copia_de_la_vram		;c933
de_la_vram_alta:
	ld a,004h		;c935
copia_de_la_vram:
	ld (0cf38h),a		;c937   ; que mitad de la VRAM
	push bc			;c93a   ; la VRAM, lista para leer
	call apunta_para_leer		;c93b
	ex de,hl			;c93e   ; ahora, los bytes
	pop de			;c93f
	ld b,e			;c940
	inc b			;c941
	dec b			;c942
	jr z,L_C946		;c943
	inc d			;c945
L_C946:
	inir		;c946   ; de la VRAM a la memoria
	dec d			;c948
	jr nz,L_C946		;c949
	ret			;c94b
apunta_para_leer:
	di			;c94c   ; sin interrupciones entre los dos bytes
	nop			;c94d
	ld bc,(00007h)		;c94e   ; puerto de escritura del VDP
	inc c			;c952
	ld a,h			;c953
	rlca			;c954   ; los dos bits altos, a R#14
	rlca			;c955
	and 003h		;c956
	exx			;c958
	ld hl,0cf38h		;c959   ; que mitad de la VRAM
	or (hl)			;c95c   ; CF38: 0 la primera mitad, 4 la segunda
	exx			;c95d
	out (c),a		;c95e
	ld a,08eh		;c960   ; registro 14: los bits altos de la direccion
	out (c),a		;c962
	out (c),l		;c964
	ld a,h			;c966
	and 03fh		;c967   ; sin el bit 6: para leer
	out (c),a		;c969
	dec c			;c96b
	nop			;c96c
	ei			;c96d
	ret			;c96e
suelta:
	xor a			;c96f
	jr descomprime		;c970
suelta_alta:
	ld a,004h		;c972
descomprime:		; Lo comprimido: 80 a FF, uno repetido; 01 a 7F, otros tantos tal cual; 00, final
	ld (0cf38h),a		;c974   ; que mitad de la VRAM
	ex de,hl			;c977
	call apunta_para_escribir		;c978
	ex de,hl			;c97b
L_C97C:
	ld a,(hl)			;c97c
	or a			;c97d   ; un 00 acaba
	ret z			;c97e   ; no hay mas
	jp p,L_C98F		;c97f   ; el bit 7 dice si es una repeticion
	and 07fh		;c982   ; cuantas veces
	ld b,a			;c984
	inc hl			;c985   ; el byte que se repite
	ld a,(hl)			;c986
L_C987:
	out (c),a		;c987   ; el mismo byte, B veces
	djnz L_C987		;c989
	inc hl			;c98b   ; y sigue con el codigo siguiente
	jp L_C97C		;c98c
L_C98F:
	ld b,a			;c98f   ; cuantos van tal cual
	inc hl			;c990
	otir		;c991   ; de la memoria a la VRAM
	jp L_C97C		;c993   ; y sigue con el codigo siguiente
apunta_para_escribir:
	di			;c996
	nop			;c997
	ld bc,(00007h)		;c998   ; puerto de escritura del VDP
	inc c			;c99c
	ld a,h			;c99d
	rlca			;c99e
	rlca			;c99f
	and 003h		;c9a0
	exx			;c9a2
	ld hl,0cf38h		;c9a3   ; CF38: 0 la primera mitad, 4 la segunda
	or (hl)			;c9a6
	exx			;c9a7
	out (c),a		;c9a8
	ld a,08eh		;c9aa   ; registro 14: los bits altos de la direccion
	out (c),a		;c9ac
	out (c),l		;c9ae
	ld a,h			;c9b0
	and 03fh		;c9b1
	or 040h		;c9b3   ; bit 6: para escribir
	out (c),a		;c9b5
	dec c			;c9b7
	nop			;c9b8
	ei			;c9b9
	ret			;c9ba
mira_los_mandos:		; Bits: 0 arriba, 1 abajo, 2 izquierda, 3 derecha, 4 la barra, 5 SHIFT, 6 F1, 7 F2
	ld a,(0cf48h)		;c9bb   ; para saber que ha cambiado
	ld (0cf4ah),a		;c9be   ; lo que habia en el cuadro anterior
	ld a,00fh		;c9c1   ; registro 15 del PSG: que lea el mando 1
	ld e,08fh		;c9c3
	call escribe_el_psg		;c9c5
	ld a,00eh		;c9c8   ; registro 14: el mando
	call lee_el_psg		;c9ca
	cpl			;c9cd   ; vienen al reves: 0 es apretado
	and 03fh		;c9ce
	ld (0cf48h),a		;c9d0   ; lo del mando se queda; lo del teclado se le suma
	ld a,008h		;c9d3   ; fila 8: la barra y las flechas
	call lee_una_fila		;c9d5
	cpl			;c9d8
	ld hl,0cf49h		;c9d9   ; lo que se acaba de apretar
	bit 5,a		;c9dc   ; flecha arriba
	jr z,L_C9E2		;c9de
	set 0,(hl)		;c9e0   ; arriba
L_C9E2:
	bit 6,a		;c9e2   ; flecha abajo
	jr z,L_C9E8		;c9e4
	set 1,(hl)		;c9e6   ; abajo
L_C9E8:
	bit 4,a		;c9e8   ; flecha izquierda
	jr z,L_C9EE		;c9ea
	set 2,(hl)		;c9ec   ; izquierda
L_C9EE:
	bit 7,a		;c9ee   ; flecha derecha
	jr z,L_C9F4		;c9f0
	set 3,(hl)		;c9f2   ; derecha
L_C9F4:
	bit 0,a		;c9f4   ; la barra
	jr z,L_C9FA		;c9f6
	set 4,(hl)		;c9f8   ; el primer boton
L_C9FA:
	ld a,006h		;c9fa   ; fila 6: SHIFT y las teclas de funcion
	call lee_una_fila		;c9fc
	bit 0,a		;c9ff   ; SHIFT, que hace de segundo boton
	jr nz,L_CA05		;ca01
	set 5,(hl)		;ca03   ; el segundo boton
L_CA05:
	cpl			;ca05
	and 060h		;ca06   ; F1 y F2
	rlca			;ca08   ; van a los bits 6 y 7
	or (hl)			;ca09
	ld (hl),a			;ca0a
	dec hl			;ca0b
	or (hl)			;ca0c   ; ahora mismo, lo del mando y lo del teclado
	ld (hl),a			;ca0d
	ld bc,(0cf4ah)		;ca0e   ; lo que estaba apretado en el cuadro anterior
	xor c			;ca12   ; lo que ha cambiado
	and (hl)			;ca13   ; y ademas esta apretado: solo cuenta el momento de apretar
	inc hl			;ca14
	ld (hl),a			;ca15
	ret			;ca16
lee_una_fila:		; A = fila del teclado
	ld c,a			;ca17
	di			;ca18
	in a,(0aah)		;ca19   ; el puerto C del 8255: los cuatro bits bajos son la fila
	and 0f0h		;ca1b
	add a,c			;ca1d
	out (0aah),a		;ca1e
	in a,(0a9h)		;ca20   ; la fila leida
	ei			;ca22
	ret			;ca23
escribe_el_psg:		; A = registro, E = valor
	di			;ca24   ; el puerto del numero de registro
	out (0a0h),a		;ca25
	nop			;ca27
	ld a,e			;ca28
	out (0a1h),a		;ca29   ; y el del valor
	ei			;ca2b
	ret			;ca2c
lee_el_psg:		; A = registro
	di			;ca2d   ; el puerto del numero de registro
	out (0a0h),a		;ca2e
	nop			;ca30
	in a,(0a2h)		;ca31   ; y el de leer
	ei			;ca33
	ret			;ca34
funde_a_negro:		; Diez y siete pasos, uno cada cuatro cuadros
	ld de,0d670h		;ca35   ; parte de los colores que le dan
	ld bc,00020h		;ca38
	ldir		;ca3b   ; 32 bytes
	ld hl,00810h		;ca3d   ; dieciseis colores y ocho pasos
	ld (0cf51h),hl		;ca40   ; las dos cuentas del fundido
L_CA43:
	ld hl,0d670h		;ca43   ; los colores que se estan viendo
	ld bc,(0cf50h)		;ca46   ; cuadros hasta el cambio siguiente
L_CA4A:
	ld a,(hl)			;ca4a
	ld c,a			;ca4b
	and 0f0h		;ca4c   ; el rojo
	jr z,L_CA52		;ca4e   ; ya no tiene rojo
	sub 010h		;ca50   ; un punto menos
L_CA52:
	ld (hl),a			;ca52
	ld a,c			;ca53
	and 00fh		;ca54   ; el azul
	jr z,L_CA59		;ca56
	dec a			;ca58
L_CA59:
	or (hl)			;ca59
	ld (hl),a			;ca5a
	inc hl			;ca5b
	ld a,(hl)			;ca5c
	and 00fh		;ca5d   ; el verde, en el otro byte
	jr z,L_CA62		;ca5f
	dec (hl)			;ca61
L_CA62:
	inc hl			;ca62   ; el color siguiente
	djnz L_CA4A		;ca63
	ld a,001h		;ca65   ; que la interrupcion los pase al VDP
	ld (0cf4dh),a		;ca67   ; 1: hay colores que pasar al VDP
	ld a,0fch		;ca6a   ; cuatro cuadros por paso
	call espera_cuadros		;ca6c
	ld hl,0cf52h		;ca6f   ; pasos que faltan del fundido
	ld a,(hl)			;ca72
	or a			;ca73   ; ya esta en negro
	ret z			;ca74
	dec (hl)			;ca75
	dec hl			;ca76
	ld (hl),010h		;ca77
	jp L_CA43		;ca79
sube_los_colores:
	ld (0cf4bh),hl		;ca7c   ; los colores a los que hay que llegar
	ld hl,00810h		;ca7f
	ld (0cf51h),hl		;ca82   ; las dos cuentas del fundido
L_CA85:
	ld de,(0cf4bh)		;ca85   ; los colores a los que hay que llegar
	ld hl,0d670h		;ca89   ; los colores que se estan viendo
	ld bc,(0cf50h)		;ca8c   ; cuadros hasta el cambio siguiente
L_CA90:
	push bc			;ca90
	ld a,(hl)			;ca91
	and 0f0h		;ca92
	ld c,a			;ca94   ; el rojo que se ve y el que toca
	ld a,(de)			;ca95
	and 0f0h		;ca96
	cp c			;ca98
	jr z,L_CA9F		;ca99   ; ya es ese
	ld a,c			;ca9b
	add a,010h		;ca9c   ; un punto mas
	ld c,a			;ca9e
L_CA9F:
	ld b,c			;ca9f
	ld a,(hl)			;caa0
	and 00fh		;caa1   ; el azul que se ve y el que toca
	ld c,a			;caa3
	ld a,(de)			;caa4
	and 00fh		;caa5
	cp c			;caa7
	jr z,L_CAAB		;caa8   ; ya es ese
	inc c			;caaa
L_CAAB:
	ld a,c			;caab
	or b			;caac
	ld (hl),a			;caad
	inc hl			;caae
	inc de			;caaf
	ld c,(hl)			;cab0   ; el verde
	ld a,(de)			;cab1
	cp c			;cab2
	jr z,L_CAB6		;cab3   ; ya es ese
	inc (hl)			;cab5
L_CAB6:
	inc hl			;cab6
	inc de			;cab7
	pop bc			;cab8
	djnz L_CA90		;cab9   ; el color siguiente
	ld a,001h		;cabb
	ld (0cf4dh),a		;cabd   ; 1: hay colores que pasar al VDP
	ld a,0fch		;cac0   ; cuatro cuadros por paso
	call espera_cuadros		;cac2
	ld hl,0cf52h		;cac5   ; pasos que faltan del fundido
	ld a,(hl)			;cac8
	or a			;cac9
	ret z			;caca
	dec (hl)			;cacb
	dec hl			;cacc
	ld (hl),010h		;cacd
	jp L_CA85		;cacf
pone_colores:
	ld de,0d670h		;cad2   ; los colores que se estan viendo
	ld bc,00020h		;cad5
	ldir		;cad8   ; 32 bytes
	jp colores_al_vdp		;cada
colores_al_vdp:
	ld bc,(00007h)		;cadd   ; puerto de escritura del VDP
	inc c			;cae1   ; empieza por el color 0
	xor a			;cae2
	out (c),a		;cae3
	ld a,090h		;cae5   ; registro 16: que color
	out (c),a		;cae7
	inc c			;cae9
	ld hl,0d670h		;caea   ; dieciseis colores de dos bytes
	ld b,020h		;caed
	otir		;caef
	xor a			;caf1
	ld (0cf4dh),a		;caf2   ; 1: hay colores que pasar al VDP
	ret			;caf5
espera_cuadros:
	ld hl,0cf53h		;caf6   ; cuenta de cuadros
	ld (hl),a			;caf9   ; la interrupcion lo sube, y al dar la vuelta ha acabado
L_CAFA:
	ld a,(hl)			;cafa
	or a			;cafb
	ret z			;cafc   ; mientras no llegue a 0
	jr L_CAFA		;cafd
pinta_la_ventana:		; Siete por siete baldosas de D6B0, en una pagina que no se ve
	ld hl,00707h		;caff   ; siete filas de siete
	ld (0cf57h),hl		;cb02   ; columnas y filas que faltan de la ventana
	ld hl,0d6b0h		;cb05   ; las casillas que trajo CB53
	ld (0cf59h),hl		;cb08   ; por que casilla va
	ld a,090h		;cb0b   ; la columna donde empieza
	ld (0cf63h),a		;cb0d   ; la columna donde va
	xor a			;cb10
	ld (0cf65h),a		;cb11   ; la linea donde empieza
L_CB14:
	ld hl,(0cf59h)		;cb14   ; por que casilla va
	ld a,(hl)			;cb17
	and 0f0h		;cb18   ; la fila de la baldosa en su lamina
	add a,070h		;cb1a   ; la lamina empieza en la linea 70
	ld (0cf61h),a		;cb1c   ; la linea de la baldosa en su lamina
	ld a,(hl)			;cb1f
	inc hl			;cb20   ; la casilla siguiente
	ld (0cf59h),hl		;cb21   ; por que casilla va
	and 00fh		;cb24
	add a,a			;cb26   ; la columna de la baldosa, por 16
	add a,a			;cb27
	add a,a			;cb28
	add a,a			;cb29
	ld (0cf5fh),a		;cb2a   ; la orden que pinta una baldosa
	ld hl,0cf5fh		;cb2d   ; la orden que pinta una baldosa
	call orden		;cb30   ; la baldosa, a la pagina escondida
	ld hl,0cf63h		;cb33   ; la columna donde va
	ld a,(hl)			;cb36
	add a,010h		;cb37   ; la siguiente, 16 puntos a la derecha
	ld (hl),a			;cb39
	ld hl,0cf57h		;cb3a   ; columnas y filas que faltan de la ventana
	dec (hl)			;cb3d   ; la baldosa siguiente de la fila
	jr nz,L_CB14		;cb3e
	ld (hl),007h		;cb40
	inc hl			;cb42
	dec (hl)			;cb43
	ret z			;cb44   ; no quedan filas
	ld hl,0cf63h		;cb45   ; la columna donde va
	ld (hl),090h		;cb48
	inc hl			;cb4a
	inc hl			;cb4b
	ld a,(hl)			;cb4c
	add a,010h		;cb4d   ; y la fila siguiente, 16 lineas mas abajo
	ld (hl),a			;cb4f
	jp L_CB14		;cb50
lee_la_ventana:
	ld (0cf5dh),hl		;cb53   ; el centro de la ventana
	ld de,0ff9dh		;cb56   ; menos 63 (hex.): tres filas arriba y tres columnas a la izquierda
	add hl,de			;cb59
	ld de,07000h		;cb5a   ; el mapa esta en 17000 de la VRAM, de 32 en 32
	add hl,de			;cb5d
	ld (0cf5bh),hl		;cb5e   ; la esquina de la ventana
	ld hl,0d6b0h		;cb61   ; las 49 casillas que se ven
	ld (0cf59h),hl		;cb64   ; por que casilla va
	exx			;cb67
	ld b,007h		;cb68   ; siete filas
L_CB6A:
	exx			;cb6a
	ld hl,(0cf5bh)		;cb6b   ; la esquina de la ventana
	ld de,(0cf59h)		;cb6e   ; por que casilla va
	ld bc,00007h		;cb72   ; siete casillas de cada una
	call de_la_vram_alta		;cb75
	ld hl,(0cf5bh)		;cb78   ; la esquina de la ventana
	ld de,00020h		;cb7b   ; la fila siguiente del mapa
	add hl,de			;cb7e
	ld (0cf5bh),hl		;cb7f   ; la esquina de la ventana
	ld hl,(0cf59h)		;cb82   ; y siete sitios mas alla
	ld de,00007h		;cb85
	add hl,de			;cb88
	ld (0cf59h),hl		;cb89   ; por que casilla va
	exx			;cb8c
	djnz L_CB6A		;cb8d   ; la fila siguiente
	exx			;cb8f
	ret			;cb90
cortina_de_lado:		; Trae el dibujo preparado de la ventana estrecha, de dentro afuera
	ld hl,0403eh		;cb91
	ld a,0c0h		;cb94
cortina:
	ld (0cf7dh),hl		;cb96   ; la linea de arriba de la cortina
	ld (0cf7ch),a		;cb99   ; la columna de la cortina
	ld b,002h		;cb9c   ; de que pagina sale, segun haya prisa o no
	ld a,(0cf55h)		;cb9e   ; con F2 no hay cortina
	or a			;cba1
	jr z,L_CBA6		;cba2
	ld b,070h		;cba4
L_CBA6:
	ld a,b			;cba6
	ld (0cf78h),a		;cba7   ; cuanto coge la cortina
	jr z,L_CBBB		;cbaa   ; no hay prisa: poco a poco
	xor a			;cbac   ; toda la ventana de una vez
	ld (0cf70h),a		;cbad   ; la linea de donde sale
	ld a,008h		;cbb0
	ld (0cf74h),a		;cbb2   ; la linea a donde va
	ld hl,0cf6eh		;cbb5   ; la orden de la cortina
	jp orden		;cbb8   ; quince bytes de HL a R#32 y siguientes
L_CBBB:
	exx			;cbbb
	ld b,01ch		;cbbc   ; veintiocho pasos
L_CBBE:
	exx			;cbbe
	call un_cuadro		;cbbf   ; uno por cuadro
	ld a,(0cf7dh)		;cbc2   ; dos lineas hacia arriba
	ld (0cf74h),a		;cbc5   ; la linea a donde va
	sub 002h		;cbc8
	ld (0cf7dh),a		;cbca   ; la linea de arriba de la cortina
	sub 006h		;cbcd
	ld (0cf70h),a		;cbcf   ; la franja de arriba, a la pantalla
	ld hl,0cf6eh		;cbd2   ; la orden de la cortina
	call orden		;cbd5   ; quince bytes de HL a R#32 y siguientes
	ld a,(0cf7eh)		;cbd8   ; y dos hacia abajo
	ld (0cf74h),a		;cbdb   ; la linea a donde va
	add a,002h		;cbde
	ld (0cf7eh),a		;cbe0   ; la linea de abajo de la cortina
	sub 00ah		;cbe3
	ld (0cf70h),a		;cbe5   ; la linea de donde sale
	ld hl,0cf6eh		;cbe8   ; la orden de la cortina
	call orden		;cbeb   ; y la de abajo
	exx			;cbee
	djnz L_CBBE		;cbef   ; una franja mas cada vez
	exx			;cbf1
	ret			;cbf2
cortina_grande:
	ld hl,00876h		;cbf3
	ld a,0d0h		;cbf6
	ld b,01ch		;cbf8
	jp cortina		;cbfa
divide_corto:
	xor a			;cbfd
	sla l		;cbfe   ; bit a bit: ocho vueltas escritas seguidas
	rla			;cc00
	cp h			;cc01
	jr c,bit_6		;cc02   ; si cabe, se resta
	sub h			;cc04
	inc l			;cc05
bit_6:
	sla l		;cc06
	rla			;cc08   ; si cabe, se resta
	cp h			;cc09
	jr c,bit_5		;cc0a   ; y el cociente lleva un 1
	sub h			;cc0c
	inc l			;cc0d
bit_5:
	sla l		;cc0e
	rla			;cc10   ; si cabe, se resta
	cp h			;cc11
	jr c,bit_4		;cc12
	sub h			;cc14
	inc l			;cc15
bit_4:
	sla l		;cc16
	rla			;cc18   ; si cabe, se resta
	cp h			;cc19
	jr c,bit_3		;cc1a
	sub h			;cc1c
	inc l			;cc1d
bit_3:
	sla l		;cc1e
	rla			;cc20   ; si cabe, se resta
	cp h			;cc21
	jr c,bit_2		;cc22
	sub h			;cc24
	inc l			;cc25
bit_2:
	sla l		;cc26
	rla			;cc28   ; si cabe, se resta
	cp h			;cc29
	jr c,bit_1		;cc2a
	sub h			;cc2c
	inc l			;cc2d
bit_1:
	sla l		;cc2e
	rla			;cc30   ; si cabe, se resta
	cp h			;cc31
	jr c,bit_0		;cc32
	sub h			;cc34
	inc l			;cc35
bit_0:
	sla l		;cc36
	rla			;cc38   ; si cabe, se resta
	cp h			;cc39
	jr c,deja_el_resto		;cc3a
	sub h			;cc3c
	inc l			;cc3d
deja_el_resto:
	ld h,a			;cc3e
	ret			;cc3f
divide:
	ld a,d			;cc40   ; entre cero no se divide
	or e			;cc41
	jr z,divide_entre_cero		;cc42
	push bc			;cc44
	ld a,h			;cc45   ; primero el byte alto
	ld b,l			;cc46
	ld hl,00000h		;cc47
	call ocho_bits_de_cociente		;cc4a   ; se llama una vez por byte
	ld c,a			;cc4d   ; el byte alto del cociente
	ld a,b			;cc4e
	call ocho_bits_de_cociente		;cc4f   ; y ahora el byte bajo
	ex de,hl			;cc52   ; el resto, en DE
	ld h,c			;cc53
	ld l,a			;cc54
	pop bc			;cc55
	ret			;cc56
divide_entre_cero:		; Da 0
	ld hl,00000h		;cc57
	ret			;cc5a
ocho_bits_de_cociente:		; Se llama una vez por byte
	add a,a			;cc5b   ; el bit siguiente baja al resto
	adc hl,hl		;cc5c
	inc a			;cc5e   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc5f
	jr nc,bit_6_largo		;cc61
	add hl,de			;cc63
	dec a			;cc64
bit_6_largo:
	add a,a			;cc65   ; el bit siguiente baja al resto
	adc hl,hl		;cc66
	inc a			;cc68   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc69
	jr nc,bit_5_largo		;cc6b
	add hl,de			;cc6d   ; no cabia: se deshace
	dec a			;cc6e
bit_5_largo:
	add a,a			;cc6f   ; el bit siguiente baja al resto
	adc hl,hl		;cc70
	inc a			;cc72   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc73
	jr nc,bit_4_largo		;cc75
	add hl,de			;cc77
	dec a			;cc78
bit_4_largo:
	add a,a			;cc79   ; el bit siguiente baja al resto
	adc hl,hl		;cc7a
	inc a			;cc7c   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc7d
	jr nc,bit_3_largo		;cc7f
	add hl,de			;cc81
	dec a			;cc82
bit_3_largo:
	add a,a			;cc83   ; el bit siguiente baja al resto
	adc hl,hl		;cc84
	inc a			;cc86   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc87
	jr nc,bit_2_largo		;cc89
	add hl,de			;cc8b
	dec a			;cc8c
bit_2_largo:
	add a,a			;cc8d   ; el bit siguiente baja al resto
	adc hl,hl		;cc8e
	inc a			;cc90   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc91
	jr nc,bit_1_largo		;cc93
	add hl,de			;cc95
	dec a			;cc96
bit_1_largo:
	add a,a			;cc97   ; el bit siguiente baja al resto
	adc hl,hl		;cc98
	inc a			;cc9a   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cc9b
	jr nc,bit_0_largo		;cc9d
	add hl,de			;cc9f
	dec a			;cca0
bit_0_largo:
	add a,a			;cca1   ; el bit siguiente baja al resto
	adc hl,hl		;cca2
	inc a			;cca4   ; si cabe, el cociente lleva un 1
	sbc hl,de		;cca5
	jr nc,L_CCAB		;cca7
	add hl,de			;cca9
	dec a			;ccaa
L_CCAB:
	ret			;ccab
multiplica:
	ld a,l			;ccac
	ex af,af'			;ccad
	ld a,h			;ccae
	ld hl,00000h		;ccaf
	or a			;ccb2
	call nz,ocho_vueltas		;ccb3   ; una por bit, escritas seguidas
	ex af,af'			;ccb6
ocho_vueltas:		; Una por bit, escritas seguidas
	add hl,hl			;ccb7
	rlca			;ccb8
	jr nc,L_CCBC		;ccb9
	add hl,de			;ccbb   ; el bit estaba puesto: suma
L_CCBC:
	add hl,hl			;ccbc
	rlca			;ccbd
	jr nc,L_CCC1		;ccbe
	add hl,de			;ccc0   ; el bit estaba puesto: suma
L_CCC1:
	add hl,hl			;ccc1
	rlca			;ccc2
	jr nc,L_CCC6		;ccc3
	add hl,de			;ccc5   ; el bit estaba puesto: suma
L_CCC6:
	add hl,hl			;ccc6
	rlca			;ccc7
	jr nc,L_CCCB		;ccc8
	add hl,de			;ccca
L_CCCB:
	add hl,hl			;cccb
	rlca			;cccc
	jr nc,L_CCD0		;cccd
	add hl,de			;cccf
L_CCD0:
	add hl,hl			;ccd0
	rlca			;ccd1
	jr nc,L_CCD5		;ccd2
	add hl,de			;ccd4
L_CCD5:
	add hl,hl			;ccd5
	rlca			;ccd6
	jr nc,L_CCDA		;ccd7
	add hl,de			;ccd9
L_CCDA:
	add hl,hl			;ccda
	rlca			;ccdb
	jr nc,L_CCDF		;ccdc
	add hl,de			;ccde
L_CCDF:
	ret			;ccdf
multiplica_corto:
	ld de,00000h		;cce0
	ld h,d			;cce3
	jp L_CCE8		;cce4
L_CCE7:
	add hl,hl			;cce7
L_CCE8:
	or a			;cce8   ; al acabarse los bits, fuera
	ret z			;cce9
	rra			;ccea
	jr nc,L_CCE7		;cceb
	ex de,hl			;cced   ; si el bit esta puesto, suma
	add hl,de			;ccee
	ex de,hl			;ccef
	jp L_CCE7		;ccf0
azar:		; Mezcla la semilla con lo que haya en la memoria y con los cuadros que han pasado
	ld hl,(0cfach)		;ccf3   ; la semilla del azar
	inc hl			;ccf6   ; un byte cualquiera, el que apunte la semilla
	ld a,(hl)			;ccf7
	xor l			;ccf8
	xor h			;ccf9
	ld de,(0cf53h)		;ccfa   ; los cuadros que han pasado: asi depende de cuando se apriete
	adc a,e			;ccfe
	ld l,a			;ccff   ; la semilla siguiente
	ld (0cfach),hl		;cd00   ; la semilla del azar
	ret			;cd03
escribe:		; Dentro del texto: @ linea nueva, ^ espera una tecla, * pregunta si o no, n0 y n1 nombres, k numero, i objeto, m tactica, FF fin
	ld (0cf7fh),hl		;cd04   ; por donde va el texto
pagina_nueva:
	xor a			;cd07
	ld (0cfa3h),a		;cd08   ; bit 0: el texto no tiene margen derecho
	ld hl,0cf89h		;cd0b   ; la columna donde va
	ld (hl),048h		;cd0e   ; columna 48
	inc hl			;cd10
	inc hl			;cd11
	ld (hl),080h		;cd12   ; linea 80
	ld a,048h		;cd14
	ld (0cfa4h),a		;cd16   ; el margen izquierdo
	ld hl,08048h		;cd19
	ld (0cf83h),hl		;cd1c   ; la columna de la letra anterior
letra_a_letra:
	ld hl,(0cf7fh)		;cd1f   ; por donde va el texto
	ld a,(hl)			;cd22
	ld b,a			;cd23   ; FF: se acabo
	cp 0ffh		;cd24
	ret z			;cd26   ; el texto se ha acabado
	inc hl			;cd27
	ld (0cf7fh),hl		;cd28   ; por donde va el texto
	cp 040h		;cd2b   ; @: linea nueva
	jp z,linea_nueva		;cd2d
	cp 05eh		;cd30   ; ^: espera una tecla
	jp z,espera_una_tecla		;cd32
	cp 02ah		;cd35   ; *: si o no
	jp z,pregunta		;cd37   ; ensena SI y NO, y la flecha en el SI
	cp 06eh		;cd3a   ; n: un nombre
	jp z,nombre		;cd3c   ; n0, el del que juega; n1, el otro
	cp 06bh		;cd3f   ; k: un numero
	jp z,numero		;cd41
	cp 069h		;cd44   ; i: el objeto elegido
	jp z,objeto		;cd46
	cp 06dh		;cd49   ; m: la tactica elegida
	jp z,tactica		;cd4b
	sub 020h		;cd4e   ; las letras empiezan en el codigo 20
	cp 060h		;cd50
	jr c,L_CD56		;cd52   ; las japonesas, 20 mas abajo
	sub 020h		;cd54
L_CD56:
	ld c,a			;cd56
	and 01fh		;cd57   ; la columna en la lamina de letras
	rlca			;cd59
	rlca			;cd5a
	rlca			;cd5b
	ld (0cf85h),a		;cd5c   ; la orden que pinta una letra: su columna en la lamina
	ld a,c			;cd5f
	and 0e0h		;cd60
	rrca			;cd62   ; la linea en la lamina
	rrca			;cd63
	add a,0c0h		;cd64
	ld (0cf87h),a		;cd66   ; la C0: donde estan las letras
	ld a,b			;cd69
	cp 0deh		;cd6a   ; el dakuten va encima de la letra anterior
	jr z,L_CD72		;cd6c
	cp 0dfh		;cd6e   ; y el handakuten
	jr nz,L_CD82		;cd70
L_CD72:
	ld a,(0cf83h)		;cd72   ; la columna de la letra anterior
	ld (0cf89h),a		;cd75   ; la columna donde va
	ld a,(0cf84h)		;cd78   ; la linea de la letra anterior
	ld (0cf8bh),a		;cd7b   ; la linea donde va
	ld a,098h		;cd7e
	jr L_CD84		;cd80   ; 98: pinta sin borrar lo de debajo
L_CD82:
	ld a,0d0h		;cd82   ; D0: copia por bytes
L_CD84:
	ld (0cf93h),a		;cd84   ; como se pinta: tapando o sin tapar
	ld hl,0cf85h		;cd87   ; la orden que pinta una letra: su columna en la lamina
	call orden		;cd8a   ; la letra, a la pantalla
	ld a,(0cf8bh)		;cd8d   ; la linea donde va
	ld (0cf84h),a		;cd90   ; la linea de la letra anterior
	ld hl,0cfa3h		;cd93   ; bit 0: el texto no tiene margen derecho
	ld a,(0cf89h)		;cd96   ; la columna donde va
	ld (0cf83h),a		;cd99   ; la columna de la letra anterior
	bit 0,(hl)		;cd9c   ; con el bit 0, no hay margen derecho
	jr nz,L_CDA4		;cd9e
	cp 0f0h		;cda0   ; el margen derecho del cuadro
	jr z,linea_nueva		;cda2
L_CDA4:
	add a,008h		;cda4   ; ocho puntos a la derecha
	ld (0cf89h),a		;cda6   ; la columna donde va
	jp letra_a_letra		;cda9
linea_nueva:
	ld hl,0cf89h		;cdac   ; vuelve al margen izquierdo
	ld a,(0cfa4h)		;cdaf   ; el margen izquierdo
	ld (hl),a			;cdb2
	inc hl			;cdb3
	inc hl			;cdb4
	ld a,(hl)			;cdb5
	cp 098h		;cdb6   ; la cuarta linea es la ultima
	jr z,L_CDC5		;cdb8
	add a,008h		;cdba   ; ocho puntos mas abajo
	ld (hl),a			;cdbc
	jp letra_a_letra		;cdbd
espera_una_tecla:
	ld hl,0cf8bh		;cdc0   ; la marca, abajo a la derecha
	ld (hl),098h		;cdc3
L_CDC5:
	dec hl			;cdc5   ; dos posiciones atras: la orden de la letra
	dec hl			;cdc6
	ld (hl),0f0h		;cdc7
	dec hl			;cdc9
	dec hl			;cdca
	ld (hl),0c0h		;cdcb
	dec hl			;cdcd
	dec hl			;cdce
	ld (hl),010h		;cdcf
	ld a,006h		;cdd1   ; parpadea cada seis cuadros
	ld (0cfa3h),a		;cdd3   ; bit 0: el texto no tiene margen derecho
	jp parpadea_y_espera		;cdd6   ; la primera cuenta del parpadeo
parpadea_y_espera:
	call es_el_ordenador		;cdd9
	jr c,la_aprieta_el_ordenador		;cddc   ; el ordenador no aprieta nada
	call un_cuadro		;cdde
	ld a,(0cf49h)		;cde1   ; lo que se acaba de apretar
	bit 4,a		;cde4   ; la barra
	jr nz,tecla_dada		;cde6
	ld hl,0cfa3h		;cde8   ; bit 0: el texto no tiene margen derecho
	dec (hl)			;cdeb
	jr nz,parpadea_y_espera		;cdec   ; todavia no toca
	ld (hl),006h		;cdee
	ld hl,0cf85h		;cdf0   ; enciende y apaga la marca
	ld a,(hl)			;cdf3
	xor 008h		;cdf4
	ld (hl),a			;cdf6
	call orden		;cdf7   ; la marca, encendida o apagada
	jp parpadea_y_espera		;cdfa
tecla_dada:
	ld a,014h		;cdfd   ; ruido de aceptar
	call suena		;cdff   ; toca lo que diga A y, si es musica, la apunta en CF37
	call borra_el_cuadro		;ce02   ; borra el cuadro y sigue en la primera linea
	jp pagina_nueva		;ce05
la_aprieta_el_ordenador:
	call pausa_del_ordenador		;ce08
	jr tecla_dada		;ce0b
escribe_en:		; E = columna, D = linea. No salta de linea al llegar al borde
	ld (0cf7fh),hl		;ce0d   ; por donde va el texto
	ld hl,0cf89h		;ce10   ; la columna donde va
	ld (hl),e			;ce13   ; donde empieza el texto
	inc hl			;ce14
	inc hl			;ce15
	ld (hl),d			;ce16
	ld (0cf83h),de		;ce17   ; la columna de la letra anterior
	ld hl,0cfa3h		;ce1b   ; el bit 0: sin margen derecho
	ld (hl),001h		;ce1e
	inc hl			;ce20
	ld (hl),e			;ce21
	jp letra_a_letra		;ce22
un_cuadro:
	ld hl,0cf53h		;ce25   ; cuenta de cuadros
	ld (hl),000h		;ce28
L_CE2A:
	ld a,(hl)			;ce2a
	or a			;ce2b
	jr z,L_CE2A		;ce2c
	ret			;ce2e
pregunta:		; Ensena SI y NO, y la flecha en el SI
	xor a			;ce2f
	ld (0cfb1h),a		;ce30   ; CFB1 = 0 es si, 1 es no
	jr marca_el_si		;ce33
espera_la_respuesta:
	call es_el_ordenador		;ce35
	jr nc,L_CE3E		;ce38
	ld hl,(0cfa9h)		;ce3a   ; el ordenador contesta donde diga CFA9
	jp (hl)			;ce3d   ; salta ahi
L_CE3E:
	call un_cuadro		;ce3e
	ld a,(0cf49h)		;ce41   ; lo que se acaba de apretar
	bit 2,a		;ce44   ; izquierda: si
	jr nz,marca_el_si		;ce46
	bit 3,a		;ce48   ; derecha: no
	jr nz,marca_el_no		;ce4a
	bit 4,a		;ce4c   ; la barra
	jr nz,contesta		;ce4e
	jr espera_la_respuesta		;ce50
contesta:
	ld a,014h		;ce52   ; ruido de aceptar
	call suena		;ce54   ; toca lo que diga A y, si es musica, la apunta en CF37
borra_el_cuadro:
	ld hl,0cf94h		;ce57   ; la orden que borra el cuadro de texto
	jp orden		;ce5a   ; quince bytes de HL a R#32 y siguientes
marca_el_si:
	ld bc,02420h		;ce5d   ; la flecha delante del SI y un hueco delante del NO
	xor a			;ce60
	jr pinta_la_respuesta		;ce61
marca_el_no:
	ld bc,02024h		;ce63   ; al reves
	ld a,001h		;ce66
pinta_la_respuesta:
	ld hl,0cfb1h		;ce68   ; la respuesta: 0 si, 1 no
	cp (hl)			;ce6b   ; si ya estaba ahi, sin ruido
	jr z,L_CE76		;ce6c
	ld (hl),a			;ce6e
	push bc			;ce6f
	ld a,013h		;ce70   ; ruido de mover la flecha
	call suena		;ce72   ; toca lo que diga A y, si es musica, la apunta en CF37
	pop bc			;ce75
L_CE76:
	ld hl,0cfb2h		;ce76   ; la flecha del SI
	ld (hl),b			;ce79
	ld a,c			;ce7a
	ld (0cfb5h),a		;ce7b   ; la flecha del NO
	ld de,09848h		;ce7e   ; la flecha y el hueco, en su sitio
	call escribe_en		;ce81
	jr espera_la_respuesta		;ce84
nombre:		; n0, el del que juega; n1, el otro
	ld a,(hl)			;ce86
	inc hl			;ce87
	ld (0cf81h),hl		;ce88   ; por donde seguira el texto
	cp 030h		;ce8b   ; 0 o 1
	jr z,L_CE94		;ce8d
	ld hl,(0cfbbh)		;ce8f   ; el del enemigo o el del general
	jr escribe_y_sigue		;ce92
L_CE94:
	ld a,(0cfbah)		;ce94   ; el del heroe que juega
	ld de,(0cfbdh)		;ce97   ; los nombres de los cuatro heroes
	call de_la_lista		;ce9b   ; el nombre del heroe
escribe_y_sigue:		; Escribe lo de dentro y sigue con el texto
	ld (0cf7fh),hl		;ce9e   ; el texto de dentro
	call letra_a_letra		;cea1
	ld hl,(0cf81h)		;cea4   ; y sigue por donde iba
	ld (0cf7fh),hl		;cea7   ; por donde va el texto
	jp letra_a_letra		;ceaa
de_la_lista:
	ld l,a			;cead   ; dos bytes cada entrada
	ld h,000h		;ceae
	add hl,hl			;ceb0
	add hl,de			;ceb1
	ld e,(hl)			;ceb2   ; la direccion
	inc hl			;ceb3
	ld d,(hl)			;ceb4
	ex de,hl			;ceb5
	ret			;ceb6
numero:
	ld de,(0cfbfh)		;ceb7   ; las cifras del numero
	ld a,(0cf89h)		;cebb   ; la columna donde va
	ld (0cfabh),a		;cebe   ; la columna donde se ha escrito el numero
L_CEC1:
	ld (0cf81h),hl		;cec1   ; por donde seguira el texto
	ex de,hl			;cec4
	jr escribe_y_sigue		;cec5
objeto:
	ld de,(0cfa5h)		;cec7   ; el nombre del objeto
	jr L_CEC1		;cecb
tactica:
	ld de,(0cfa7h)		;cecd   ; el nombre de la tactica
	jr L_CEC1		;ced1
es_el_ordenador:
	ld a,(0d0f1h)		;ced3   ; a quien le toca, de 1 a 4
	ld hl,0d0f0h		;ced6   ; cuantas personas juegan
	cp (hl)			;ced9   ; los primeros son las personas
	jr z,L_CEE0		;ceda
	jr c,L_CEE0		;cedc   ; una persona
	scf			;cede   ; el ordenador
	ret			;cedf
L_CEE0:
	xor a			;cee0
	ret			;cee1
pausa_del_ordenador:
	call es_el_ordenador		;cee2
	jr nc,L_CEEC		;cee5
	ld a,(0cf55h)		;cee7   ; con F2 no espera
	or a			;ceea
	ret nz			;ceeb
L_CEEC:
	ld a,0e2h		;ceec   ; treinta cuadros
	jp espera_cuadros		;ceee
ram_en_la_pagina_0:
	ld a,(0f341h)		;cef1   ; la ranura de la RAM, que apunta el DOS
	jr pone_la_ranura		;cef4
bios_en_la_pagina_0:
	ld a,(0fcc1h)		;cef6   ; que ranuras estan partidas
pone_la_ranura:
	di			;cef9
	bit 7,a		;cefa   ; bit 7: tiene subranuras
	jr z,L_CF11		;cefc
	push af			;cefe
	and 00ch		;ceff   ; la subranura, en los bits 2 y 3
	srl a		;cf01
	srl a		;cf03
	ld b,a			;cf05   ; solo la de la pagina 0
	ld a,(0ffffh)		;cf06   ; las subranuras
	cpl			;cf09
	and 0fch		;cf0a
	or b			;cf0c
	ld (0ffffh),a		;cf0d   ; la subranura de la pagina 0
	pop af			;cf10
L_CF11:
	push af			;cf11
	and 003h		;cf12
	ld b,a			;cf14
	in a,(0a8h)		;cf15
	and 0fch		;cf17   ; y la ranura, en el 8255
	or b			;cf19
	out (0a8h),a		;cf1a
	pop af			;cf1c
	bit 7,a		;cf1d
	jr z,L_CF36		;cf1f
	ld b,a			;cf21
	and 003h		;cf22   ; y apunta lo que ha puesto donde lo busca la BIOS
	ld hl,0fcc5h		;cf24   ; las subranuras de cada una
	add a,l			;cf27
	ld l,a			;cf28
	ld a,b			;cf29
	srl a		;cf2a
	srl a		;cf2c
	and 003h		;cf2e
	ld b,a			;cf30
	ld a,(hl)			;cf31
	and 0fch		;cf32
	or b			;cf34
	ld (hl),a			;cf35
L_CF36:
	ret			;cf36

; ----------------------------------------------------------------------
; DATOS la_musica_que_suena: La musica que suena
;   0xcf37..0xcf38  (1 bytes)
DATA_la_musica_que_suena:
	defb 000h	; cf37

; ----------------------------------------------------------------------
; DATOS que_mitad_de_la_vram: Que mitad de la VRAM
;   0xcf38..0xcf48  (16 bytes)
DATA_que_mitad_de_la_vram:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,004h,000h,000h,0c0h	; cf38  ................

; ----------------------------------------------------------------------
; DATOS lo_que_esta_apretado: Lo que esta apretado
;   0xcf48..0xcf49  (1 bytes)
DATA_lo_que_esta_apretado:
	defb 000h	; cf48

; ----------------------------------------------------------------------
; DATOS lo_que_se_acaba_de_apretar: Lo que se acaba de apretar
;   0xcf49..0xcf4a  (1 bytes)
DATA_lo_que_se_acaba_de_apretar:
	defb 000h	; cf49

; ----------------------------------------------------------------------
; DATOS lo_que_estaba_apretado_en_el_cuadro: Lo que estaba apretado en el
;   cuadro anterior
;   0xcf4a..0xcf4b  (1 bytes)
DATA_lo_que_estaba_apretado_en_el_cuadro:
	defb 000h	; cf4a

; ----------------------------------------------------------------------
; DATOS los_colores_a_los_que_hay_que: Los colores a los que hay que llegar
;   0xcf4b..0xcf4d  (2 bytes)
DATA_los_colores_a_los_que_hay_que:
	defb 000h,000h	; cf4b

; ----------------------------------------------------------------------
; DATOS 1_hay_colores_que_pasar_al_vdp: 1: hay colores que pasar al VDP
;   0xcf4d..0xcf4e  (1 bytes)
DATA_CF4D:
	defb 000h	; cf4d

; ----------------------------------------------------------------------
; DATOS que_color_toca_en_el_fundido_1: Que color toca en el fundido: 1 verde,
;   2 rojo, 4 azul
;   0xcf4e..0xcf4f  (1 bytes)
DATA_que_color_toca_en_el_fundido_1:
	defb 000h	; cf4e

; ----------------------------------------------------------------------
; DATOS cambios_que_faltan_del_fundido: Cambios que faltan del fundido
;   0xcf4f..0xcf50  (1 bytes)
DATA_cambios_que_faltan_del_fundido:
	defb 000h	; cf4f

; ----------------------------------------------------------------------
; DATOS cuadros_hasta_el_cambio_siguiente: Cuadros hasta el cambio siguiente
;   0xcf50..0xcf51  (1 bytes)
DATA_cuadros_hasta_el_cambio_siguiente:
	defb 000h	; cf50

; ----------------------------------------------------------------------
; DATOS las_dos_cuentas_del_fundido: Las dos cuentas del fundido
;   0xcf51..0xcf52  (1 bytes)
DATA_las_dos_cuentas_del_fundido:
	defb 000h	; cf51

; ----------------------------------------------------------------------
; DATOS pasos_que_faltan_del_fundido: Pasos que faltan del fundido
;   0xcf52..0xcf53  (1 bytes)
DATA_pasos_que_faltan_del_fundido:
	defb 000h	; cf52

; ----------------------------------------------------------------------
; DATOS cuenta_de_cuadros: Cuenta de cuadros
;   0xcf53..0xcf54  (1 bytes)
DATA_cuenta_de_cuadros:
	defb 000h	; cf53

; ----------------------------------------------------------------------
; DATOS la_interrupcion_la_pone_a_0: La interrupcion la pone a 0
;   0xcf54..0xcf55  (1 bytes)
DATA_la_interrupcion_la_pone_a_0:
	defb 000h	; cf54

; ----------------------------------------------------------------------
; DATOS 1_sin_animaciones_f2: 1: sin animaciones (F2)
;   0xcf55..0xcf56  (1 bytes)
DATA_CF55:
	defb 000h	; cf55

; ----------------------------------------------------------------------
; DATOS como_estaba_la_f2: Como estaba la F2
;   0xcf56..0xcf57  (1 bytes)
DATA_como_estaba_la_f2:
	defb 000h	; cf56

; ----------------------------------------------------------------------
; DATOS columnas_y_filas_que_faltan_de_la: Columnas y filas que faltan de la
;   ventana
;   0xcf57..0xcf59  (2 bytes)
DATA_columnas_y_filas_que_faltan_de_la:
	defb 000h,000h	; cf57

; ----------------------------------------------------------------------
; DATOS por_que_casilla_va: Por que casilla va
;   0xcf59..0xcf5b  (2 bytes)
DATA_por_que_casilla_va:
	defb 000h,000h	; cf59

; ----------------------------------------------------------------------
; DATOS la_esquina_de_la_ventana: La esquina de la ventana
;   0xcf5b..0xcf5d  (2 bytes)
DATA_la_esquina_de_la_ventana:
	defb 000h,000h	; cf5b

; ----------------------------------------------------------------------
; DATOS el_centro_de_la_ventana: El centro de la ventana
;   0xcf5d..0xcf5f  (2 bytes)
DATA_el_centro_de_la_ventana:
	defb 000h,000h	; cf5d

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_una_baldosa: La orden que pinta una baldosa
;   0xcf5f..0xcf61  (2 bytes)
DATA_la_orden_que_pinta_una_baldosa:
	defb 000h,000h	; cf5f

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_baldosa_en_su: La linea de la baldosa en su lamina
;   0xcf61..0xcf63  (2 bytes)
DATA_la_linea_de_la_baldosa_en_su:
	defb 000h,002h	; cf61

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va: La columna donde va
;   0xcf63..0xcf65  (2 bytes)
DATA_la_columna_donde_va:
	defb 000h,000h	; cf63

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va: La linea donde va
;   0xcf65..0xcf6e  (9 bytes)
DATA_la_linea_donde_va:
	defb 000h,002h,010h,000h,010h,000h,000h,000h,0d0h	; cf65  .........

; ----------------------------------------------------------------------
; DATOS la_orden_de_la_cortina: La orden de la cortina
;   0xcf6e..0xcf70  (2 bytes)
DATA_la_orden_de_la_cortina:
	defb 090h,000h	; cf6e

; ----------------------------------------------------------------------
; DATOS la_linea_de_donde_sale: La linea de donde sale
;   0xcf70..0xcf74  (4 bytes)
DATA_la_linea_de_donde_sale:
	defb 000h,002h,048h,000h	; cf70

; ----------------------------------------------------------------------
; DATOS la_linea_a_donde_va: La linea a donde va
;   0xcf74..0xcf78  (4 bytes)
DATA_la_linea_a_donde_va:
	defb 000h,000h,070h,000h	; cf74

; ----------------------------------------------------------------------
; DATOS cuanto_coge_la_cortina: Cuanto coge la cortina
;   0xcf78..0xcf7c  (4 bytes)
DATA_cuanto_coge_la_cortina:
	defb 002h,000h,000h,000h	; cf78

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_cortina: La columna de la cortina
;   0xcf7c..0xcf7d  (1 bytes)
DATA_la_columna_de_la_cortina:
	defb 0c0h	; cf7c

; ----------------------------------------------------------------------
; DATOS la_linea_de_arriba_de_la_cortina: La linea de arriba de la cortina
;   0xcf7d..0xcf7e  (1 bytes)
DATA_la_linea_de_arriba_de_la_cortina:
	defb 000h	; cf7d

; ----------------------------------------------------------------------
; DATOS la_linea_de_abajo_de_la_cortina: La linea de abajo de la cortina
;   0xcf7e..0xcf7f  (1 bytes)
DATA_la_linea_de_abajo_de_la_cortina:
	defb 000h	; cf7e

; ----------------------------------------------------------------------
; DATOS por_donde_va_el_texto: Por donde va el texto
;   0xcf7f..0xcf81  (2 bytes)
DATA_por_donde_va_el_texto:
	defb 000h,000h	; cf7f

; ----------------------------------------------------------------------
; DATOS por_donde_seguira_el_texto: Por donde seguira el texto
;   0xcf81..0xcf83  (2 bytes)
DATA_por_donde_seguira_el_texto:
	defb 000h,000h	; cf81

; ----------------------------------------------------------------------
; DATOS la_columna_de_la_letra_anterior: La columna de la letra anterior
;   0xcf83..0xcf84  (1 bytes)
DATA_la_columna_de_la_letra_anterior:
	defb 000h	; cf83

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_letra_anterior: La linea de la letra anterior
;   0xcf84..0xcf85  (1 bytes)
DATA_la_linea_de_la_letra_anterior:
	defb 000h	; cf84

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_una_letra_su: La orden que pinta una letra: su
;   columna en la lamina
;   0xcf85..0xcf87  (2 bytes)
DATA_la_orden_que_pinta_una_letra_su:
	defb 000h,000h	; cf85

; ----------------------------------------------------------------------
; DATOS su_linea_en_la_lamina: Su linea en la lamina
;   0xcf87..0xcf89  (2 bytes)
DATA_su_linea_en_la_lamina:
	defb 000h,000h	; cf87

; ----------------------------------------------------------------------
; DATOS la_columna_donde_va_CF89: La columna donde va
;   0xcf89..0xcf8b  (2 bytes)
DATA_la_columna_donde_va_CF89:
	defb 000h,000h	; cf89

; ----------------------------------------------------------------------
; DATOS la_linea_donde_va_CF8B: La linea donde va
;   0xcf8b..0xcf8c  (1 bytes)
DATA_la_linea_donde_va_CF8B:
	defb 000h	; cf8b

; ----------------------------------------------------------------------
; DATOS en_que_pagina: En que pagina
;   0xcf8c..0xcf93  (7 bytes)
DATA_en_que_pagina:
	defb 000h,008h,000h,008h,000h,000h,000h	; cf8c

; ----------------------------------------------------------------------
; DATOS como_se_pinta_tapando_o_sin_tapar: Como se pinta: tapando o sin tapar
;   0xcf93..0xcf94  (1 bytes)
DATA_como_se_pinta_tapando_o_sin_tapar:
	defb 0d0h	; cf93

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_el_cuadro_de: La orden que borra el cuadro de texto
;   0xcf94..0xcf9a  (6 bytes)
DATA_la_orden_que_borra_el_cuadro_de:
	defb 000h,000h,000h,000h,048h,000h	; cf94

; ----------------------------------------------------------------------
; DATOS la_linea_del_cuadro: La linea del cuadro
;   0xcf9a..0xcf9e  (4 bytes)
DATA_la_linea_del_cuadro:
	defb 080h,000h,0b0h,000h	; cf9a

; ----------------------------------------------------------------------
; DATOS el_alto_del_cuadro: El alto del cuadro
;   0xcf9e..0xcfa3  (5 bytes)
DATA_el_alto_del_cuadro:
	defb 020h,000h,000h,000h,0c0h	; cf9e

; ----------------------------------------------------------------------
; DATOS bit_0_el_texto_no_tiene_margen: Bit 0: el texto no tiene margen
;   derecho
;   0xcfa3..0xcfa4  (1 bytes)
DATA_bit_0_el_texto_no_tiene_margen:
	defb 000h	; cfa3

; ----------------------------------------------------------------------
; DATOS el_margen_izquierdo: El margen izquierdo
;   0xcfa4..0xcfa5  (1 bytes)
DATA_el_margen_izquierdo:
	defb 000h	; cfa4

; ----------------------------------------------------------------------
; DATOS el_nombre_del_objeto: El nombre del objeto
;   0xcfa5..0xcfa7  (2 bytes)
DATA_el_nombre_del_objeto:
	defb 000h,000h	; cfa5

; ----------------------------------------------------------------------
; DATOS el_nombre_de_la_tactica: El nombre de la tactica
;   0xcfa7..0xcfa9  (2 bytes)
DATA_el_nombre_de_la_tactica:
	defb 000h,000h	; cfa7

; ----------------------------------------------------------------------
; DATOS que_hace_el_ordenador_ante_un_si: Que hace el ordenador ante un si o
;   no
;   0xcfa9..0xcfab  (2 bytes)
DATA_que_hace_el_ordenador_ante_un_si:
	defb 000h,000h	; cfa9

; ----------------------------------------------------------------------
; DATOS la_columna_donde_se_ha_escrito_el: La columna donde se ha escrito el
;   numero
;   0xcfab..0xcfac  (1 bytes)
DATA_la_columna_donde_se_ha_escrito_el:
	defb 000h	; cfab

; ----------------------------------------------------------------------
; DATOS la_semilla_del_azar: La semilla del azar
;   0xcfac..0xcfae  (2 bytes)
DATA_la_semilla_del_azar:
	defb 000h,000h	; cfac

; ----------------------------------------------------------------------
; DATOS el_sector_que_se_lee: El sector que se lee
;   0xcfae..0xcfb0  (2 bytes)
DATA_el_sector_que_se_lee:
	defb 000h,000h	; cfae

; ----------------------------------------------------------------------
; DATOS cuantos_sectores: Cuantos sectores
;   0xcfb0..0xcfb1  (1 bytes)
DATA_cuantos_sectores:
	defb 000h	; cfb0

; ----------------------------------------------------------------------
; DATOS la_respuesta_0_si_1_no: La respuesta: 0 si, 1 no
;   0xcfb1..0xcfb2  (1 bytes)
DATA_la_respuesta_0_si_1_no:
	defb 000h	; cfb1

; ----------------------------------------------------------------------
; DATOS la_flecha_del_si: La flecha del SI
;   0xcfb2..0xcfb5  (3 bytes)
DATA_la_flecha_del_si:
	defb 024h,0eah,092h	; cfb2

; ----------------------------------------------------------------------
; DATOS la_flecha_del_no: La flecha del NO
;   0xcfb5..0xcfba  (5 bytes)
DATA_la_flecha_del_no:
	defb 020h,092h,092h,094h,0ffh	; cfb5

; ----------------------------------------------------------------------
; DATOS que_heroe_juega: Que heroe juega
;   0xcfba..0xcfbb  (1 bytes)
DATA_que_heroe_juega:
	defb 000h	; cfba

; ----------------------------------------------------------------------
; DATOS el_nombre_del_otro: El nombre del otro
;   0xcfbb..0xcfbd  (2 bytes)
DATA_el_nombre_del_otro:
	defb 000h,000h	; cfbb

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_cuatro_heroes: Los nombres de los cuatro heroes
;   0xcfbd..0xcfbf  (2 bytes)
DATA_los_nombres_de_los_cuatro_heroes:
	defb 000h,000h	; cfbd

; ----------------------------------------------------------------------
; DATOS las_cifras_del_numero: Las cifras del numero
;   0xcfbf..0xcfc2  (3 bytes)
DATA_las_cifras_del_numero:
	defb 000h,000h,08bh	; cfbf

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   un trozo de este mismo programa
;   0xcfc2..0xd000  (62 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 0cfh,036h,098h,02bh,02bh,036h,0f0h,02bh,02bh,036h,0c0h,02bh,02bh,036h,010h,03eh	; cfc2  .6.++6.++6.++6.>
	defb 006h,032h,0a3h,0cfh,0c3h,0d9h,0cdh,0cdh,0d3h,0ceh,038h,02ah,0cdh,025h,0ceh,03ah	; cfd2  .2........8*.%.:
	defb 049h,0cfh,0cbh,067h,020h,015h,021h,0a3h,0cfh,035h,020h,0ebh,036h,006h,021h,085h	; cfe2  I..g .!..5 .6.!.
	defb 0cfh,07eh,0eeh,008h,077h,0cdh,0c7h,0c8h,0c3h,0d9h,0cdh,03eh,014h,0cdh	; cff2  .~..w......>..

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al_D000: Lo que habia en la memoria al
;   grabar: ceros. Al arrancar, aqui van las fichas
;   0xd000..0xd0c0  (192 bytes)
DATA_lo_que_habia_en_la_memoria_al_D000:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d000  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d010  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d020  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d030  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d040  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d050  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d060  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d070  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d080  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d090  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0b0  ................

; ----------------------------------------------------------------------
; DATOS la_ficha_del_que_juega_su_turno: La ficha del que juega: su turno, de
;   1 a 4
;   0xd0c0..0xd0c1  (1 bytes)
DATA_la_ficha_del_que_juega_su_turno:
	defb 000h	; d0c0

; ----------------------------------------------------------------------
; DATOS que_heroe_es: Que heroe es
;   0xd0c1..0xd0c2  (1 bytes)
DATA_que_heroe_es:
	defb 000h	; d0c1

; ----------------------------------------------------------------------
; DATOS sus_hombres: Sus hombres
;   0xd0c2..0xd0c3  (1 bytes)
DATA_sus_hombres:
	defb 000h	; d0c2

; ----------------------------------------------------------------------
; DATOS sus_mp: Sus MP
;   0xd0c3..0xd0c4  (1 bytes)
DATA_sus_mp:
	defb 000h	; d0c3

; ----------------------------------------------------------------------
; DATOS su_ataque: Su ataque
;   0xd0c4..0xd0c5  (1 bytes)
DATA_su_ataque:
	defb 000h	; d0c4

; ----------------------------------------------------------------------
; DATOS su_df: Su DF
;   0xd0c5..0xd0c6  (1 bytes)
DATA_su_df:
	defb 000h	; d0c5

; ----------------------------------------------------------------------
; DATOS su_virtud: Su virtud
;   0xd0c6..0xd0c7  (1 bytes)
DATA_su_virtud:
	defb 000h	; d0c6

; ----------------------------------------------------------------------
; DATOS su_inteligencia: Su inteligencia
;   0xd0c7..0xd0c8  (1 bytes)
DATA_su_inteligencia:
	defb 000h	; d0c7

; ----------------------------------------------------------------------
; DATOS su_fuerza: Su fuerza
;   0xd0c8..0xd0c9  (1 bytes)
DATA_su_fuerza:
	defb 000h	; d0c8

; ----------------------------------------------------------------------
; DATOS su_fama: Su fama
;   0xd0c9..0xd0ca  (1 bytes)
DATA_su_fama:
	defb 000h	; d0c9

; ----------------------------------------------------------------------
; DATOS su_dinero: Su dinero
;   0xd0ca..0xd0cc  (2 bytes)
DATA_su_dinero:
	defb 000h,000h	; d0ca

; ----------------------------------------------------------------------
; DATOS sus_cinco_generales: Sus cinco generales
;   0xd0cc..0xd0d1  (5 bytes)
DATA_sus_cinco_generales:
	defb 000h,000h,000h,000h,000h	; d0cc

; ----------------------------------------------------------------------
; DATOS su_arma: Su arma
;   0xd0d1..0xd0d2  (1 bytes)
DATA_su_arma:
	defb 000h	; d0d1

; ----------------------------------------------------------------------
; DATOS sus_siete_objetos: Sus siete objetos
;   0xd0d2..0xd0d8  (6 bytes)
DATA_sus_siete_objetos:
	defb 000h,000h,000h,000h,000h,000h	; d0d2

; ----------------------------------------------------------------------
; DATOS el_ultimo_de_sus_objetos: El ultimo de sus objetos
;   0xd0d8..0xd0d9  (1 bytes)
DATA_el_ultimo_de_sus_objetos:
	defb 000h	; d0d8

; ----------------------------------------------------------------------
; DATOS en_que_casilla_esta: En que casilla esta
;   0xd0d9..0xd0db  (2 bytes)
DATA_en_que_casilla_esta:
	defb 000h,000h	; d0d9

; ----------------------------------------------------------------------
; DATOS hacia_donde_va: Hacia donde va
;   0xd0db..0xd0dc  (1 bytes)
DATA_hacia_donde_va:
	defb 000h	; d0db

; ----------------------------------------------------------------------
; DATOS los_hombres_que_puede_llevar: Los hombres que puede llevar
;   0xd0dc..0xd0dd  (1 bytes)
DATA_los_hombres_que_puede_llevar:
	defb 000h	; d0dc

; ----------------------------------------------------------------------
; DATOS los_mp_que_puede_llevar: Los MP que puede llevar
;   0xd0dd..0xd0de  (1 bytes)
DATA_los_mp_que_puede_llevar:
	defb 000h	; d0dd

; ----------------------------------------------------------------------
; DATOS los_dados_de_su_ataque: Los dados de su ataque
;   0xd0de..0xd0df  (1 bytes)
DATA_los_dados_de_su_ataque:
	defb 000h	; d0de

; ----------------------------------------------------------------------
; DATOS los_puntos_fijos_de_su_ataque: Los puntos fijos de su ataque
;   0xd0df..0xd0e0  (1 bytes)
DATA_los_puntos_fijos_de_su_ataque:
	defb 000h	; d0df

; ----------------------------------------------------------------------
; DATOS turnos_que_descansa_y_lo_que_gana: Turnos que descansa, y lo que gana
;   0xd0e0..0xd0e1  (1 bytes)
DATA_turnos_que_descansa_y_lo_que_gana:
	defb 000h	; d0e0

; ----------------------------------------------------------------------
; DATOS que_cualidad_gana: Que cualidad gana
;   0xd0e1..0xd0e2  (1 bytes)
DATA_que_cualidad_gana:
	defb 000h	; d0e1

; ----------------------------------------------------------------------
; DATOS sus_avisos_0_retenido_1_enfermo_2: Sus avisos: 0 retenido, 1 enfermo,
;   2 algo que lleva, 3 emboscada, 5 suceso ya visto
;   0xd0e2..0xd0e3  (1 bytes)
DATA_sus_avisos_0_retenido_1_enfermo_2:
	defb 000h	; d0e2

; ----------------------------------------------------------------------
; DATOS la_rutina_que_lo_retiene: La rutina que lo retiene
;   0xd0e3..0xd0e5  (2 bytes)
DATA_la_rutina_que_lo_retiene:
	defb 000h,000h	; d0e3

; ----------------------------------------------------------------------
; DATOS los_hombres_que_le_costara_la_emboscad: Los hombres que le costara la
;   emboscada
;   0xd0e5..0xd0e6  (1 bytes)
DATA_los_hombres_que_le_costara_la_emboscad:
	defb 000h	; d0e5

; ----------------------------------------------------------------------
; DATOS cuantos_generales_tiene: Cuantos generales tiene
;   0xd0e6..0xd0e7  (1 bytes)
DATA_cuantos_generales_tiene:
	defb 000h	; d0e6

; ----------------------------------------------------------------------
; DATOS lo_que_suma_su_arma: Lo que suma su arma
;   0xd0e7..0xd0e8  (1 bytes)
DATA_lo_que_suma_su_arma:
	defb 000h	; d0e7

; ----------------------------------------------------------------------
; DATOS la_ultima_ciudad_en_la_que_ha: La ultima ciudad en la que ha estado
;   0xd0e8..0xd0ea  (2 bytes)
DATA_la_ultima_ciudad_en_la_que_ha:
	defb 000h,000h	; d0e8

; ----------------------------------------------------------------------
; DATOS por_donde_llego_a_ella: Por donde llego a ella
;   0xd0ea..0xd0eb  (1 bytes)
DATA_por_donde_llego_a_ella:
	defb 000h	; d0ea

; ----------------------------------------------------------------------
; DATOS combates_ganados_de_tres_en_tres: Combates ganados, de tres en tres
;   0xd0eb..0xd0ec  (1 bytes)
DATA_combates_ganados_de_tres_en_tres:
	defb 000h	; d0eb

; ----------------------------------------------------------------------
; DATOS cuantas_veces_ha_ido_a_la_cabana: Cuantas veces ha ido a la cabana de
;   Kongming
;   0xd0ec..0xd0ef  (3 bytes)
DATA_cuantas_veces_ha_ido_a_la_cabana:
	defb 000h,000h,000h	; d0ec

; ----------------------------------------------------------------------
; DATOS lo_de_antes_de_las_personas_que: Lo de antes de las personas que
;   juegan
;   0xd0ef..0xd0f0  (1 bytes)
DATA_lo_de_antes_de_las_personas_que:
	defb 000h	; d0ef

; ----------------------------------------------------------------------
; DATOS cuantas_personas_juegan: Cuantas personas juegan
;   0xd0f0..0xd0f1  (1 bytes)
DATA_cuantas_personas_juegan:
	defb 000h	; d0f0

; ----------------------------------------------------------------------
; DATOS a_quien_le_toca_de_1_a: A quien le toca, de 1 a 4
;   0xd0f1..0xd0f2  (1 bytes)
DATA_a_quien_le_toca_de_1_a:
	defb 000h	; d0f1

; ----------------------------------------------------------------------
; DATOS los_generales_que_ya_estan_con_alguien: Los generales que ya estan con
;   alguien
;   0xd0f2..0xd106  (20 bytes)
DATA_los_generales_que_ya_estan_con_alguien:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d0f2  ................
	defb 000h,000h,000h,000h	; d102

; ----------------------------------------------------------------------
; DATOS que_dia_es: Que dia es
;   0xd106..0xd108  (2 bytes)
DATA_que_dia_es:
	defb 000h,000h	; d106

; ----------------------------------------------------------------------
; DATOS lo_que_se_guarda_de_las_casillas: Lo que se guarda de las casillas
;   0xd108..0xd109  (1 bytes)
DATA_lo_que_se_guarda_de_las_casillas:
	defb 000h	; d108

; ----------------------------------------------------------------------
; DATOS las_casillas_de_sucesos_para_guardarla: Las casillas de sucesos, para
;   guardarlas
;   0xd109..0xd200  (247 bytes)
DATA_las_casillas_de_sucesos_para_guardarla:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d109  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d119  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d129  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d139  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d149  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d159  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d169  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d179  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d189  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d199  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1a9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1b9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1c9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1d9  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; d1e9  ................
	defb 000h,000h,000h,000h,000h,000h,000h	; d1f9
