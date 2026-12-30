; ==========================================================================
; Rune Master III - la ciudad, de antes: nadie la carga (disco 2, sector 166, se ejecuta en 8000)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ======================================================================
; CODIGO 0x8000..0x80ac  (172 bytes)
; ======================================================================


entra_en_la_ciudad:		; La carga la partida en 8000. Cinco sitios: plaza, armas, objetos, monos y salir
	ld hl,(0cfbfh)		;8000   ; donde se escriben los numeros
	ld (080b7h),hl		;8003   ; lo que hay de fuera se queda como estaba
	ld a,(0d0dbh)		;8006   ; por donde venia: si cae, vuelve aqui
	ld (0d0eah),a		;8009   ; por donde llego a ella
	ld hl,(0d0d9h)		;800c   ; esta casilla es a la que volvera
	ld (0d0e8h),hl		;800f   ; la ultima ciudad en la que ha estado
	xor a			;8012
	ld (0829fh),a		;8013   ; por que idea va el ordenador
	ld a,009h		;8016   ; la musica de la ciudad
	call 0c872h		;8018   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0ddh)		;801b   ; en la ciudad se recuperan todos los MP
	ld (0d0c3h),a		;801e   ; sus MP
	call pon_los_mp		;8021   ; los MP, en el marco
	ld a,(0d0e2h)		;8024   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	and 0fdh		;8027   ; bit 1: ya no esta enfermo
	ld (0d0e2h),a		;8029   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
elige_sitio:
	ld hl,082cbh		;802c   ; la orden que limpia la ventana
	call 0c806h		;802f   ; da al VDP la orden de 15 bytes de HL
	call 0c857h		;8032   ; el menu ocupa la ventana de la derecha
	ld hl,088c2h		;8035   ; menu de la ciudad
	ld e,068h		;8038
	ld d,010h		;803a   ; el menu
	call 0c854h		;803c   ; escribe el texto de HL en la columna E y la linea D
	ld a,001h		;803f   ; empieza por la plaza
	ld (082dah),a		;8041   ; la opcion senalada
a_donde_va:
	call 0c86ch		;8044   ; con acarreo si el que juega ahora lo lleva el ordenador
	call c,piensa_a_donde_ir		;8047   ; una persona usa las flechas
	ld hl,082bch		;804a
	call 0c806h		;804d   ; da al VDP la orden de 15 bytes de HL
	ld a,(082dah)		;8050   ; la flecha, en su fila
	dec a			;8053
	add a,a			;8054
	add a,a			;8055
	add a,a			;8056
	add a,a			;8057
	add a,020h		;8058
	ld (082b3h),a		;805a   ; su linea
	ld hl,082adh		;805d   ; la orden que pinta la flecha
	call 0c806h		;8060   ; la flecha
	call 0c86ch		;8063   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp c,el_ordenador_entra		;8066
que_arma:
	call espera_un_cuadro		;8069   ; un cuadro
	ld a,(0cf49h)		;806c   ; lo que se acaba de apretar
	bit 0,a		;806f   ; arriba
	jr nz,$+79		;8071
	bit 1,a		;8073   ; bit 1: que diga que no
	jr nz,$+94		;8075
	bit 4,a		;8077   ; la barra
	jr nz,entra_en_el_sitio		;8079
	bit 5,a		;807b   ; SHIFT
	jr z,que_arma		;807d
	ld a,013h		;807f   ; SHIFT: a la puerta
	call 0c872h		;8081   ; toca lo que diga A y, si es musica, la apunta
	ld a,005h		;8084   ; la ultima opcion es salir
	ld (082dah),a		;8086   ; la opcion senalada
	jp a_donde_va		;8089
entra_en_el_sitio:
	ld a,014h		;808c   ; ruido de aceptar
	call 0c872h		;808e   ; toca lo que diga A y, si es musica, la apunta
	ld hl,082cbh		;8091   ; la orden que limpia la ventana
	call 0c806h		;8094   ; da al VDP la orden de 15 bytes de HL
	call 0c80fh		;8097   ; limpia el cuadro de texto
	ld a,(082dah)		;809a   ; la opcion senalada
	dec a			;809d
	add a,a			;809e
	ld hl,080ach		;809f   ; las cinco ordenes
	add a,l			;80a2
	ld l,a			;80a3
	jr nc,L_80A7		;80a4
	inc h			;80a6   ; la direccion de la rutina
L_80A7:
	ld a,(hl)			;80a7
	inc hl			;80a8
	ld h,(hl)			;80a9
	ld l,a			;80aa
	jp (hl)			;80ab   ; salta ahi

; ----------------------------------------------------------------------
; DATOS las_cinco_ordenes: Las cinco ordenes
;   0x80ac..0x80b6  (10 bytes)
DATA_las_cinco_ordenes:
	defb 0e6h,082h,080h,083h,025h,085h,0d3h,086h,0b6h,080h	; 80ac  ....%.....

; ======================================================================
; CODIGO 0x80b6..0x8103  (77 bytes)
; ======================================================================


sale_de_la_ciudad:
	ld hl,00000h		;80b6
	ld (0cfbfh),hl		;80b9   ; las cifras del numero
	call 00f87h		;80bc   ; calla
	ret			;80bf
sitio_anterior:
	ld a,013h		;80c0   ; ruido de mover la flecha
	call 0c872h		;80c2   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;80c5   ; la opcion senalada
	dec a			;80c8
	jr nz,L_80CD		;80c9
	ld a,005h		;80cb   ; antes de la primera, la ultima
L_80CD:
	ld (082dah),a		;80cd   ; la opcion senalada
	jp a_donde_va		;80d0
sitio_siguiente:
	ld a,013h		;80d3   ; ruido de mover la flecha
	call 0c872h		;80d5   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;80d8   ; la opcion senalada
	cp 005h		;80db
	jr nz,L_80E0		;80dd
	xor a			;80df   ; despues de la ultima, la primera
L_80E0:
	inc a			;80e0
	ld (082dah),a		;80e1   ; la opcion senalada
	jp a_donde_va		;80e4
piensa_a_donde_ir:		; El ordenador mira por turno: hombres, armas, objetos, monos y salir
	ld hl,091efh		;80e7   ; que contesta ante un si o no
	ld (0cfa9h),hl		;80ea   ; que hace el ordenador ante un si o no
	ld hl,(0d0cah)		;80ed   ; sin dinero, fuera
	ld a,l			;80f0
	or h			;80f1   ; ni una moneda
	jr z,$+27		;80f2
	ld a,(0829fh)		;80f4   ; cada vez, lo siguiente
	inc a			;80f7
	ld (0829fh),a		;80f8   ; por que idea va el ordenador
	dec a			;80fb
	ld hl,08103h		;80fc   ; lo que mira el ordenador, por turno
	call palabra_a		;80ff
	jp (hl)			;8102   ; salta ahi

; ----------------------------------------------------------------------
; DATOS lo_que_mira_el_ordenador_por_turno: Lo que mira el ordenador, por
;   turno
;   0x8103..0x810d  (10 bytes)
DATA_lo_que_mira_el_ordenador_por_turno:
	defb 019h,081h,045h,081h,0a6h,081h,032h,081h,00dh,081h	; 8103  ..E...2...

; ======================================================================
; CODIGO 0x810d..0x829f  (402 bytes)
; ======================================================================


se_va:
	ld a,005h		;810d
	ld (082dah),a		;810f   ; la opcion senalada
	ret			;8112
el_ordenador_entra:
	call 0c86fh		;8113   ; los 30 cuadros que el ordenador espera antes de contestar
	jp entra_en_el_sitio		;8116
le_faltan_hombres:
	ld hl,(0d0dch)		;8119   ; los que caben
	ld h,000h		;811c
	ld a,0a0h		;811e   ; A0: 160 de 256
	call multiplica_por_un_byte		;8120   ; HL por A, y se queda con lo de encima
	ld a,(0d0c2h)		;8123   ; con menos del 62 %, va a la plaza
	cp l			;8126
	jr nc,$-64		;8127
	ld a,001h		;8129
	ld (082dah),a		;812b   ; la opcion senalada
	ld (082a0h),a		;812e   ; que diga que si
	ret			;8131
completa_los_hombres:
	ld a,(0d0dch)		;8132   ; los hombres que puede llevar
	ld c,a			;8135
	ld a,(0d0c2h)		;8136   ; sus hombres
	cp c			;8139
	jr z,$-83		;813a
	ld a,001h		;813c
	ld (082dah),a		;813e   ; la opcion senalada
	ld (082a0h),a		;8141   ; lo que contestara el ordenador
	ret			;8144
le_falta_arma:
	ld a,(0d0d1h)		;8145   ; su arma
	cp 00dh		;8148   ; 0D: la mejor
	jr nc,$-99		;814a
	ld hl,(0d0cah)		;814c   ; su dinero
	ld de,0012ch		;814f   ; cien monedas, la mas barata
	or a			;8152
	sbc hl,de		;8153
	jr c,$-110		;8155
	ld a,002h		;8157
	ld (082dah),a		;8159   ; manda la idea
	ret			;815c
el_ordenador_compra_el_arma:
	call 0c86fh		;815d   ; los 30 cuadros que el ordenador espera antes de contestar
	jp compra_el_arma		;8160
piensa_que_arma:		; La mas cara que pueda pagar, si es mejor que la suya
	ld hl,(0d0cah)		;8163   ; su dinero
	ex de,hl			;8166
	ld c,006h		;8167   ; de la mejor a la peor
mira_un_arma:
	ld a,c			;8169
	dec a			;816a
	ld hl,08519h		;816b   ; lo que cuesta cada arma
	call palabra_a		;816e   ; el precio de esa arma
	scf			;8171
	sbc hl,de		;8172
	jr c,es_mejor		;8174   ; le llega
	dec c			;8176
	jr nz,mira_un_arma		;8177
no_compra_arma:
	xor a			;8179
	ld (082dbh),a		;817a   ; en que hoja de la lista esta
	ld a,005h		;817d
	ld (082dah),a		;817f   ; la opcion senalada
	ret			;8182
es_mejor:
	ld a,(0d0d1h)		;8183   ; su arma
	or a			;8186
	jr z,L_818E		;8187
	sub 007h		;8189   ; las armas van del 8 al 13
	cp c			;818b
	jr nc,no_compra_arma		;818c   ; la suya es igual o mejor: nada
L_818E:
	ld a,c			;818e
	cp 005h		;818f
	jr nc,L_819B		;8191   ; las cuatro primeras, en la primera hoja
	ld (082dah),a		;8193   ; la opcion senalada
	xor a			;8196
	ld (082dbh),a		;8197   ; en que hoja de la lista esta
	ret			;819a
L_819B:
	sub 004h		;819b
	ld (082dah),a		;819d   ; la opcion senalada
	ld a,001h		;81a0
	ld (082dbh),a		;81a2   ; en que hoja de la lista esta
	ret			;81a5
le_faltan_objetos:
	ld hl,0d0d2h		;81a6   ; sus siete objetos
	ld bc,00700h		;81a9   ; siete huecos
L_81AC:
	ld a,(hl)			;81ac
	inc hl			;81ad
	or a			;81ae
	jr nz,L_81B2		;81af
	inc c			;81b1
L_81B2:
	djnz L_81AC		;81b2
	ld a,c			;81b4
	or a			;81b5
	jp z,piensa_a_donde_ir		;81b6   ; el ordenador mira por turno
	ld hl,(0d0cah)		;81b9   ; su dinero
	ld de,000c8h		;81bc   ; doscientas monedas
	or a			;81bf
	sbc hl,de		;81c0
	jp c,piensa_a_donde_ir		;81c2   ; menos de doscientas
	ld a,003h		;81c5
	ld (082dah),a		;81c7   ; la opcion senalada
	ret			;81ca
el_ordenador_compra_el_objeto:
	call 0c86fh		;81cb   ; los 30 cuadros que el ordenador espera antes de contestar
	jp compra_el_objeto		;81ce
el_caballo:
	ld hl,(0d0cah)		;81d1   ; su dinero
	ld de,00bb8h		;81d4   ; quinientas
	or a			;81d7
	sbc hl,de		;81d8
	jr c,piensa_que_objeto		;81da
	ld a,064h		;81dc
	call azar_hasta		;81de
	cp 014h		;81e1
	jr nc,piensa_que_objeto		;81e3
	ld a,005h		;81e5
	jp marca_el_objeto		;81e7
piensa_que_objeto:
	ld hl,0d0d2h		;81ea   ; sus siete objetos
	ld bc,00700h		;81ed
	ld d,000h		;81f0   ; cuenta los huecos y las pildoras
L_81F2:
	ld a,(hl)			;81f2
	inc hl			;81f3
	or a			;81f4
	jr nz,L_81F8		;81f5
	inc d			;81f7
L_81F8:
	sub 001h		;81f8
	jr c,L_8201		;81fa
	cp 003h		;81fc
	jr nc,L_8201		;81fe
	inc c			;8200
L_8201:
	djnz L_81F2		;8201
	ld a,d			;8203
	or a			;8204
	jp z,L_8295		;8205
	ld a,c			;8208
	cp 003h		;8209
	jr c,L_8242		;820b
	ld a,064h		;820d   ; de 0 a 99
	call azar_hasta		;820f
	ld c,a			;8212
	ld a,(0d0d1h)		;8213   ; su arma
	cp 00dh		;8216   ; la mejor es la 13
	ld a,c			;8218
	jr z,L_821F		;8219
	cp 032h		;821b
	jr nc,L_8295		;821d
L_821F:
	cp 019h		;821f
	jr nc,L_8232		;8221
	ld hl,(0d0cah)		;8223   ; su dinero
	ld de,00320h		;8226
	sbc hl,de		;8229
	jr c,L_8295		;822b
	ld a,004h		;822d
	jp marca_el_objeto		;822f
L_8232:
	ld hl,(0d0cah)		;8232   ; su dinero
	ld de,00bb8h		;8235   ; quinientas
	or a			;8238
	sbc hl,de		;8239
	jr c,L_8242		;823b
	ld a,006h		;823d   ; mira si lleva el objeto 6, que es el caballo: tenia que ser el 5
	jp marca_el_objeto		;823f
L_8242:
	ld a,(0d0dch)		;8242   ; los hombres que puede llevar
	cp 050h		;8245
	jr c,L_8258		;8247
	ld hl,(0d0cah)		;8249   ; su dinero
	ld de,003e8h		;824c
	sbc hl,de		;824f
	jr c,L_8258		;8251
	ld a,003h		;8253
	jp marca_el_objeto		;8255
L_8258:
	ld a,(0d0dch)		;8258   ; la de cincuenta, si le caben 35
	cp 028h		;825b
	jr c,la_barata		;825d
	ld hl,(0d0cah)		;825f   ; su dinero
	ld de,001f4h		;8262
	sbc hl,de		;8265
	jr c,la_barata		;8267
	ld a,002h		;8269
	jp marca_el_objeto		;826b
la_barata:
	or a			;826e
	ld hl,(0d0cah)		;826f   ; su dinero
	ld de,000c8h		;8272
	sbc hl,de		;8275
	jr c,L_8295		;8277
	ld a,001h		;8279
	jp marca_el_objeto		;827b
marca_el_objeto:
	cp 005h		;827e
	jr nc,L_828A		;8280   ; las cuatro primeras, en la primera hoja
	ld (082dah),a		;8282   ; la opcion senalada
	xor a			;8285
	ld (082dbh),a		;8286   ; en que hoja de la lista esta
	ret			;8289
L_828A:
	sub 004h		;828a
	ld (082dah),a		;828c   ; la opcion senalada
	ld a,001h		;828f
	ld (082dbh),a		;8291   ; en que hoja de la lista esta
	ret			;8294
L_8295:
	xor a			;8295
	ld (082dbh),a		;8296   ; en que hoja de la lista esta
	ld a,005h		;8299
	ld (082dah),a		;829b   ; la opcion senalada
	ret			;829e

; ----------------------------------------------------------------------
; DATOS por_que_idea_va_el_ordenador: Por que idea va el ordenador
;   0x829f..0x82a0  (1 bytes)
DATA_por_que_idea_va_el_ordenador:
	defb 000h	; 829f

; ----------------------------------------------------------------------
; DATOS lo_que_contestara_el_ordenador: Lo que contestara el ordenador
;   0x82a0..0x82a1  (1 bytes)
DATA_lo_que_contestara_el_ordenador:
	defb 000h	; 82a0

; ======================================================================
; CODIGO 0x82a1..0x82ad  (12 bytes)
; ======================================================================


espera_un_cuadro:
	xor a			;82a1
	ld (0cf53h),a		;82a2   ; cuenta de cuadros
L_82A5:
	ld a,(0cf53h)		;82a5   ; la interrupcion lo sube
	or a			;82a8
	ret nz			;82a9
	jp L_82A5		;82aa

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha: La orden que pinta la flecha
;   0x82ad..0x82b3  (6 bytes)
DATA_la_orden_que_pinta_la_flecha:
	defb 020h,000h,0c0h,000h,060h,000h	; 82ad

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x82b3..0x82cb  (24 bytes)
DATA_su_linea:
	defb 020h,000h,008h,000h,008h,000h,000h,000h,0d0h,000h,000h,000h,000h,060h,000h,020h	; 82b3   ............`. 
	defb 000h,008h,000h,050h,000h,000h,000h,0c0h	; 82c3  ...P....

; ----------------------------------------------------------------------
; DATOS la_orden_que_limpia_la_ventana: La orden que limpia la ventana
;   0x82cb..0x82da  (15 bytes)
DATA_la_orden_que_limpia_la_ventana:
	defb 000h,000h,000h,000h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0c0h	; 82cb  ........8.p....

; ----------------------------------------------------------------------
; DATOS la_opcion_senalada: La opcion senalada
;   0x82da..0x82db  (1 bytes)
DATA_la_opcion_senalada:
	defb 000h	; 82da

; ----------------------------------------------------------------------
; DATOS en_que_hoja_de_la_lista_esta: En que hoja de la lista esta
;   0x82db..0x82e6  (11 bytes)
DATA_en_que_hoja_de_la_lista_esta:
	defb 000h,000h,000h,020h,000h,0e0h,0ffh,001h,000h,0ffh,0ffh	; 82db  ... .......

; ======================================================================
; CODIGO 0x82e6..0x8371  (139 bytes)
; ======================================================================


plaza:		; «Los que quieran luchar por la justicia, que vengan»
	ld hl,08371h		;82e6   ; el dibujo de los voluntarios
	call 0c806h		;82e9   ; da al VDP la orden de 15 bytes de HL
	call 0c85ah		;82ec   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,0888fh		;82ef   ; «Quien quiera luchar por la justicia»
	call 0c851h		;82f2   ; el que llama a los voluntarios
	ld a,(0d0c2h)		;82f5   ; los que le faltan
	ld c,a			;82f8
	ld a,(0d0dch)		;82f9   ; los hombres que puede llevar
	sub c			;82fc
	or a			;82fd
	jr z,nadie_viene		;82fe   ; ya esta completo
	ld l,a			;8300
	ld h,000h		;8301
	push hl			;8303
	call numero		;8304   ; HL en cinco letras
	ld hl,08b24h		;8307   ; las tres ultimas cifras
	ld (0cfbfh),hl		;830a   ; los que se han apuntado
	ld hl,08a34h		;830d   ; pregunta si los contrata
	call 0c851h		;8310   ; escribe el texto de HL en el cuadro
	ld hl,08b22h		;8313   ; las cinco cifras
	ld (0cfbfh),hl		;8316   ; las cifras del numero
	ld a,(0cfb1h)		;8319   ; la respuesta
	or a			;831c
	pop hl			;831d
	jp nz,elige_sitio		;831e
	push hl			;8321
	ld de,(0d0cah)		;8322   ; dos monedas cada uno
	srl d		;8326   ; la mitad del dinero: a dos monedas cada uno
	rr e		;8328
	sbc hl,de		;832a   ; si no le llega, los que pueda pagar
	pop hl			;832c
	jr c,paga_a_los_hombres		;832d
	ex de,hl			;832f
paga_a_los_hombres:
	push hl			;8330
	ld a,(0d0c2h)		;8331   ; sus hombres
	add a,l			;8334   ; los nuevos
	ld (0d0c2h),a		;8335   ; sus hombres
	add hl,hl			;8338   ; dos monedas por hombre
	ex de,hl			;8339
	ld hl,(0d0cah)		;833a   ; su dinero
	or a			;833d
	sbc hl,de		;833e
	ld (0d0cah),hl		;8340   ; su dinero
	call pon_el_dinero		;8343
	call pon_los_hombres		;8346
	pop hl			;8349   ; los hombres y el dinero, en el marco
	call numero		;834a   ; HL en cinco letras
	ld hl,08b24h		;834d   ; las tres ultimas cifras
	ld (0cfbfh),hl		;8350   ; las cifras del numero
	ld hl,088aeh		;8353   ; cuantos han entrado
	call 0c851h		;8356   ; escribe el texto de HL en el cuadro
	ld hl,08b22h		;8359   ; cuantos han entrado
	ld (0cfbfh),hl		;835c   ; las cifras del numero
	call 0c80fh		;835f   ; limpia el cuadro de texto
	jp elige_sitio		;8362
nadie_viene:		; Con todos los hombres no se apunta nadie
	ld hl,089f9h		;8365   ; «No se ha presentado nadie»
	call 0c851h		;8368   ; escribe el texto de HL en el cuadro
	call 0c80fh		;836b   ; limpia el cuadro de texto
	jp elige_sitio		;836e

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_de_los_voluntarios: La orden del dibujo de los
;   voluntarios
;   0x8371..0x8380  (15 bytes)
DATA_la_orden_del_dibujo_de_los_voluntarios:
	defb 000h,000h,070h,001h,090h,000h,000h,002h,070h,000h,070h,000h,000h,000h,0d0h	; 8371  ..p.....p.p....

; ======================================================================
; CODIGO 0x8380..0x84d6  (342 bytes)
; ======================================================================


tienda_de_armas:
	ld hl,084f4h		;8380   ; el armero
	call 0c806h		;8383   ; da al VDP la orden de 15 bytes de HL
	ld hl,08838h		;8386   ; el armero saluda
	call 0c851h		;8389   ; escribe el texto de HL en el cuadro
	xor a			;838c   ; la primera hoja
	ld (082dbh),a		;838d   ; en que hoja de la lista esta
	ld a,001h		;8390
	ld (082dah),a		;8392   ; la opcion senalada
hoja_de_armas:
	call 0c86ch		;8395   ; con acarreo si el que juega ahora lo lleva el ordenador
	call c,piensa_que_arma		;8398   ; la mas cara que pueda pagar, si es mejor que la suya
	call 0c857h		;839b   ; pasa la ventana de la derecha, columna a columna
	ld a,(082dbh)		;839e   ; en que hoja de la lista esta
	ld hl,08503h		;83a1   ; las dos hojas de armas
	call palabra_a		;83a4
	ld e,050h		;83a7   ; la lista de esta hoja
	ld d,010h		;83a9
	call 0c854h		;83ab   ; escribe el texto de HL en la columna E y la linea D
flecha_de_armas:
	ld hl,084e5h		;83ae   ; la orden que borra las flechas
	call 0c806h		;83b1   ; da al VDP la orden de 15 bytes de HL
	ld a,(082dah)		;83b4   ; la flecha, en su fila
	dec a			;83b7
	add a,a			;83b8
	add a,a			;83b9
	add a,a			;83ba
	add a,a			;83bb
	add a,020h		;83bc
	ld (084dch),a		;83be   ; la linea de la flecha
	ld hl,084d6h		;83c1   ; la orden que pinta la flecha de las armas
	call 0c806h		;83c4   ; la flecha
	call 0c86ch		;83c7   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp c,el_ordenador_compra_el_arma		;83ca
que_objeto:
	call espera_un_cuadro		;83cd   ; un cuadro
	ld a,(0cf49h)		;83d0   ; lo que se acaba de apretar
	bit 0,a		;83d3   ; arriba
	jr nz,arma_anterior		;83d5   ; arriba
	bit 1,a		;83d7   ; bit 1: que diga que no
	jr nz,arma_siguiente		;83d9
	bit 2,a		;83db   ; izquierda: la opcion de antes
	jr nz,otra_hoja_de_armas		;83dd
	bit 3,a		;83df   ; derecha
	jr nz,otra_hoja_de_armas		;83e1
	bit 4,a		;83e3   ; la barra
	jr nz,compra_el_arma		;83e5
	bit 5,a		;83e7   ; SHIFT
	jr z,que_objeto		;83e9
	ld a,013h		;83eb   ; SHIFT: a la puerta
	call 0c872h		;83ed   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dbh)		;83f0   ; en que hoja de la lista esta
	ld hl,08507h		;83f3   ; cuantas opciones tiene cada hoja
	call byte_a		;83f6
	ld (082dah),a		;83f9   ; la opcion senalada
	jp flecha_de_armas		;83fc
arma_anterior:
	ld a,013h		;83ff   ; ruido de mover la flecha
	call 0c872h		;8401   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;8404   ; la opcion senalada
	dec a			;8407
	jr nz,L_8413		;8408
	ld a,(082dbh)		;840a   ; en que hoja de la lista esta
	ld hl,08507h		;840d   ; cuantas opciones tiene cada hoja
	call byte_a		;8410
L_8413:
	ld (082dah),a		;8413   ; la opcion senalada
	jp flecha_de_armas		;8416
arma_siguiente:
	ld a,013h		;8419   ; ruido de mover la flecha
	call 0c872h		;841b   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;841e   ; la opcion senalada
	ld c,a			;8421
	ld a,(082dbh)		;8422   ; en que hoja de la lista esta
	ld hl,08507h		;8425   ; cuantas opciones tiene cada hoja
	call byte_a		;8428
	cp c			;842b
	jr nz,L_8430		;842c
	ld c,000h		;842e
L_8430:
	inc c			;8430
	ld a,c			;8431
	ld (082dah),a		;8432   ; la opcion senalada
	jp flecha_de_armas		;8435
compra_el_arma:
	ld a,014h		;8438   ; ruido de aceptar
	call 0c872h		;843a   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;843d   ; la opcion senalada
	ld c,a			;8440
	ld a,(082dbh)		;8441   ; en que hoja de la lista esta
	or a			;8444
	jr z,L_844A		;8445
	ld a,(08507h)		;8447   ; las de la segunda hoja van detras
L_844A:
	add a,c			;844a   ; las de la segunda hoja van detras
	dec a			;844b
	ld hl,08509h		;844c   ; que hace cada opcion
	call palabra_a		;844f
	jp (hl)			;8452   ; salta ahi
otra_hoja_de_armas:
	ld a,013h		;8453   ; ruido de mover la flecha
	call 0c872h		;8455   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dbh)		;8458   ; en que hoja de la lista esta
	xor 001h		;845b
	ld (082dbh),a		;845d   ; en que hoja de la lista esta
	ld a,001h		;8460
	ld (082dah),a		;8462   ; la opcion senalada
	jp hoja_de_armas		;8465
arma_de_la_segunda_hoja:
	ld a,(082dah)		;8468   ; la opcion senalada
	add a,004h		;846b
	ld (086d2h),a		;846d   ; lo que se compra, de 1 en adelante
	jp L_8479		;8470
arma_de_la_primera_hoja:
	ld a,(082dah)		;8473   ; la opcion senalada
	ld (086d2h),a		;8476   ; lo que se compra, de 1 en adelante
L_8479:
	ld hl,08519h		;8479   ; siete huecos: el primero es del arma
	dec a			;847c
	call palabra_a		;847d
	ex de,hl			;8480
	ld hl,(0d0cah)		;8481   ; su dinero
	or a			;8484   ; no le llega
	sbc hl,de		;8485
	jr c,L_84C4		;8487
	ld (0d0cah),hl		;8489   ; su dinero
	ld hl,0d0d1h		;848c   ; su arma
	ld a,(hl)			;848f   ; 0: no lleva ninguna
	or a			;8490
	jr z,L_8495		;8491
	sub 007h		;8493
L_8495:
	ld c,a			;8495
	ld a,(0d0dfh)		;8496   ; los puntos fijos de su ataque
	sub c			;8499   ; quita lo que sumaba la de antes
	ld bc,(086d2h)		;849a   ; lo que se compra, de 1 en adelante
	add a,c			;849e   ; y suma lo de la nueva
	cp 00ah		;849f
	jr c,L_84A5		;84a1
	ld a,009h		;84a3   ; no mas de 9
L_84A5:
	ld (0d0dfh),a		;84a5   ; los puntos fijos de su ataque
	ld a,c			;84a8   ; y lo que suma, para despues
	ld (0d0e7h),a		;84a9   ; lo que suma su arma
	add a,007h		;84ac   ; se apunta en el primer hueco
	ld (hl),a			;84ae
	call 0c80fh		;84af   ; limpia el cuadro de texto
	ld hl,08a21h		;84b2   ; el armero se despide
	call 0c851h		;84b5   ; escribe el texto de HL en el cuadro
	call pinta_los_objetos		;84b8   ; los ocho huecos, en dos filas de cuatro
	call pon_el_dinero		;84bb
	call pon_el_ataque		;84be
	jp hoja_de_armas		;84c1
L_84C4:
	call 0c80fh		;84c4   ; limpia el cuadro de texto
	ld hl,089ech		;84c7
	call 0c851h		;84ca   ; escribe el texto de HL en el cuadro
	jp flecha_de_armas		;84cd
no_le_llega_para_el_arma:
	call 0c80fh		;84d0   ; limpia el cuadro de texto
	jp elige_sitio		;84d3

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha_de: La orden que pinta la flecha de las
;   armas
;   0x84d6..0x84dc  (6 bytes)
DATA_la_orden_que_pinta_la_flecha_de:
	defb 020h,000h,0c0h,000h,048h,000h	; 84d6

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_flecha: La linea de la flecha
;   0x84dc..0x84e5  (9 bytes)
DATA_la_linea_de_la_flecha:
	defb 020h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 84dc   ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_las_flechas: La orden que borra las flechas
;   0x84e5..0x84f4  (15 bytes)
DATA_la_orden_que_borra_las_flechas:
	defb 000h,000h,000h,000h,048h,000h,020h,000h,008h,000h,050h,000h,000h,000h,0c0h	; 84e5  ....H. ...P....

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_del_armero: La orden del dibujo del armero
;   0x84f4..0x8503  (15 bytes)
DATA_la_orden_del_dibujo_del_armero:
	defb 038h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0d0h	; 84f4  8.......8.p....

; ----------------------------------------------------------------------
; DATOS las_dos_hojas_de_armas: Las dos hojas de armas
;   0x8503..0x8507  (4 bytes)
DATA_las_dos_hojas_de_armas:
	defb 0edh,088h,038h,089h	; 8503

; ----------------------------------------------------------------------
; DATOS cuantas_opciones_tiene_cada_hoja: Cuantas opciones tiene cada hoja
;   0x8507..0x8509  (2 bytes)
DATA_cuantas_opciones_tiene_cada_hoja:
	defb 005h,003h	; 8507

; ----------------------------------------------------------------------
; DATOS que_hace_cada_opcion: Que hace cada opcion
;   0x8509..0x8519  (16 bytes)
DATA_que_hace_cada_opcion:
	defb 073h,084h,073h,084h,073h,084h,073h,084h,0d0h,084h,068h,084h,068h,084h,0d0h,084h	; 8509  s.s.s.s...h.h...

; ----------------------------------------------------------------------
; DATOS lo_que_cuesta_cada_arma: Lo que cuesta cada arma
;   0x8519..0x8525  (12 bytes)
DATA_lo_que_cuesta_cada_arma:
	defb 02ch,001h,020h,003h,0b0h,004h,0d0h,007h,080h,00ch,094h,011h	; 8519  ,. .........

; ======================================================================
; CODIGO 0x8525..0x867d  (344 bytes)
; ======================================================================


tienda_de_objetos:
	ld hl,086b1h		;8525   ; el armero
	call 0c806h		;8528   ; da al VDP la orden de 15 bytes de HL
	ld hl,08869h		;852b   ; el armero saluda
	call 0c851h		;852e   ; escribe el texto de HL en el cuadro
	xor a			;8531   ; la primera hoja
	ld (082dbh),a		;8532   ; en que hoja de la lista esta
	ld a,001h		;8535
	ld (082dah),a		;8537   ; la opcion senalada
hoja_de_objetos:
	call 0c86ch		;853a   ; con acarreo si el que juega ahora lo lleva el ordenador
	call c,el_caballo		;853d
	call 0c857h		;8540   ; pasa la ventana de la derecha, columna a columna
	ld a,(082dbh)		;8543   ; en que hoja de la lista esta
	ld hl,0869bh		;8546   ; las dos hojas de objetos
	call palabra_a		;8549
	ld e,050h		;854c   ; la lista de esta hoja
	ld d,010h		;854e
	call 0c854h		;8550   ; escribe el texto de HL en la columna E y la linea D
flecha_de_objetos:
	ld hl,0868ch		;8553
	call 0c806h		;8556   ; da al VDP la orden de 15 bytes de HL
	ld a,(082dah)		;8559   ; la flecha, en su fila
	dec a			;855c
	add a,a			;855d
	add a,a			;855e
	add a,a			;855f
	add a,a			;8560
	add a,020h		;8561
	ld (08683h),a		;8563
	ld hl,0867dh		;8566   ; la orden que pinta la flecha de los objetos
	call 0c806h		;8569   ; la flecha
	call 0c86ch		;856c   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp c,el_ordenador_compra_el_objeto		;856f
L_8572:
	call espera_un_cuadro		;8572   ; un cuadro
	ld a,(0cf49h)		;8575   ; lo que se acaba de apretar
	bit 0,a		;8578   ; arriba
	jr nz,objeto_anterior		;857a   ; arriba
	bit 1,a		;857c   ; bit 1: que diga que no
	jr nz,objeto_siguiente		;857e
	bit 2,a		;8580   ; izquierda: la opcion de antes
	jr nz,otra_hoja_de_objetos		;8582
	bit 3,a		;8584   ; derecha
	jr nz,otra_hoja_de_objetos		;8586
	bit 4,a		;8588   ; la barra
	jr nz,compra_el_objeto		;858a
	bit 5,a		;858c   ; SHIFT
	jr z,L_8572		;858e
	ld a,013h		;8590   ; SHIFT: a la puerta
	call 0c872h		;8592   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dbh)		;8595   ; en que hoja de la lista esta
	ld hl,0869fh		;8598
	call byte_a		;859b
	ld (082dah),a		;859e   ; la opcion senalada
	jp flecha_de_objetos		;85a1
objeto_anterior:
	ld a,013h		;85a4   ; ruido de mover la flecha
	call 0c872h		;85a6   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;85a9   ; la opcion senalada
	dec a			;85ac
	jr nz,L_85B8		;85ad
	ld a,(082dbh)		;85af   ; en que hoja de la lista esta
	ld hl,0869fh		;85b2
	call byte_a		;85b5
L_85B8:
	ld (082dah),a		;85b8   ; la opcion senalada
	jp flecha_de_objetos		;85bb
objeto_siguiente:
	ld a,013h		;85be   ; ruido de mover la flecha
	call 0c872h		;85c0   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;85c3   ; la opcion senalada
	ld c,a			;85c6
	ld a,(082dbh)		;85c7   ; en que hoja de la lista esta
	ld hl,0869fh		;85ca
	call byte_a		;85cd
	cp c			;85d0
	jr nz,L_85D5		;85d1
	ld c,000h		;85d3
L_85D5:
	inc c			;85d5
	ld a,c			;85d6
	ld (082dah),a		;85d7   ; la opcion senalada
	jp flecha_de_objetos		;85da
compra_el_objeto:
	ld a,014h		;85dd   ; ruido de aceptar
	call 0c872h		;85df   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;85e2   ; la opcion senalada
	ld c,a			;85e5
	ld a,(082dbh)		;85e6   ; en que hoja de la lista esta
	or a			;85e9
	jr z,L_85EF		;85ea
	ld a,(0869fh)		;85ec   ; las de la segunda hoja van detras
L_85EF:
	add a,c			;85ef   ; las de la segunda hoja van detras
	dec a			;85f0
	ld hl,086a1h		;85f1
	call palabra_a		;85f4
	jp (hl)			;85f7   ; salta ahi
otra_hoja_de_objetos:
	ld a,013h		;85f8   ; ruido de mover la flecha
	call 0c872h		;85fa   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dbh)		;85fd   ; en que hoja de la lista esta
	xor 001h		;8600
	ld (082dbh),a		;8602   ; en que hoja de la lista esta
	ld a,001h		;8605
	ld (082dah),a		;8607   ; la opcion senalada
	jp hoja_de_objetos		;860a
objeto_de_la_segunda_hoja:
	ld a,(082dah)		;860d   ; la opcion senalada
	add a,004h		;8610
	ld (086d2h),a		;8612   ; lo que se compra, de 1 en adelante
	jp L_861E		;8615
objeto_de_la_primera_hoja:
	ld a,(082dah)		;8618   ; la opcion senalada
	ld (086d2h),a		;861b   ; lo que se compra, de 1 en adelante
L_861E:
	ld hl,0d0d2h		;861e   ; siete huecos: el primero es del arma
	ld b,007h		;8621
	xor a			;8623
busca_el_hueco:
	cp (hl)			;8624
	jr z,lo_mete		;8625   ; hueco libre
	inc hl			;8627
	djnz busca_el_hueco		;8628   ; el siguiente
	call 0c80fh		;862a   ; limpia el cuadro de texto
	ld hl,08a0ch		;862d   ; ya no puede llevar mas
	call 0c851h		;8630   ; escribe el texto de HL en el cuadro
	jp hoja_de_objetos		;8633
lo_mete:
	push hl			;8636   ; lo que cuesta
	ld hl,086c0h		;8637   ; lo que cuesta cada objeto
	ld a,(086d2h)		;863a   ; lo que se compra, de 1 en adelante
	dec a			;863d
	call palabra_a		;863e
	ex de,hl			;8641
	ld hl,(0d0cah)		;8642   ; su dinero
	or a			;8645   ; no le llega
	sbc hl,de		;8646
	pop de			;8648
	jr c,L_866B		;8649
	ld (0d0cah),hl		;864b   ; su dinero
	ld a,(086d2h)		;864e   ; el objeto, a su hueco
	dec a			;8651
	ld hl,086cch		;8652   ; que objeto es cada opcion
	call byte_a		;8655
	ld (de),a			;8658
	call 0c80fh		;8659   ; limpia el cuadro de texto
	ld hl,08a2bh		;865c   ; la tendera da las gracias
	call 0c851h		;865f   ; escribe el texto de HL en el cuadro
	call pinta_los_objetos		;8662   ; los ocho huecos, en dos filas de cuatro
	call pon_el_dinero		;8665
	jp hoja_de_objetos		;8668
L_866B:
	call 0c80fh		;866b   ; limpia el cuadro de texto
	ld hl,089ech		;866e
	call 0c851h		;8671   ; escribe el texto de HL en el cuadro
	jp flecha_de_objetos		;8674
no_le_llega_para_el_objeto:
	call 0c80fh		;8677   ; limpia el cuadro de texto
	jp elige_sitio		;867a

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha_de_867D: La orden que pinta la flecha de
;   los objetos
;   0x867d..0x869b  (30 bytes)
DATA_la_orden_que_pinta_la_flecha_de_867D:
	defb 020h,000h,0c0h,000h,048h,000h,020h,000h,008h,000h,008h,000h,000h,000h,0d0h,000h	; 867d   ...H. .........
	defb 000h,000h,000h,048h,000h,020h,000h,008h,000h,050h,000h,000h,000h,0c0h	; 868d  ...H. ...P....

; ----------------------------------------------------------------------
; DATOS las_dos_hojas_de_objetos: Las dos hojas de objetos
;   0x869b..0x86b1  (22 bytes)
DATA_las_dos_hojas_de_objetos:
	defb 068h,089h,0b9h,089h,005h,003h,018h,086h,018h,086h,018h,086h,018h,086h,077h,086h	; 869b  h.............w.
	defb 00dh,086h,00dh,086h,077h,086h	; 86ab

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_de_la_tendera: La orden del dibujo de la tendera
;   0x86b1..0x86c0  (15 bytes)
DATA_la_orden_del_dibujo_de_la_tendera:
	defb 000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0d0h	; 86b1  ........8.p....

; ----------------------------------------------------------------------
; DATOS lo_que_cuesta_cada_objeto: Lo que cuesta cada objeto
;   0x86c0..0x86cc  (12 bytes)
DATA_lo_que_cuesta_cada_objeto:
	defb 0c8h,000h,0f4h,001h,0e8h,003h,020h,003h,0d0h,007h,0b8h,00bh	; 86c0  ...... .....

; ----------------------------------------------------------------------
; DATOS que_objeto_es_cada_opcion: Que objeto es cada opcion
;   0x86cc..0x86d2  (6 bytes)
DATA_que_objeto_es_cada_opcion:
	defb 003h,002h,001h,007h,006h,005h	; 86cc

; ----------------------------------------------------------------------
; DATOS lo_que_se_compra_de_1_en: Lo que se compra, de 1 en adelante
;   0x86d2..0x86d3  (1 bytes)
DATA_lo_que_se_compra_de_1_en:
	defb 000h	; 86d2

; ======================================================================
; CODIGO 0x86d3..0x871e  (75 bytes)
; ======================================================================


carrera_de_monos:		; Tres monos trepan a un arbol; se apuesta por uno
	ld hl,0871eh		;86d3   ; la orden del dibujo del de los monos
	call 0c806h		;86d6   ; da al VDP la orden de 15 bytes de HL
	ld hl,08751h		;86d9   ; lo que cuenta el de los monos
	call 0c851h		;86dc   ; si juega
	ld a,(0cfb1h)		;86df   ; la respuesta: 0 si, 1 no
	or a			;86e2
	jp nz,se_marcha		;86e3
otra_carrera:
	ld a,00bh		;86e6   ; la musica de los monos
	call 0c872h		;86e8   ; toca lo que diga A y, si es musica, la apunta
	ld hl,087f2h		;86eb   ; «probemos»
	call 0c851h		;86ee   ; escribe el texto de HL en el cuadro
	ld hl,0872dh		;86f1   ; la orden del dibujo de los tres arboles
	call 0c806h		;86f4   ; da al VDP la orden de 15 bytes de HL
	call 0c85ah		;86f7   ; pasa el dibujo que hay preparado a la ventana grande
	call corre_una_carrera		;86fa
	call 0c80fh		;86fd   ; limpia el cuadro de texto
	ld a,009h		;8700   ; musica de la ciudad
	call 0c872h		;8702   ; toca lo que diga A y, si es musica, la apunta
	ld hl,08aafh		;8705   ; si quiere repetir
	call 0c851h		;8708   ; escribe el texto de HL en el cuadro
	ld a,(0cfb1h)		;870b   ; otra vez
	or a			;870e
	jp z,otra_carrera		;870f
se_marcha:
	ld hl,08805h		;8712   ; «No, gracias»
	call 0c851h		;8715   ; escribe el texto de HL en el cuadro
	call 0c80fh		;8718   ; limpia el cuadro de texto
	jp elige_sitio		;871b

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_del_de_los: La orden del dibujo del de los monos
;   0x871e..0x872d  (15 bytes)
DATA_la_orden_del_dibujo_del_de_los:
	defb 070h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0d0h	; 871e  p.......8.p....

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_de_los_tres: La orden del dibujo de los tres
;   arboles
;   0x872d..0x873c  (15 bytes)
DATA_la_orden_del_dibujo_de_los_tres:
	defb 070h,000h,070h,001h,090h,000h,000h,002h,070h,000h,070h,000h,000h,000h,0d0h	; 872d  p.p.....p.p....

; ======================================================================
; CODIGO 0x873c..0x8751  (21 bytes)
; ======================================================================


byte_a:
	add a,l			;873c
	ld l,a			;873d
	jr nc,L_8741		;873e
	inc h			;8740
L_8741:
	ld a,(hl)			;8741
	ret			;8742
palabra_a:
	add a,a			;8743
	jr nc,L_8747		;8744
	inc h			;8746
L_8747:
	add a,l			;8747
	ld l,a			;8748
	jr nc,L_874C		;8749
	inc h			;874b   ; la direccion de la rutina
L_874C:
	ld a,(hl)			;874c
	inc hl			;874d
	ld h,(hl)			;874e
	ld l,a			;874f
	ret			;8750

; ----------------------------------------------------------------------
; DATOS tenemos_carreras_de_monos: «Tenemos carreras de monos»
;   0x8751..0x87f2  (161 bytes)
DATA_tenemos_carreras_de_monos:
	defb 0a2h,0f4h,091h,0f4h,091h,020h,092h,0f7h,08fh,09bh,092h,0a1h,020h,095h,09bh,0f9h	; 8751  ..... ...... ...
	defb 0dah,0b0h,0bdh,0e3h,0deh,020h,091h,09fh,0fdh,0e3h,0deh,020h,092h,096h,0fdh,096h	; 8761  ..... ..... ....
	defb 0e8h,03fh,0a3h,05eh,0a2h,0e5h,091h,0e6h,020h,0f4h,0f8h,096h,0e0h,0eah,020h,096h	; 8771  .?.^.... ..... .
	defb 0fdh,0e0h,0fdh,0a1h,020h,033h,0ebh,0deh,097h,0e9h,020h,09bh,0f9h,0e9h,093h,0e1h	; 8781  .... 3.... .....
	defb 020h,0e4h,0deh,092h,0e2h,096h,0deh,020h,092h,0e1h,0eah,0deh,0fdh,0eah,0f4h,098h	; 8791   ...... ........
	defb 020h,097h,0e9h,0e3h,08fh,0edh,0dfh,0fdh,0efh,0e3h,0deh,020h,0e9h,0eeh,0deh,0f9h	; 87a1   .......... ....
	defb 096h,020h,091h,0e3h,0f9h,0e0h,0deh,099h,0e9h,0f3h,0e9h,09bh,0a1h,0a3h,05eh,0a2h	; 87b1  . ............^.
	defb 093h,0b0h,0fdh,020h,0e4h,0deh,093h,09dh,0f9h,096h,0e5h,087h,0a1h,0a3h,05eh,0a2h	; 87c1  ... ..........^.
	defb 0eeh,0fah,0eeh,0fah,020h,0f4h,08fh,0e3h,092h,097h,0e5h,0eah,0fah,0a1h,020h,0f1h	; 87d1  .... ......... .
	defb 08fh,0e1h,08ch,095h,0f3h,09ch,0fbh,092h,0e3h,0deh,08fh,09eh,0b0h,0a1h,0a3h,02ah	; 87e1  ...............*
	defb 0ffh	; 87f1

; ----------------------------------------------------------------------
; DATOS esta_bien_probemos: «Esta bien, probemos»
;   0x87f2..0x8805  (19 bytes)
DATA_esta_bien_probemos:
	defb 0a2h,093h,0f1h,0f1h,020h,0f6h,09ch,021h,020h,0f4h,08fh,0e3h,0f0h,0f6h,093h,0a1h	; 87f2  .... ..! .......
	defb 0a3h,05eh,0ffh	; 8802

; ----------------------------------------------------------------------
; DATOS no_gracias: «No, gracias»
;   0x8805..0x8838  (51 bytes)
DATA_no_gracias:
	defb 0a2h,092h,0a4h,092h,0f4h,020h,094h,0fdh,0f8h,08eh,09ch,0e3h,095h,09ah,093h,0a1h	; 8805  ..... ..........
	defb 0a3h,05eh,0a2h,09fh,093h,0e3h,0deh,09dh,096h,0b0h,03fh,020h,09ch,0deh,08ch,091h	; 8815  .^........? ....
	defb 020h,09ah,0fdh,0e4h,0deh,0efh,0e0h,097h,0e3h,098h,0e0h,0deh,09bh,092h,0f6h,0a1h	; 8825   ...............
	defb 0a3h,05eh,0ffh	; 8835

; ----------------------------------------------------------------------
; DATOS bienvenido_hay_armas_de_todo_tipo: «Bienvenido: hay armas de todo
;   tipo»
;   0x8838..0x8869  (49 bytes)
DATA_bienvenido_hay_armas_de_todo_tipo:
	defb 0a2h,092h,0f7h,08fh,09ch,08ch,092h,0efh,09eh,0a1h,020h,0ech,0deh,097h,0e5h,0f7h	; 8838  .......... .....
	defb 020h,0e0h,0fdh,099h,0fdh,096h,0f7h,020h,0eeh,093h,0e3h,0fdh,099h,0deh,097h,0efh	; 8848   ...... ........
	defb 0e3h,0deh,040h,0e5h,0fdh,0e3h,0deh,0f3h,020h,091h,0f8h,0efh,09dh,0f6h,0a1h,0a3h	; 8858  ..@..... .......
	defb 0ffh	; 8868

; ----------------------------------------------------------------------
; DATOS hola_que_necesita: «Hola: que necesita?»
;   0x8869..0x888f  (38 bytes)
DATA_hola_que_necesita:
	defb 0a2h,0e6h,092h,0eah,095h,021h,020h,0e5h,0e6h,096h,020h,09ah,0deh,092h,0f8h,0f6h	; 8869  .....! ... .....
	defb 093h,0e3h,0deh,09dh,096h,03fh,020h,092h,0fbh,092h,0fbh,020h,09fh,0fbh,08fh,0e3h	; 8879  .....? .... ....
	defb 0efh,09dh,0f6h,0a1h,0a3h,0ffh	; 8889

; ----------------------------------------------------------------------
; DATOS quien_quiera_luchar_por_la_justicia: «Quien quiera luchar por la
;   justicia»
;   0x888f..0x88ae  (31 bytes)
DATA_quien_quiera_luchar_por_la_justicia:
	defb 0a2h,09bh,091h,09bh,091h,020h,09eh,092h,097h,0deh,0e9h,0e0h,0f2h,0e6h,020h,0e0h	; 888f  ..... ........ .
	defb 0e0h,096h,093h,0f3h,0e9h,0eah,020h,092h,0e5h,092h,096h,03fh,0a3h,05eh,0ffh	; 889f  ...... ....?.^.

; ----------------------------------------------------------------------
; DATOS se_han_repuesto_k_hombres: «Se han repuesto k hombres»
;   0x88ae..0x88c2  (20 bytes)
DATA_se_han_repuesto_k_hombres:
	defb 0edh,092h,09ch,086h,06bh,0e6h,0fdh,020h,0eeh,09ch,0deh,08dh,093h,09ch,0efh,09ch	; 88ae  ....k.. ........
	defb 0e0h,0a1h,05eh,0ffh	; 88be

; ----------------------------------------------------------------------
; DATOS menu_de_la_ciudad: Menu de la ciudad
;   0x88c2..0x89f9  (311 bytes)
DATA_menu_de_la_ciudad:
	defb 020h,020h,0f1h,0f7h,040h,040h,0ebh,0fbh,0eah,0deh,040h,040h,0ech,0deh,097h,0f4h	; 88c2    ..@@....@@....
	defb 040h,040h,0e4h,0deh,093h,098h,0deh,0f4h,040h,040h,0e4h,0eah,0deh,098h,09ch,0deh	; 88d2  @@......@@......
	defb 08eh,093h,040h,040h,0f1h,0f7h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0ech	; 88e2  ..@@.......    .
	defb 0deh,097h,0f4h,040h,040h,09eh,092h,0f8h,08dh,093h,0e4h,093h,020h,020h,033h,030h	; 88f2  ...@@.......  30
	defb 030h,040h,040h,0f4h,0f8h,020h,020h,020h,020h,020h,020h,020h,038h,030h,030h,040h	; 8902  0@@..       800@
	defb 040h,09ch,0e1h,09eh,092h,099h,0fdh,020h,020h,031h,032h,030h,030h,040h,040h,09eh	; 8912  @......  1200@@.
	defb 092h,09ah,093h,0e9h,099h,0fdh,020h,032h,030h,030h,030h,040h,040h,0ech,0deh,097h	; 8922  ...... 2000@@...
	defb 0f4h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0ech,0deh,097h,0f4h,040h,040h	; 8932  ......    ....@@
	defb 092h,0e3h,0fdh,0e9h,099h,0fdh,020h,020h,033h,032h,030h,030h,040h,040h,0eeh,093h	; 8942  ......  3200@@..
	defb 0e3h,0fdh,099h,0deh,097h,020h,020h,034h,035h,030h,030h,040h,040h,0ech,0deh,097h	; 8952  .....  4500@@...
	defb 0f4h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0e4h,0deh,093h,098h,0deh,0f4h	; 8962  ......    ......
	defb 040h,040h,09eh,097h,09ch,0fdh,0e0h,0fdh,020h,020h,020h,032h,030h,030h,040h,040h	; 8972  @@......   200@@
	defb 097h,0deh,0fdh,09eh,0fdh,0e0h,0fdh,020h,020h,020h,035h,030h,030h,040h,040h,097h	; 8982  .......   500@@.
	defb 0fdh,09eh,0fdh,0e0h,0fdh,020h,020h,031h,030h,030h,030h,040h,040h,09fh,0fdh,09ah	; 8992  .....  1000@@...
	defb 0deh,0e9h,09ch,08eh,020h,020h,020h,038h,030h,030h,040h,040h,0e4h,0deh,093h,098h	; 89a2  ....   800@@....
	defb 0deh,0f4h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0e4h,0deh,093h,098h,0deh	; 89b2  .......    .....
	defb 0f4h,040h,040h,0eah,0f4h,093h,0efh,020h,020h,020h,020h,032h,030h,030h,030h,040h	; 89c2  .@@....    2000@
	defb 040h,0f0h,08fh,09ch,08eh,020h,020h,020h,020h,033h,030h,030h,030h,040h,040h,0e4h	; 89d2  @....    3000@@.
	defb 0deh,093h,098h,0deh,0f4h,086h,0e3h,0deh,0f9h,0ffh,095h,096h,0e8h,096h,0deh,020h	; 89e2  ............... 
	defb 0e0h,0f8h,0efh,09eh,0fdh,0a1h,0ffh	; 89f2

; ----------------------------------------------------------------------
; DATOS no_se_ha_presentado_nadie: «No se ha presentado nadie»
;   0x89f9..0x8a0c  (19 bytes)
DATA_no_se_ha_presentado_nadie:
	defb 0ebh,0e4h,0f8h,0f3h,020h,09ch,096h,0deh,0fdh,09ch,0e3h,09ah,0e5h,096h,08fh,0e0h	; 89f9  .... ...........
	defb 0a1h,05eh,0ffh	; 8a09

; ----------------------------------------------------------------------
; DATOS no_puede_llevar_mas: «No puede llevar mas»
;   0x8a0c..0x8a21  (21 bytes)
DATA_no_puede_llevar_mas:
	defb 095h,0e6h,092h,09bh,0fdh,020h,09ah,0fah,092h,09ch,0deh,08eh,093h,020h,0f3h,0e3h	; 8a0c  ..... ....... ..
	defb 0e5h,092h,0f6h,0a1h,0ffh	; 8a1c

; ----------------------------------------------------------------------
; DATOS vuelva_pronto: «Vuelva pronto»
;   0x8a21..0x8a2b  (10 bytes)
DATA_vuelva_pronto:
	defb 0a2h,0efh,092h,0e4h,0deh,091h,0f8h,088h,0a3h,0ffh	; 8a21  ..........

; ----------------------------------------------------------------------
; DATOS gracias: «Gracias»
;   0x8a2b..0x8a34  (9 bytes)
DATA_gracias:
	defb 0a2h,091h,0f8h,096h,0deh,0e4h,093h,0a3h,0ffh	; 8a2b  .........

; ----------------------------------------------------------------------
; DATOS se_han_apuntado_k_los_contratas: «Se han apuntado k: los contratas?»
;   0x8a34..0x8a89  (85 bytes)
DATA_se_han_apuntado_k_los_contratas:
	defb 09ch,096h,0deh,0fdh,0e9h,020h,0fch,096h,0f3h,0e9h,0e0h,0e1h,096h,0deh,06bh,0e6h	; 8a34  ..... ........k.
	defb 0fdh,020h,091h,0e2h,0efh,08fh,0e3h,097h,0efh,09ch,0e0h,0a1h,040h,0f4h,0e4h,092h	; 8a44  . ..........@...
	defb 0efh,09dh,096h,03fh,02ah,0ffh,09ch,0fbh,09bh,0deh,0f9h,096h,0deh,020h,096h,0e1h	; 8a54  ...?*........ ..
	defb 0efh,09ch,0e0h,021h,0ffh,0f0h,0e4h,0deh,0f8h,09bh,0deh,0f9h,096h,0deh,020h,096h	; 8a64  ...!.......... .
	defb 0e1h,0efh,09ch,0e0h,021h,0ffh,097h,092h,0fbh,09bh,0f9h,096h,0deh,020h,096h,0e1h	; 8a74  ....!........ ..
	defb 0efh,09ch,0e0h,021h,0ffh	; 8a84

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_tres_monos: Los nombres de los tres monos
;   0x8a89..0x8a98  (15 bytes)
DATA_los_nombres_de_los_tres_monos:
	defb 020h,020h,09ch,0fbh,020h,020h,0f0h,0e4h,0deh,0f8h,020h,097h,092h,0fbh,0ffh	; 8a89    ..  .... ....

; ----------------------------------------------------------------------
; DATOS cuanto_apuestas: «Cuanto apuestas?»
;   0x8a98..0x8aa2  (10 bytes)
DATA_cuanto_apuestas:
	defb 092h,098h,0f7h,096h,099h,0efh,09dh,096h,03fh,0ffh	; 8a98  ........?.

; ----------------------------------------------------------------------
; DATOS fallaste: «Fallaste»
;   0x8aa2..0x8aaf  (13 bytes)
DATA_fallaste:
	defb 0eah,09dh,0deh,0fah,040h,020h,020h,0efh,09ch,0e0h,0a1h,05eh,0ffh	; 8aa2  ....@  ....^.

; ----------------------------------------------------------------------
; DATOS otra_vez: «Otra vez?»
;   0x8aaf..0x8acc  (29 bytes)
DATA_otra_vez:
	defb 0a2h,0e6h,092h,0e1h,08ch,0fdh,020h,0efh,0e0h,0deh,0f4h,0f9h,096h,092h,03fh,0a3h	; 8aaf  ...... .......?.
	defb 02ah,0ffh,02ah,028h,08bh,011h,008h,0b0h,0c3h,0f2h,08ah,026h,000h	; 8abf  *.*(.......&.

; ======================================================================
; CODIGO 0x8acc..0x8b22  (86 bytes)
; ======================================================================


numero:		; HL en cinco letras
	ld bc,08b26h		;8acc   ; la ultima cifra
	exx			;8acf
	ld b,005h		;8ad0
L_8AD2:
	exx			;8ad2
	ld de,0000ah		;8ad3
	call 0c845h		;8ad6   ; HL entre DE: cociente en HL, resto en DE
	ld a,e			;8ad9   ; la cifra
	add a,030h		;8ada
	ld (bc),a			;8adc
	dec bc			;8add
	exx			;8ade
	djnz L_8AD2		;8adf
	exx			;8ae1
	ld hl,08b22h		;8ae2   ; las cinco cifras
	ld bc,00400h		;8ae5   ; los ceros de delante
L_8AE8:
	ld a,(hl)			;8ae8   ; los ceros de delante
	cp 030h		;8ae9
	ret nz			;8aeb
	ld (hl),020h		;8aec   ; en blanco
	inc hl			;8aee
	djnz L_8AE8		;8aef
	ret			;8af1   ; ya solo quedan cifras de verdad
pon_cuatro_cifras:
	call numero_y_sigue		;8af2
	ld hl,08b23h		;8af5   ; las cuatro ultimas cifras
	jp 0c854h		;8af8   ; escribe el texto de HL en la columna E y la linea D
pon_tres_cifras:
	ld h,000h		;8afb
	call numero_y_sigue		;8afd
	ld hl,08b24h		;8b00   ; las tres ultimas cifras
	jp 0c854h		;8b03   ; escribe el texto de HL en la columna E y la linea D
pon_dos_cifras:
	ld h,000h		;8b06
	call numero_y_sigue		;8b08
	ld hl,08b25h		;8b0b   ; las dos ultimas cifras
	jp 0c854h		;8b0e   ; escribe el texto de HL en la columna E y la linea D
pon_una_cifra:
	ld h,000h		;8b11
	call numero_y_sigue		;8b13
	ld hl,08b26h		;8b16   ; la ultima cifra
	jp 0c854h		;8b19   ; escribe el texto de HL en la columna E y la linea D
numero_y_sigue:
	push de			;8b1c
	call numero		;8b1d   ; HL en cinco letras
	pop de			;8b20
	ret			;8b21

; ----------------------------------------------------------------------
; DATOS las_cinco_cifras: Las cinco cifras
;   0x8b22..0x8b23  (1 bytes)
DATA_las_cinco_cifras:
	defb 000h	; 8b22

; ----------------------------------------------------------------------
; DATOS las_cuatro_ultimas_cifras: Las cuatro ultimas cifras
;   0x8b23..0x8b24  (1 bytes)
DATA_las_cuatro_ultimas_cifras:
	defb 000h	; 8b23

; ----------------------------------------------------------------------
; DATOS las_tres_ultimas_cifras: Las tres ultimas cifras
;   0x8b24..0x8b25  (1 bytes)
DATA_las_tres_ultimas_cifras:
	defb 000h	; 8b24

; ----------------------------------------------------------------------
; DATOS las_dos_ultimas_cifras: Las dos ultimas cifras
;   0x8b25..0x8b26  (1 bytes)
DATA_las_dos_ultimas_cifras:
	defb 000h	; 8b25

; ----------------------------------------------------------------------
; DATOS la_ultima_cifra: La ultima cifra
;   0x8b26..0x8b2a  (4 bytes)
DATA_la_ultima_cifra:
	defb 000h,0ffh,000h,000h	; 8b26

; ======================================================================
; CODIGO 0x8b2a..0x8c0c  (226 bytes)
; ======================================================================


pinta_su_ficha:		; Copia la ficha de HL en D0C0 y pinta el lado izquierdo
	ld de,0d0c0h		;8b2a   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;8b2d
	ldir		;8b30   ; la columna de cada cosa del marco
	ld bc,(0d0c1h)		;8b32   ; que heroe es
	xor a			;8b36
	call pinta_la_cara		;8b37
	ld a,(0d0c0h)		;8b3a   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_nombre		;8b3d
	call pon_los_hombres_abajo		;8b40
	call pon_los_hombres		;8b43
	call pon_los_mp		;8b46
	call pon_el_dinero		;8b49
	call pon_el_ataque		;8b4c
	jp pinta_los_objetos		;8b4f   ; los ocho huecos, en dos filas de cuatro
pinta_su_nombre:
	ld l,038h		;8b52
	ld a,(0d0c1h)		;8b54   ; que heroe es
	call 0c84bh		;8b57   ; A por L, en DE
	ld a,e			;8b5a
	add a,010h		;8b5b
	ld (08c2ch),a		;8b5d
	ld hl,08c2ah		;8b60   ; la orden que pinta el nombre
	jp 0c806h		;8b63   ; da al VDP la orden de 15 bytes de HL
pon_los_hombres_abajo:
	ld l,030h		;8b66
	ld a,(0d0c0h)		;8b68   ; la ficha del que juega: su turno, de 1 a 4
	dec a			;8b6b
	call 0c84bh		;8b6c   ; A por L, en DE
	ld a,e			;8b6f
	add a,050h		;8b70
	ld e,a			;8b72
	ld d,0b0h		;8b73
	ld hl,(0d0dch)		;8b75   ; los hombres que puede llevar
	jp pon_tres_cifras		;8b78
pon_los_hombres:
	ld hl,(0d0c2h)		;8b7b   ; sus hombres
	ld de,05828h		;8b7e
	jp pon_tres_cifras		;8b81
pon_los_mp:
	ld hl,(0d0c3h)		;8b84   ; sus MP
	ld de,06028h		;8b87
	jp pon_tres_cifras		;8b8a
pon_el_dinero:
	ld hl,(0d0cah)		;8b8d   ; su dinero
	ld de,06820h		;8b90
	jp pon_cuatro_cifras		;8b93
pon_el_ataque:
	ld hl,(0d0deh)		;8b96   ; los dados de su ataque
	ld de,07020h		;8b99
	call pon_una_cifra		;8b9c
	ld hl,(0d0dfh)		;8b9f   ; los puntos fijos de su ataque
	ld de,07038h		;8ba2
	call pon_una_cifra		;8ba5
	ld hl,(0d0c5h)		;8ba8   ; su DF
	ld de,07820h		;8bab
	jp pon_dos_cifras		;8bae
pinta_la_cara:		; C = el heroe; A = que gesto: 0 serio, 1 y 2 en combate, 3 vencido
	ld l,038h		;8bb1
	call 0c84bh		;8bb3   ; A por L, en DE
	ld a,e			;8bb6
	ld (08c1bh),a		;8bb7   ; la orden que pinta la cara
	ld a,c			;8bba
	ld l,038h		;8bbb
	call 0c84bh		;8bbd   ; 56 puntos cada uno
	ld a,e			;8bc0
	ld (08c1dh),a		;8bc1   ; el gesto de la cara
	ld hl,08c1bh		;8bc4   ; la orden que pinta la cara
	jp 0c806h		;8bc7   ; da al VDP la orden de 15 bytes de HL
pinta_los_objetos:		; Los ocho huecos, en dos filas de cuatro
	ld a,008h		;8bca
	ld (08c10h),a		;8bcc   ; la columna del objeto
	ld a,088h		;8bcf
	ld (08c12h),a		;8bd1   ; la linea del objeto
	ld iy,0d0d1h		;8bd4   ; del primero, el arma
	ld b,008h		;8bd8
	ld c,004h		;8bda
L_8BDC:
	push bc			;8bdc
	ld a,(iy+000h)		;8bdd
	rlca			;8be0   ; por ocho: su columna en la lamina
	rlca			;8be1
	rlca			;8be2   ; el dibujo mide 8 puntos
	ld (08c0ch),a		;8be3   ; la orden que pinta un objeto
	ld hl,08c0ch		;8be6   ; la orden que pinta un objeto
	call 0c806h		;8be9   ; da al VDP la orden de 15 bytes de HL
	inc iy		;8bec
	pop bc			;8bee
	dec c			;8bef
	jr z,segunda_fila		;8bf0
	ld a,(08c10h)		;8bf2   ; la columna del objeto
	add a,010h		;8bf5
	ld (08c10h),a		;8bf7   ; la columna del objeto
	djnz L_8BDC		;8bfa
	ret			;8bfc
segunda_fila:
	ld c,004h		;8bfd
	ld a,008h		;8bff
	ld (08c10h),a		;8c01   ; la columna del objeto
	ld a,098h		;8c04
	ld (08c12h),a		;8c06   ; la linea del objeto
	djnz L_8BDC		;8c09
	ret			;8c0b

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_objeto: La orden que pinta un objeto
;   0x8c0c..0x8c10  (4 bytes)
DATA_la_orden_que_pinta_un_objeto:
	defb 000h,000h,0f0h,000h	; 8c0c

; ----------------------------------------------------------------------
; DATOS la_columna_del_objeto: La columna del objeto
;   0x8c10..0x8c12  (2 bytes)
DATA_la_columna_del_objeto:
	defb 000h,000h	; 8c10

; ----------------------------------------------------------------------
; DATOS la_linea_del_objeto: La linea del objeto
;   0x8c12..0x8c1b  (9 bytes)
DATA_la_linea_del_objeto:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 8c12  .........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_cara: La orden que pinta la cara
;   0x8c1b..0x8c1d  (2 bytes)
DATA_la_orden_que_pinta_la_cara:
	defb 000h,000h	; 8c1b

; ----------------------------------------------------------------------
; DATOS el_gesto_de_la_cara: El gesto de la cara
;   0x8c1d..0x8c2a  (13 bytes)
DATA_el_gesto_de_la_cara:
	defb 000h,003h,008h,000h,008h,000h,038h,000h,038h,000h,000h,000h,0d0h	; 8c1d  ......8.8....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_nombre: La orden que pinta el nombre
;   0x8c2a..0x8c39  (15 bytes)
DATA_la_orden_que_pinta_el_nombre:
	defb 0e0h,000h,000h,003h,008h,000h,040h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 8c2a  ......@. ......

; ======================================================================
; CODIGO 0x8c39..0x8e35  (508 bytes)
; ======================================================================


corre_una_carrera:
	ld hl,0902bh		;8c39   ; las fichas de los tres, como al principio
	ld de,0900ah		;8c3c   ; las fichas de los tres monos
	ld bc,00021h		;8c3f
	ldir		;8c42   ; 33 bytes
	call 0c80fh		;8c44   ; limpia el cuadro de texto
	ld hl,08a89h		;8c47   ; los nombres de los tres, abajo
	call 0c851h		;8c4a   ; escribe el texto de HL en el cuadro
	ld a,0c0h		;8c4d   ; lo torpe que es cada uno: de 64 a 255
	call azar_hasta		;8c4f
	add a,040h		;8c52
	ld (09014h),a		;8c54   ; lo torpe que es el primero
	ld l,a			;8c57
	ld h,000h		;8c58
	ld a,0c0h		;8c5a
	call azar_hasta		;8c5c
	add a,040h		;8c5f
	ld (0901fh),a		;8c61   ; lo torpe que es el segundo
	ld e,a			;8c64
	ld d,000h		;8c65
	add hl,de			;8c67
	ld a,0c0h		;8c68
	call azar_hasta		;8c6a
	add a,040h		;8c6d
	ld (0902ah),a		;8c6f   ; lo torpe que es el tercero
	ld e,a			;8c72
	add hl,de			;8c73
	ld (08e89h),hl		;8c74   ; la suma de lo torpes que son los tres
	ld ix,0900ah		;8c77   ; las fichas de los tres monos
	call pinta_un_mono		;8c7b   ; la suma de los tres
	call pon_lo_que_paga		;8c7e   ; se paga diez veces la parte que le toca de la torpeza de los tres
	ld ix,09015h		;8c81   ; la ficha del segundo
	call pinta_un_mono		;8c85
	call pon_lo_que_paga		;8c88   ; se paga diez veces la parte que le toca de la torpeza de los tres
	ld ix,09020h		;8c8b
	call pinta_un_mono		;8c8f
	call pon_lo_que_paga		;8c92   ; se paga diez veces la parte que le toca de la torpeza de los tres
	call pide_la_apuesta		;8c95   ; por cual y cuanto
L_8C98:
	ld ix,0900ah		;8c98   ; los tres monos, por turno
	ld b,003h		;8c9c
mueve_a_un_mono:
	push bc			;8c9e
	call espera_un_cuadro		;8c9f   ; un cuadro
	ld a,(ix+001h)		;8ca2   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	cp 002h		;8ca5   ; 2: resbala
	jr z,cae_un_poco		;8ca7
	ld a,(ix+004h)		;8ca9   ; 63 (hex.): el suelo
	cp 063h		;8cac
	jr nc,trepa		;8cae
	call azar_largo		;8cb0   ; un numero al azar, de 0 a 65535
	ld e,(ix+00ah)		;8cb3   ; lo torpe que es
	ld d,000h		;8cb6   ; el doble de su numero
	sla e		;8cb8
	rl d		;8cba
	sbc hl,de		;8cbc   ; si sale menor, resbala: cuanto mas alto su numero, mas resbala
	jr c,resbala		;8cbe
trepa:
	ld a,(ix+003h)		;8cc0   ; la linea, la fraccion
	ld h,(ix+004h)		;8cc3   ; la linea
	ld (ix+005h),h		;8cc6   ; la linea de antes
	ld l,(ix+006h)		;8cc9   ; lo que sube, con su fraccion
	sub l			;8ccc
	ld l,a			;8ccd
	jr nc,sube_un_poco		;8cce
	dec h			;8cd0
	ld a,(ix+001h)		;8cd1   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	xor 001h		;8cd4   ; cambia de mano
	ld (ix+001h),a		;8cd6   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
sube_un_poco:
	ld (ix+003h),l		;8cd9   ; la linea, la fraccion
	ld (ix+004h),h		;8cdc   ; la linea
	dec (ix+007h)		;8cdf   ; cuadros hasta el cambio
	jr nz,sigue_el_mono		;8ce2
	ld a,040h		;8ce4   ; al azar, cambia de paso
	call azar_hasta		;8ce6
	add a,028h		;8ce9   ; de 40 a 103
	ld (ix+006h),a		;8ceb   ; lo que trepa en cada cuadro
	ld a,03ch		;8cee
	call azar_hasta		;8cf0
	add a,03ch		;8cf3
	ld (ix+007h),a		;8cf5   ; de 60 a 119 cuadros
sigue_el_mono:
	call pinta_un_mono		;8cf8
	pop bc			;8cfb
	ld a,(ix+004h)		;8cfc   ; la linea
	cp 00dh		;8cff   ; 0D: la copa
	jr z,ha_llegado		;8d01
	ld de,0000bh		;8d03   ; el siguiente
	add ix,de		;8d06   ; la ficha siguiente
	djnz mueve_a_un_mono		;8d08
	jp L_8C98		;8d0a
un_ret:		; Nadie llega
	ret			;8d0d
resbala:
	ld a,010h		;8d0e   ; ruido de resbalar
	call 0c872h		;8d10   ; toca lo que diga A y, si es musica, la apunta
	ld (ix+001h),002h		;8d13   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	ld a,008h		;8d17   ; de 4 a 11 cuadros
	call azar_hasta		;8d19
	add a,004h		;8d1c
	ld (ix+007h),a		;8d1e   ; cuadros hasta el cambio
cae_un_poco:
	dec (ix+007h)		;8d21   ; cuadros hasta el cambio
	jr nz,baja_dos		;8d24
	ld (ix+001h),000h		;8d26   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	ld (ix+007h),001h		;8d2a   ; cuadros hasta el cambio
baja_dos:
	ld a,(ix+004h)		;8d2e   ; la linea
	add a,002h		;8d31   ; dos lineas
	cp 063h		;8d33
	jr c,donde_queda		;8d35
	ld (ix+001h),000h		;8d37   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
donde_queda:
	ld (ix+004h),a		;8d3b   ; a donde baja
	jp sigue_el_mono		;8d3e
ha_llegado:
	ld a,b			;8d41
	sub 003h		;8d42   ; cual de los tres
	neg		;8d44
	ld (0904ch),a		;8d46   ; cual ha ganado
	ld hl,08e47h		;8d49   ; quien ha ganado
	call palabra_a		;8d4c
	ld de,09850h		;8d4f   ; quien ha ganado
	call 0c854h		;8d52   ; escribe el texto de HL en la columna E y la linea D
	ld a,00fh		;8d55   ; musica de la llegada
	call 0c872h		;8d57   ; toca lo que diga A y, si es musica, la apunta
	ld a,003h		;8d5a
	ld (ix+001h),a		;8d5c   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	ld b,008h		;8d5f
celebra:
	push bc			;8d61
	call pinta_un_mono		;8d62
	ld b,00ah		;8d65   ; diez cuadros cada postura
L_8D67:
	push bc			;8d67
	call espera_un_cuadro		;8d68
	pop bc			;8d6b
	djnz L_8D67		;8d6c
	ld a,(ix+001h)		;8d6e   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	inc a			;8d71   ; las posturas de 3 a 6
	cp 007h		;8d72
	jr c,L_8D78		;8d74
	ld a,003h		;8d76
L_8D78:
	ld (ix+001h),a		;8d78   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	pop bc			;8d7b
	djnz celebra		;8d7c
	ld a,010h		;8d7e   ; ruido de resbalar
	call 0c872h		;8d80   ; toca lo que diga A y, si es musica, la apunta
	ld b,032h		;8d83
caen_los_otros:
	push bc			;8d85
	ld ix,0900ah		;8d86   ; las fichas de los tres monos
	ld b,003h		;8d8a
L_8D8C:
	push bc			;8d8c
	call espera_un_cuadro		;8d8d
	ld a,(ix+001h)		;8d90   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	cp 003h		;8d93   ; el que gana se queda arriba
	jr nc,L_8DA7		;8d95
	ld a,(ix+004h)		;8d97   ; la linea
	cp 063h		;8d9a
	jr nc,L_8DA0		;8d9c
	add a,002h		;8d9e   ; dos lineas
L_8DA0:
	ld (ix+004h),a		;8da0   ; la linea
	ld (ix+001h),002h		;8da3   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
L_8DA7:
	call pinta_un_mono		;8da7   ; el dibujo nuevo
	pop bc			;8daa
	ld de,0000bh		;8dab
	add ix,de		;8dae
	djnz L_8D8C		;8db0
	pop bc			;8db2
	djnz caen_los_otros		;8db3
	ld a,(0904ch)		;8db5   ; cual ha ganado
	ld c,a			;8db8
	ld a,(08fbfh)		;8db9   ; por cual se apuesta
	dec a			;8dbc   ; por el que aposto
	cp c			;8dbd
	jr nz,ha_perdido		;8dbe
	add a,a			;8dc0   ; once bytes cada ficha
	ld e,a			;8dc1
	add a,a			;8dc2
	add a,a			;8dc3
	add a,e			;8dc4
	add a,c			;8dc5
	ld e,a			;8dc6
	ld d,000h		;8dc7
	ld ix,0900ah		;8dc9   ; las fichas de los tres monos
	add ix,de		;8dcd
	ld hl,(08fc0h)		;8dcf   ; cuanto se apuesta
	ld de,080d0h		;8dd2   ; lo que habia apostado
	call pon_cuatro_cifras		;8dd5
	call pon_lo_que_paga		;8dd8   ; se paga diez veces la parte que le toca de la torpeza de los tres
	ld hl,08e8dh		;8ddb   ; el premio, en letras: n.n
	ld de,088d8h		;8dde
	call 0c854h		;8de1   ; escribe el texto de HL en la columna E y la linea D
	ld hl,08e35h		;8de4   ; la orden que limpia el cartel del premio
	call 0c806h		;8de7   ; da al VDP la orden de 15 bytes de HL
	ld hl,(08fc0h)		;8dea   ; cuanto se apuesta
	ld a,(ix+008h)		;8ded   ; la parte que le tocaba
	call multiplica_por_un_byte		;8df0   ; HL por A, y se queda con lo de encima
	add a,a			;8df3   ; por diez
	adc hl,hl		;8df4
	ld c,a			;8df6
	ld e,l			;8df7
	ld d,h			;8df8
	add a,a			;8df9
	adc hl,hl		;8dfa
	add a,a			;8dfc
	adc hl,hl		;8dfd
	add a,c			;8dff
	adc hl,de		;8e00
	push hl			;8e02
	ld de,098d0h		;8e03
	call pon_cuatro_cifras		;8e06   ; lo que gana
	ld hl,08e44h		;8e09   ; «^»: espera una tecla
	ld de,088c8h		;8e0c
	call 0c854h		;8e0f   ; escribe el texto de HL en la columna E y la linea D
	pop de			;8e12   ; se suma al dinero
	ld hl,(0d0cah)		;8e13   ; su dinero
	add hl,de			;8e16
	ld de,02710h		;8e17   ; no mas de 9999
	push hl			;8e1a
	or a			;8e1b
	sbc hl,de		;8e1c
	pop hl			;8e1e
	jr c,L_8E24		;8e1f
	ld hl,0270fh		;8e21
L_8E24:
	ld (0d0cah),hl		;8e24   ; su dinero
	call pon_el_dinero		;8e27
	ret			;8e2a
ha_perdido:
	ld hl,08aa2h		;8e2b   ; «Fallaste»
	ld de,088c8h		;8e2e
	call 0c854h		;8e31   ; escribe el texto de HL en la columna E y la linea D
	ret			;8e34

; ----------------------------------------------------------------------
; DATOS la_orden_que_limpia_el_cartel_del: La orden que limpia el cartel del
;   premio
;   0x8e35..0x8e44  (15 bytes)
DATA_la_orden_que_limpia_el_cartel_del:
	defb 000h,000h,000h,000h,0c8h,000h,094h,000h,028h,000h,000h,000h,00fh,000h,070h	; 8e35  ........(.....p

; ----------------------------------------------------------------------
; DATOS espera_una_tecla: «^»: espera una tecla
;   0x8e44..0x8e47  (3 bytes)
DATA_espera_una_tecla:
	defb 058h,05eh,0ffh	; 8e44

; ----------------------------------------------------------------------
; DATOS quien_ha_ganado: Quien ha ganado
;   0x8e47..0x8e4d  (6 bytes)
DATA_quien_ha_ganado:
	defb 05ah,08ah,069h,08ah,07ah,08ah	; 8e47

; ======================================================================
; CODIGO 0x8e4d..0x8e89  (60 bytes)
; ======================================================================


pon_lo_que_paga:		; Se paga diez veces la parte que le toca de la torpeza de los tres: el mas torpe, el que mas
	ld l,(ix+00ah)		;8e4d   ; lo torpe que es
	ld h,000h		;8e50
	ld de,(08e89h)		;8e52   ; la suma de lo torpes que son los tres
	call divide_con_decimales		;8e56   ; HL entre DE
	ld (ix+008h),a		;8e59   ; lo suyo, entre la suma de los tres
	ld iy,08e8bh		;8e5c   ; el premio, en decimal
	call a_decimal		;8e60   ; suma, por cada bit, lo que vale
	ld a,(08e8bh)		;8e63   ; en decimal
	ld c,a			;8e66
	and 00fh		;8e67
	add a,030h		;8e69
	ld (08e8fh),a		;8e6b   ; la segunda cifra
	ld a,c			;8e6e
	rrca			;8e6f
	rrca			;8e70
	rrca			;8e71
	rrca			;8e72
	and 00fh		;8e73
	add a,030h		;8e75
	ld (08e8dh),a		;8e77   ; el premio, en letras: n.n
	ld hl,08e8dh		;8e7a   ; el premio, en letras: n.n
	ld a,(ix+002h)		;8e7d   ; la columna
	sub 008h		;8e80
	ld e,a			;8e82
	ld d,088h		;8e83
	call 0c854h		;8e85   ; escribe el texto de HL en la columna E y la linea D
	ret			;8e88

; ----------------------------------------------------------------------
; DATOS la_suma_de_lo_torpes_que_son: La suma de lo torpes que son los tres
;   0x8e89..0x8e8b  (2 bytes)
DATA_la_suma_de_lo_torpes_que_son:
	defb 000h,000h	; 8e89

; ----------------------------------------------------------------------
; DATOS el_premio_en_decimal: El premio, en decimal
;   0x8e8b..0x8e8d  (2 bytes)
DATA_el_premio_en_decimal:
	defb 000h,000h	; 8e8b

; ----------------------------------------------------------------------
; DATOS el_premio_en_letras_n_n: El premio, en letras: n.n
;   0x8e8d..0x8e8f  (2 bytes)
DATA_el_premio_en_letras_n_n:
	defb 000h,02eh	; 8e8d

; ----------------------------------------------------------------------
; DATOS la_segunda_cifra: La segunda cifra
;   0x8e8f..0x8e91  (2 bytes)
DATA_la_segunda_cifra:
	defb 000h,0ffh	; 8e8f

; ======================================================================
; CODIGO 0x8e91..0x8f4d  (188 bytes)
; ======================================================================


pide_la_apuesta:
	ld a,001h		;8e91
	ld (082dah),a		;8e93   ; la opcion senalada
	ld a,050h		;8e96
	ld (08fb4h),a		;8e98   ; su columna
por_cual:
	ld a,0c0h		;8e9b
	ld (08fbeh),a		;8e9d   ; si se pinta o se borra
	ld hl,08fb0h		;8ea0   ; la orden que pinta la flecha de la apuesta
	call 0c806h		;8ea3   ; da al VDP la orden de 15 bytes de HL
	ld a,(082dah)		;8ea6   ; la opcion senalada
	add a,a			;8ea9
	add a,a			;8eaa
	add a,a			;8eab
	add a,a			;8eac
	add a,a			;8ead
	add a,030h		;8eae
	ld (08fb4h),a		;8eb0   ; su columna
	ld a,0d0h		;8eb3
	ld (08fbeh),a		;8eb5   ; si se pinta o se borra
	ld hl,08fb0h		;8eb8   ; la orden que pinta la flecha de la apuesta
	call 0c806h		;8ebb   ; da al VDP la orden de 15 bytes de HL
espera_por_cual:
	call espera_un_cuadro		;8ebe
	ld a,(0cf49h)		;8ec1   ; lo que se acaba de apretar
	bit 2,a		;8ec4   ; izquierda
	jr nz,el_de_antes		;8ec6
	bit 3,a		;8ec8   ; derecha
	jr nz,el_siguiente		;8eca
	bit 4,a		;8ecc   ; la barra
	jr nz,cuanto		;8ece
	bit 5,a		;8ed0   ; SHIFT
	jr z,espera_por_cual		;8ed2
	ld a,015h		;8ed4   ; lo deja
	call 0c872h		;8ed6   ; toca lo que diga A y, si es musica, la apunta
	pop hl			;8ed9
	ret			;8eda
el_de_antes:
	ld a,013h		;8edb   ; ruido de mover la flecha
	call 0c872h		;8edd   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;8ee0   ; la opcion senalada
	dec a			;8ee3
	jr nz,L_8EE8		;8ee4
	ld a,003h		;8ee6
L_8EE8:
	ld (082dah),a		;8ee8   ; la opcion senalada
	jp por_cual		;8eeb
el_siguiente:
	ld a,013h		;8eee   ; ruido de mover la flecha
	call 0c872h		;8ef0   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;8ef3   ; la opcion senalada
	cp 003h		;8ef6
	jr nz,L_8EFB		;8ef8
	xor a			;8efa
L_8EFB:
	inc a			;8efb
	ld (082dah),a		;8efc   ; la opcion senalada
	jp por_cual		;8eff
cuanto:
	ld a,014h		;8f02   ; ruido de aceptar
	call 0c872h		;8f04   ; toca lo que diga A y, si es musica, la apunta
	ld a,(082dah)		;8f07   ; la opcion senalada
	ld (08fbfh),a		;8f0a   ; por cual se apuesta
	ld hl,08a98h		;8f0d   ; «Cuanto apuestas?»
	ld de,09050h		;8f10
	call 0c854h		;8f13   ; escribe el texto de HL en la columna E y la linea D
	ld hl,00064h		;8f16   ; empieza en cien
	ld (08fc0h),hl		;8f19   ; cuanto se apuesta
ensena_cuanto:
	ld hl,(08fc0h)		;8f1c   ; cuanto se apuesta
	ld e,098h		;8f1f
	ld d,090h		;8f21
	call pon_cuatro_cifras		;8f23
espera_cuanto:
	call espera_un_cuadro		;8f26   ; un cuadro
	ld a,(0cf49h)		;8f29   ; lo que se acaba de apretar
	bit 0,a		;8f2c   ; arriba
	jr nz,$+46		;8f2e
	bit 1,a		;8f30   ; bit 1: que diga que no
	jr nz,$+66		;8f32
	bit 4,a		;8f34   ; la barra
	jr nz,$+89		;8f36
	bit 5,a		;8f38   ; SHIFT: no juega
	jr z,espera_cuanto		;8f3a
	ld a,015h		;8f3c   ; lo deja
	call 0c872h		;8f3e   ; toca lo que diga A y, si es musica, la apunta
	ld hl,08f4dh		;8f41   ; catorce blancos
	ld de,09050h		;8f44
	call 0c854h		;8f47   ; escribe el texto de HL en la columna E y la linea D
	jp por_cual		;8f4a

; ----------------------------------------------------------------------
; DATOS catorce_blancos: Catorce blancos
;   0x8f4d..0x8f5c  (15 bytes)
DATA_catorce_blancos:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 8f4d                .

; ======================================================================
; CODIGO 0x8f5c..0x8fb0  (84 bytes)
; ======================================================================


cien_mas:
	ld de,(08fc0h)		;8f5c   ; cuanto se apuesta
	ld hl,003e8h		;8f60   ; despues de mil, cien
	or a			;8f63
	sbc hl,de		;8f64
	jr nz,L_8F6B		;8f66
	ld de,00000h		;8f68   ; antes de cien, mil
L_8F6B:
	ld hl,00064h		;8f6b
	add hl,de			;8f6e
	ld (08fc0h),hl		;8f6f   ; cuanto se apuesta
	jr $-86		;8f72
cien_menos:
	ld de,(08fc0h)		;8f74   ; cuanto se apuesta
	ld hl,00064h		;8f78   ; despues de mil, cien
	or a			;8f7b
	sbc hl,de		;8f7c
	jr nz,L_8F83		;8f7e
	ld de,0044ch		;8f80   ; antes de cien, mil
L_8F83:
	ld hl,00064h		;8f83
	ex de,hl			;8f86
	or a			;8f87
	sbc hl,de		;8f88
	ld (08fc0h),hl		;8f8a   ; cuanto se apuesta
	jr $-113		;8f8d
paga_la_apuesta:
	ld hl,(08fc0h)		;8f8f   ; cuanto se apuesta
	ld de,(0d0cah)		;8f92   ; su dinero
	ex de,hl			;8f96
	or a			;8f97
	sbc hl,de		;8f98
	jr c,no_le_llega		;8f9a
	ld (0d0cah),hl		;8f9c   ; su dinero
	call pon_el_dinero		;8f9f
	ld a,014h		;8fa2   ; ruido de aceptar
	call 0c872h		;8fa4   ; toca lo que diga A y, si es musica, la apunta
	ret			;8fa7
no_le_llega:
	ld a,015h		;8fa8   ; ruido de no
	call 0c872h		;8faa   ; toca lo que diga A y, si es musica, la apunta
	jp ensena_cuanto		;8fad

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha_de_8FB0: La orden que pinta la flecha de
;   la apuesta
;   0x8fb0..0x8fb4  (4 bytes)
DATA_la_orden_que_pinta_la_flecha_de_8FB0:
	defb 020h,000h,0c0h,000h	; 8fb0

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x8fb4..0x8fbe  (10 bytes)
DATA_su_columna:
	defb 000h,000h,080h,000h,008h,000h,008h,000h,000h,000h	; 8fb4  ..........

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra: Si se pinta o se borra
;   0x8fbe..0x8fbf  (1 bytes)
DATA_si_se_pinta_o_se_borra:
	defb 0d0h	; 8fbe

; ----------------------------------------------------------------------
; DATOS por_cual_se_apuesta: Por cual se apuesta
;   0x8fbf..0x8fc0  (1 bytes)
DATA_por_cual_se_apuesta:
	defb 000h	; 8fbf

; ----------------------------------------------------------------------
; DATOS cuanto_se_apuesta: Cuanto se apuesta
;   0x8fc0..0x8fc2  (2 bytes)
DATA_cuanto_se_apuesta:
	defb 000h,000h	; 8fc0

; ======================================================================
; CODIGO 0x8fc2..0x900a  (72 bytes)
; ======================================================================


divide_con_decimales:		; HL entre DE: en A, la fraccion, de 0 a 255
	ld b,010h		;8fc2
L_8FC4:
	sla e		;8fc4
	rl d		;8fc6
	jr c,ya_esta_arriba		;8fc8
	djnz L_8FC4		;8fca
	ret			;8fcc
ya_esta_arriba:
	rr d		;8fcd   ; un paso atras
	rr e		;8fcf
	ld a,019h		;8fd1   ; cuantos bits hay que sacar
	sub b			;8fd3
	ld b,a			;8fd4
	exx			;8fd5   ; el cociente, a cero
	ld bc,00000h		;8fd6
	ld e,000h		;8fd9
	exx			;8fdb
	xor a			;8fdc
	ld c,a			;8fdd
resta_y_mira:
	ld (08fe8h),hl		;8fde   ; lo que queda
	sub c			;8fe1
	sbc hl,de		;8fe2   ; menos el divisor
	ccf			;8fe4
	jr c,mete_el_bit		;8fe5
	ld hl,00000h		;8fe7
	add a,c			;8fea
	or a			;8feb
mete_el_bit:
	exx			;8fec   ; el bit entra en el cociente
	rl e		;8fed
	rl c		;8fef
	rl b		;8ff1
	exx			;8ff3   ; y el divisor baja uno
	srl d		;8ff4
	rr e		;8ff6
	rr c		;8ff8
	djnz resta_y_mira		;8ffa
	sbc a,c			;8ffc
	sbc hl,de		;8ffd
	exx			;8fff
	ld a,e			;9000   ; el redondeo
	push bc			;9001
	exx			;9002
	pop bc			;9003
	ccf			;9004
	adc a,000h		;9005
	ret nc			;9007
	inc bc			;9008
	ret			;9009

; ----------------------------------------------------------------------
; DATOS las_fichas_de_los_tres_monos: Las fichas de los tres monos
;   0x900a..0x9014  (10 bytes)
DATA_las_fichas_de_los_tres_monos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 900a  ..........

; ----------------------------------------------------------------------
; DATOS lo_torpe_que_es_el_primero: Lo torpe que es el primero
;   0x9014..0x9015  (1 bytes)
DATA_lo_torpe_que_es_el_primero:
	defb 000h	; 9014

; ----------------------------------------------------------------------
; DATOS la_ficha_del_segundo: La ficha del segundo
;   0x9015..0x901f  (10 bytes)
DATA_la_ficha_del_segundo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9015  ..........

; ----------------------------------------------------------------------
; DATOS lo_torpe_que_es_el_segundo: Lo torpe que es el segundo
;   0x901f..0x902a  (11 bytes)
DATA_lo_torpe_que_es_el_segundo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 901f  ...........

; ----------------------------------------------------------------------
; DATOS lo_torpe_que_es_el_tercero: Lo torpe que es el tercero
;   0x902a..0x902b  (1 bytes)
DATA_lo_torpe_que_es_el_tercero:
	defb 000h	; 902a

; ----------------------------------------------------------------------
; DATOS las_fichas_de_salida: Las fichas de salida
;   0x902b..0x904c  (33 bytes)
DATA_las_fichas_de_salida:
	defb 001h,000h,060h,000h,064h,064h,03ch,001h,000h,000h,07fh,003h,000h,080h,000h,064h	; 902b  ..`.dd<........d
	defb 064h,03ch,001h,000h,000h,07fh,004h,000h,0a0h,000h,064h,064h,03ch,001h,000h,000h	; 903b  d<........dd<...
	defb 07fh	; 904b

; ----------------------------------------------------------------------
; DATOS cual_ha_ganado: Cual ha ganado
;   0x904c..0x904d  (1 bytes)
DATA_cual_ha_ganado:
	defb 000h	; 904c

; ======================================================================
; CODIGO 0x904d..0x908b  (62 bytes)
; ======================================================================


pinta_un_mono:
	ld l,(ix+002h)		;904d   ; la columna
	ld h,(ix+004h)		;9050   ; la linea
	push hl			;9053
	call borra_un_mono		;9054
	pop de			;9057
	ld l,(ix+000h)		;9058   ; cual es
	ld h,(ix+001h)		;905b   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	call pinta_mono_y_marca		;905e
	ret			;9061
pinta_mono_y_marca:
	ld a,l			;9062   ; 16 lineas cada mono
	add a,a			;9063
	add a,a			;9064
	add a,a			;9065
	add a,a			;9066
	add a,0a8h		;9067
	ld (0908bh),a		;9069   ; la orden que pinta un mono
	ld a,h			;906c
	add a,a			;906d   ; 16 puntos cada postura
	add a,a			;906e
	add a,a			;906f
	add a,a			;9070
	ld (0908dh),a		;9071   ; la postura
	ld a,e			;9074
	ld (0909eh),a		;9075
	ld a,d			;9078
	sub 004h		;9079
	ld (090a0h),a		;907b
	ld hl,0908bh		;907e   ; la orden que pinta un mono
	call 0c806h		;9081   ; da al VDP la orden de 15 bytes de HL
	ld hl,0909ah		;9084   ; la orden que lo ensena
	call 0c806h		;9087   ; da al VDP la orden de 15 bytes de HL
	ret			;908a

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_mono: La orden que pinta un mono
;   0x908b..0x908d  (2 bytes)
DATA_la_orden_que_pinta_un_mono:
	defb 000h,000h	; 908b

; ----------------------------------------------------------------------
; DATOS la_postura: La postura
;   0x908d..0x909a  (13 bytes)
DATA_la_postura:
	defb 000h,001h,0e0h,000h,074h,001h,010h,000h,010h,000h,000h,000h,098h	; 908d  ....t........

; ----------------------------------------------------------------------
; DATOS la_orden_que_lo_ensena: La orden que lo ensena
;   0x909a..0x90a9  (15 bytes)
DATA_la_orden_que_lo_ensena:
	defb 0e0h,000h,070h,001h,000h,000h,000h,000h,010h,000h,018h,000h,000h,000h,0d0h	; 909a  ..p............

; ======================================================================
; CODIGO 0x90a9..0x90bc  (19 bytes)
; ======================================================================


borra_un_mono:
	ld a,l			;90a9
	add a,028h		;90aa
	ld (090bch),a		;90ac   ; la orden que borra un mono
	ld a,h			;90af
	add a,064h		;90b0
	ld (090beh),a		;90b2
	ld hl,090bch		;90b5   ; la orden que borra un mono
	call 0c806h		;90b8   ; da al VDP la orden de 15 bytes de HL
	ret			;90bb

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_un_mono: La orden que borra un mono
;   0x90bc..0x90cb  (15 bytes)
DATA_la_orden_que_borra_un_mono:
	defb 000h,000h,000h,001h,0e0h,000h,070h,001h,010h,000h,018h,000h,000h,000h,0d0h	; 90bc  ......p........

; ======================================================================
; CODIGO 0x90cb..0x927a  (431 bytes)
; ======================================================================


multiplica_por_un_byte:		; HL por A, y se queda con lo de encima
	ld c,a			;90cb
	xor a			;90cc
	ld de,00000h		;90cd
	ex de,hl			;90d0
	ld b,008h		;90d1
un_bit_de_a:
	add hl,hl			;90d3   ; el resultado, un bit a la izquierda
	rla			;90d4
	rlc c		;90d5   ; el bit que toca
	jr nc,otro_bit_de_a		;90d7
	add hl,de			;90d9   ; estaba puesto: suma
	adc a,000h		;90da
otro_bit_de_a:
	djnz un_bit_de_a		;90dc
	ld c,a			;90de   ; deja los dieciseis bits de arriba
	ld a,l			;90df
	ld l,h			;90e0
	ld h,c			;90e1
	ret			;90e2
multiplica_corto:
	push de			;90e3   ; L por H, bit a bit
	ld e,l			;90e4
	ld d,000h		;90e5
	ld l,d			;90e7
	add hl,hl			;90e8
	jr nc,L_90EC		;90e9
	add hl,de			;90eb   ; el bit estaba puesto: suma
L_90EC:
	add hl,hl			;90ec
	jr nc,L_90F0		;90ed
	add hl,de			;90ef
L_90F0:
	add hl,hl			;90f0
	jr nc,L_90F4		;90f1
	add hl,de			;90f3
L_90F4:
	add hl,hl			;90f4
	jr nc,L_90F8		;90f5
	add hl,de			;90f7
L_90F8:
	add hl,hl			;90f8
	jr nc,L_90FC		;90f9
	add hl,de			;90fb
L_90FC:
	add hl,hl			;90fc
	jr nc,L_9100		;90fd
	add hl,de			;90ff
L_9100:
	add hl,hl			;9100
	jr nc,L_9104		;9101
	add hl,de			;9103
L_9104:
	add hl,hl			;9104
	jr nc,L_9108		;9105
	add hl,de			;9107
L_9108:
	pop de			;9108   ; el resultado, en HL
	ret			;9109
multiplica_con_signo:		; Nadie la llama
	bit 7,h		;910a   ; si es negativo
	jr z,multiplica_y_redondea		;910c
	ex af,af'			;910e   ; le cambia el signo
	xor a			;910f   ; y se lo vuelve a cambiar
	sub l			;9110
	ld l,a			;9111
	sbc a,a			;9112
	sub h			;9113
	ld h,a			;9114
	ex af,af'			;9115   ; multiplica como si no lo fuera
	call multiplica_y_redondea		;9116
	xor a			;9119   ; y se lo vuelve a cambiar
	sub l			;911a
	ld l,a			;911b
	sbc a,a			;911c
	sub h			;911d
	ld h,a			;911e
	ret			;911f
multiplica_y_redondea:
	push de			;9120   ; un bit cada vez, ocho seguidas
	ex de,hl			;9121
	ld hl,00000h		;9122
	add a,a			;9125
	jr nc,L_912A		;9126
	ld l,e			;9128   ; el bit estaba puesto: suma
	ld h,d			;9129
L_912A:
	add hl,hl			;912a
	adc a,a			;912b
	jr nc,L_9131		;912c
	add hl,de			;912e
	adc a,000h		;912f
L_9131:
	add hl,hl			;9131
	adc a,a			;9132
	jr nc,L_9138		;9133
	add hl,de			;9135
	adc a,000h		;9136
L_9138:
	add hl,hl			;9138
	adc a,a			;9139
	jr nc,L_913F		;913a
	add hl,de			;913c
	adc a,000h		;913d
L_913F:
	add hl,hl			;913f
	adc a,a			;9140
	jr nc,L_9146		;9141
	add hl,de			;9143
	adc a,000h		;9144
L_9146:
	add hl,hl			;9146
	adc a,a			;9147
	jr nc,L_914D		;9148
	add hl,de			;914a
	adc a,000h		;914b
L_914D:
	add hl,hl			;914d
	adc a,a			;914e
	jr nc,L_9154		;914f
	add hl,de			;9151
	adc a,000h		;9152
L_9154:
	add hl,hl			;9154
	adc a,a			;9155
	jr nc,L_915B		;9156
	add hl,de			;9158
	adc a,000h		;9159
L_915B:
	ld l,h			;915b   ; el byte que pasa de dieciseis bits
	ld h,a			;915c
	pop de			;915d
	ret			;915e
divide_entre_de:
	add a,a			;915f   ; el bit siguiente baja al resto
	adc hl,hl		;9160
	inc a			;9162   ; si cabe, un 1
	sbc hl,de		;9163
	jr nc,bit_6_del_cociente		;9165
	add hl,de			;9167   ; no cabia: se deshace
	dec a			;9168
bit_6_del_cociente:
	add a,a			;9169   ; el bit siguiente baja al resto
	adc hl,hl		;916a
	inc a			;916c   ; si cabe, un 1
	sbc hl,de		;916d
	jr nc,bit_5_del_cociente		;916f
	add hl,de			;9171   ; no cabia: se deshace
	dec a			;9172
bit_5_del_cociente:
	add a,a			;9173   ; el bit siguiente baja al resto
	adc hl,hl		;9174
	inc a			;9176   ; si cabe, un 1
	sbc hl,de		;9177
	jr nc,bit_4_del_cociente		;9179
	add hl,de			;917b   ; no cabia: se deshace
	dec a			;917c
bit_4_del_cociente:
	add a,a			;917d   ; el bit siguiente baja al resto
	adc hl,hl		;917e
	inc a			;9180   ; si cabe, un 1
	sbc hl,de		;9181
	jr nc,bit_3_del_cociente		;9183
	add hl,de			;9185   ; no cabia: se deshace
	dec a			;9186
bit_3_del_cociente:
	add a,a			;9187   ; el bit siguiente baja al resto
	adc hl,hl		;9188
	inc a			;918a   ; si cabe, un 1
	sbc hl,de		;918b
	jr nc,bit_2_del_cociente		;918d
	add hl,de			;918f   ; no cabia: se deshace
	dec a			;9190
bit_2_del_cociente:
	add a,a			;9191   ; el bit siguiente baja al resto
	adc hl,hl		;9192
	inc a			;9194   ; si cabe, un 1
	sbc hl,de		;9195
	jr nc,bit_1_del_cociente		;9197
	add hl,de			;9199   ; no cabia: se deshace
	dec a			;919a
bit_1_del_cociente:
	add a,a			;919b   ; el bit siguiente baja al resto
	adc hl,hl		;919c
	inc a			;919e   ; si cabe, un 1
	sbc hl,de		;919f
	jr nc,L_91A5		;91a1
	add hl,de			;91a3   ; no cabia: se deshace
	dec a			;91a4
L_91A5:
	add a,a			;91a5   ; el bit siguiente baja al resto
	adc hl,hl		;91a6
	inc a			;91a8   ; si cabe, un 1
	sbc hl,de		;91a9
	jr nc,L_91AF		;91ab
	add hl,de			;91ad   ; no cabia: se deshace
	dec a			;91ae
L_91AF:
	ret			;91af
divide_largo:		; Nadie la llama
	push bc			;91b0   ; guarda los registros
	ld a,l			;91b1
	ld l,h			;91b2   ; primero, el byte alto
	ld h,000h		;91b3
	call divide_entre_de		;91b5
	ld c,a			;91b8
	xor a			;91b9
	call divide_entre_de		;91ba   ; y luego, el bajo
	ld h,c			;91bd
	ld l,a			;91be
	pop bc			;91bf
	ret			;91c0
azar_mezclado:
	push de			;91c1
	push hl			;91c2
	ld hl,(0cfach)		;91c3   ; la semilla de la biblioteca, por tres
	ld d,h			;91c6
	ld e,l			;91c7
	add hl,de			;91c8
	add hl,de			;91c9
	ld a,e			;91ca
	add a,h			;91cb
	ld h,a			;91cc   ; la semilla nueva
	ld (0cfach),hl		;91cd   ; la semilla del azar
	pop hl			;91d0
	pop de			;91d1
	ret			;91d2
azar_largo:
	push de			;91d3
	ld hl,(0cfach)		;91d4   ; la semilla de la biblioteca, por tres
	ld d,h			;91d7
	ld e,l			;91d8
	add hl,de			;91d9
	add hl,de			;91da
	ld a,e			;91db
	add a,h			;91dc
	ld h,a			;91dd   ; la semilla nueva
	ld (0cfach),hl		;91de   ; la semilla del azar
	pop de			;91e1
	ret			;91e2
azar_hasta:		; A = tope: devuelve un numero menor
	push hl			;91e3
	ld l,a			;91e4   ; multiplica el azar por el tope
	call azar_mezclado		;91e5
	ld h,a			;91e8
	call multiplica_corto		;91e9
	ld a,h			;91ec
	pop hl			;91ed
	ret			;91ee
contesta_el_ordenador:
	call 0c86fh		;91ef   ; un cuadro
	ld a,(082a0h)		;91f2   ; lo que contestara el ordenador
	bit 0,a		;91f5   ; arriba
	jr nz,dice_que_si		;91f7
	bit 1,a		;91f9   ; bit 1: que diga que no
	jr nz,dice_que_no		;91fb
	call 0c84eh		;91fd   ; un numero al azar de 0 a 255, en A
	and 07fh		;9200   ; si no hay orden, a cara o cruz
	cp 03fh		;9202
	jr c,dice_que_no		;9204
dice_que_si:
	jp 0c863h		;9206   ; da por contestado el si o no
dice_que_no:
	ld hl,0cfb1h		;9209   ; la respuesta: 0 si, 1 no
	ld (hl),001h		;920c
	ld a,013h		;920e   ; ruido de mover la flecha
	call 0c872h		;9210   ; toca lo que diga A y, si es musica, la apunta
	ld bc,02024h		;9213
	ld hl,0cfb2h		;9216   ; la flecha del SI
	ld (hl),b			;9219
	ld a,c			;921a
	ld (0cfb5h),a		;921b   ; la flecha del NO
	ld de,09848h		;921e
	call 0c854h		;9221   ; escribe el texto de HL en la columna E y la linea D
	call 0c86fh		;9224   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c863h		;9227   ; da por contestado el si o no
a_bcd_dos_cifras:		; Nadie la llama
	ld c,064h		;922a   ; 100: las centenas
	call cuantas_veces		;922c
	ld (iy+000h),b		;922f
	ld c,00ah		;9232   ; 10: las decenas
	call cuantas_veces		;9234
	sla b		;9237   ; a la mitad de arriba
	sla b		;9239
	sla b		;923b
	sla b		;923d
	or b			;923f
	ld (iy+001h),a		;9240   ; y las unidades, abajo
	ret			;9243
cuantas_veces:
	ld b,000h		;9244   ; cuantas veces cabe C en A
resta_otra:
	inc b			;9246   ; una mas
	sub c			;9247
	jr nc,resta_otra		;9248
	add a,c			;924a   ; se ha pasado: devuelve lo que sobra
	dec b			;924b
	ret			;924c
a_decimal:		; Suma, por cada bit, lo que vale
	push hl			;924d
	ld (iy+000h),000h		;924e
	ld (iy+001h),000h		;9252
	ld hl,0927bh		;9256   ; los valores de los ocho bits
	ld b,008h		;9259
	ld c,a			;925b
L_925C:
	rlc c		;925c   ; el bit que toca
	call c,suma_en_decimal		;925e   ; si esta puesto, suma lo suyo
	inc hl			;9261   ; el valor del bit siguiente
	inc hl			;9262
	djnz L_925C		;9263
	pop hl			;9265
	ret			;9266
suma_en_decimal:
	ld a,(hl)			;9267   ; lo que vale ese bit
	add a,(iy+001h)		;9268   ; a las dos ultimas cifras
	daa			;926b   ; suma de dos en dos cifras
	ld (iy+001h),a		;926c
	dec hl			;926f
	ld a,(hl)			;9270   ; y lo que se lleva, a las dos primeras
	adc a,(iy+000h)		;9271
	daa			;9274
	ld (iy+000h),a		;9275
	inc hl			;9278
	ret			;9279

; ----------------------------------------------------------------------
; DATOS los_valores_de_los_ocho_bits_en: Los valores de los ocho bits, en
;   decimal: 50, 25, 12.5...
;   0x927a..0x927b  (1 bytes)
DATA_los_valores_de_los_ocho_bits_en:
	defb 050h	; 927a

; ----------------------------------------------------------------------
; DATOS los_valores_de_los_ocho_bits: Los valores de los ocho bits
;   0x927b..0x928a  (15 bytes)
DATA_los_valores_de_los_ocho_bits:
	defb 000h,025h,000h,012h,050h,006h,025h,003h,012h,001h,056h,000h,078h,000h,039h	; 927b  .%..P.%...V.x.9

; ======================================================================
; CODIGO 0x928a..0x92bc  (50 bytes)
; ======================================================================


a_bcd_largo:		; Nadie la llama
	ld de,092bch		;928a   ; 10000, 1000, 100 y 10
	ld bc,00400h		;928d
una_cifra:
	push de			;9290
	ex de,hl			;9291   ; 10000, 1000, 100 o 10
	ld a,(hl)			;9292
	inc hl			;9293
	ld h,(hl)			;9294
	ld l,a			;9295
	ex de,hl			;9296
	xor a			;9297
resta_y_cuenta:
	inc a			;9298
	sbc hl,de		;9299   ; cuantas veces cabe
	jr nc,resta_y_cuenta		;929b
	add hl,de			;929d
	dec a			;929e
	bit 0,b		;929f   ; una cifra en cada mitad del byte
	jr nz,L_92AC		;92a1
	or c			;92a3
	ld (iy+000h),a		;92a4
	inc iy		;92a7
	jp guarda_la_mitad		;92a9
L_92AC:
	rlca			;92ac
	rlca			;92ad
	rlca			;92ae
	rlca			;92af
	ld c,a			;92b0
guarda_la_mitad:
	pop de			;92b1   ; a los cuatro bits de arriba
	inc de			;92b2
	inc de			;92b3
	djnz una_cifra		;92b4
	ld a,l			;92b6
	or c			;92b7
	ld (iy+000h),a		;92b8
	ret			;92bb

; ----------------------------------------------------------------------
; DATOS 10000_1000_100_y_10: 10000, 1000, 100 y 10
;   0x92bc..0x92c4  (8 bytes)
DATA_92BC:
	defb 010h,027h,0e8h,003h,064h,000h,00ah,000h	; 92bc  .'..d...

; ======================================================================
; CODIGO 0x92c4..0x9382  (190 bytes)
; ======================================================================


de_bcd:		; Nadie la llama
	ld hl,00000h		;92c4
	ld de,092bch		;92c7   ; 10000, 1000, 100 y 10
	ld b,005h		;92ca
suma_una_cifra:
	push de			;92cc
	ex de,hl			;92cd   ; 10000, 1000, 100 o 10
	ld a,(hl)			;92ce
	inc hl			;92cf
	ld h,(hl)			;92d0
	ld l,a			;92d1
	ex de,hl			;92d2
	ld a,(iy+000h)		;92d3   ; la mitad de abajo del byte
	bit 0,b		;92d6
	jr z,L_92E0		;92d8
	rrca			;92da   ; o la de arriba
	rrca			;92db
	rrca			;92dc
	rrca			;92dd
	dec iy		;92de
L_92E0:
	and 00fh		;92e0
	push bc			;92e2
	ld b,a			;92e3
cuenta_la_cifra:
	add hl,de			;92e4
	djnz cuenta_la_cifra		;92e5   ; lo que vale, tantas veces como diga
	pop bc			;92e7
	inc iy		;92e8
	pop de			;92ea
	inc de			;92eb
	inc de			;92ec
	djnz suma_una_cifra		;92ed
	ret			;92ef
multiplica_en_bcd:		; Nadie la llama
	push de			;92f0
	ld de,09383h		;92f1   ; lo que se multiplica
	ld bc,00003h		;92f4
	ldir		;92f7   ; 3 bytes
	pop hl			;92f9
	ld de,09386h		;92fa
	ld bc,00003h		;92fd
	ldir		;9300   ; 3 bytes
	ld (iy+000h),000h		;9302
	ld (iy+001h),000h		;9306
	ld (iy+002h),000h		;930a
	ld (iy+003h),000h		;930e
	ld (iy+004h),000h		;9312
	ld (iy+005h),000h		;9316
	ld hl,09383h		;931a   ; lo que se multiplica
	ld de,0938ah		;931d
	ld bc,00003h		;9320
	ldir		;9323   ; 3 bytes
	ex de,hl			;9325
	xor a			;9326
	ld b,004h		;9327
L_9329:
	dec hl			;9329
	rld		;932a
	djnz L_9329		;932c
	ld ix,09388h		;932e
	ld c,003h		;9332
una_cifra_del_producto:
	ld de,09385h		;9334   ; dos cifras en cada byte
	ld a,(ix+000h)		;9337   ; la de la derecha
	push af			;933a
	call suma_varias_veces		;933b
	pop af			;933e   ; la de la izquierda
	rrca			;933f
	rrca			;9340
	rrca			;9341
	rrca			;9342
	ld de,0938ch		;9343
	call suma_varias_veces		;9346
	dec ix		;9349   ; el byte anterior
	dec iy		;934b
	dec c			;934d
	jr nz,una_cifra_del_producto		;934e
	ld de,00003h		;9350
	add iy,de		;9353
	ret			;9355
suma_varias_veces:
	and 00fh		;9356
	ret z			;9358
	ld b,a			;9359
suma_una_vez:
	push de			;935a   ; de dos en dos cifras, de derecha a izquierda
	ld a,(de)			;935b
	add a,(iy+005h)		;935c
	daa			;935f   ; ajusta a decimal
	ld (iy+005h),a		;9360
	dec de			;9363
	ld a,(de)			;9364
	adc a,(iy+004h)		;9365   ; con lo que se lleva
	daa			;9368
	ld (iy+004h),a		;9369
	dec de			;936c
	ld a,(de)			;936d   ; la cifra de la izquierda
	adc a,(iy+003h)		;936e
	daa			;9371
	ld (iy+003h),a		;9372
	dec de			;9375
	ld a,(de)			;9376
	adc a,(iy+002h)		;9377
	daa			;937a
	ld (iy+002h),a		;937b
	pop de			;937e
	djnz suma_una_vez		;937f
	ret			;9381

; ----------------------------------------------------------------------
; DATOS un_cero: Un cero
;   0x9382..0x9383  (1 bytes)
DATA_un_cero:
	defb 000h	; 9382

; ----------------------------------------------------------------------
; DATOS lo_que_se_multiplica: Lo que se multiplica
;   0x9383..0x938e  (11 bytes)
DATA_lo_que_se_multiplica:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h	; 9383  ..........0

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   un trozo de la division, y E5
;   0x938e..0x9400  (114 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 002h,019h,03dh,087h,0edh,06ah,03ch,0edh,052h,030h,002h,019h,03dh,087h,0edh,06ah	; 938e  ..=..j<.R0..=..j
	defb 03ch,0edh,052h,030h,002h,019h,03dh,087h,0edh,06ah,03ch,0edh,052h,030h,002h,019h	; 939e  <.R0..=..j<.R0..
	defb 03dh,0c9h,0c5h,07dh,06ch,026h,000h,0cdh,05fh,091h,04fh,0afh,0cdh,05fh,091h,061h	; 93ae  =..}l&.._.O.._.a
	defb 06fh,0c1h,0c9h,0d5h,0e5h,02ah,0ach,0cfh,054h,05dh,019h,019h,07bh,084h,067h,022h	; 93be  o....*..T]..{.g"
	defb 0ach,0cfh,0e1h,0d1h,0c9h,0d5h,02ah,0ach,0cfh,054h,05dh,019h,019h,07bh,084h,067h	; 93ce  ......*..T]..{.g
	defb 022h,0ach,0cfh,0d1h,0c9h,0e5h,06fh,0cdh,0c1h,091h,067h,0cdh,0e3h,090h,07ch,0e1h	; 93de  ".....o...g...|.
	defb 0c9h,0cdh,06fh,0c8h,03ah,0a0h,082h,0cbh,047h,020h,00dh,0cbh,04fh,020h,00ch,0cdh	; 93ee  ..o.:...G ..O ..
	defb 04eh,0c8h	; 93fe
