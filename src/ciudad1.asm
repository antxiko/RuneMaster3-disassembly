; ==========================================================================
; Rune Master III - la ciudad (disco 1, sector 166, se ejecuta en 8000)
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
	ld (082cch),a		;8013   ; por que idea va el ordenador
	ld a,009h		;8016   ; la musica de la ciudad
	call 0c872h		;8018   ; toca lo que diga A y, si es musica, la apunta
	ld a,(0d0ddh)		;801b   ; en la ciudad se recuperan todos los MP
	ld (0d0c3h),a		;801e   ; sus MP
	call pon_los_mp		;8021   ; los MP, en el marco
	ld a,(0d0e2h)		;8024   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
	and 0fdh		;8027   ; bit 1: ya no esta enfermo
	ld (0d0e2h),a		;8029   ; sus avisos: 0 retenido, 1 enfermo, 2 algo que lleva, 3 emboscada, 5 suceso ya visto
elige_sitio:
	ld hl,082f8h		;802c   ; la orden que limpia la ventana
	call 0c806h		;802f   ; da al VDP la orden de 15 bytes de HL
	call 0c857h		;8032   ; el menu ocupa la ventana de la derecha
	ld hl,0890bh		;8035   ; menu de la ciudad
	ld e,068h		;8038
	ld d,010h		;803a   ; el menu
	call 0c854h		;803c   ; escribe el texto de HL en la columna E y la linea D
	ld a,001h		;803f   ; empieza por la plaza
	ld (08307h),a		;8041   ; la opcion senalada
a_donde_va:
	call 0c86ch		;8044   ; con acarreo si el que juega ahora lo lleva el ordenador
	call c,piensa_a_donde_ir		;8047   ; una persona usa las flechas
	ld hl,082e9h		;804a   ; la orden que borra las flechas
	call 0c806h		;804d   ; da al VDP la orden de 15 bytes de HL
	ld a,(08307h)		;8050   ; la flecha, en su fila
	dec a			;8053
	add a,a			;8054
	add a,a			;8055
	add a,a			;8056
	add a,a			;8057
	add a,020h		;8058
	ld (082e0h),a		;805a   ; la linea de la flecha
	ld hl,082dah		;805d   ; 16 lineas por opcion, desde la 32
	call 0c806h		;8060   ; la flecha
	call 0c86ch		;8063   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp c,el_ordenador_entra		;8066
L_8069:
	call espera_un_cuadro		;8069   ; un cuadro
	ld a,(0cf49h)		;806c   ; lo que se acaba de apretar
	bit 0,a		;806f   ; arriba
	jr nz,$+79		;8071
	bit 1,a		;8073   ; bit 1: que diga que no
	jr nz,$+94		;8075
	bit 4,a		;8077   ; la barra
	jr nz,entra_en_el_sitio		;8079
	bit 5,a		;807b   ; SHIFT
	jr z,L_8069		;807d
	ld a,013h		;807f   ; SHIFT: a la puerta
	call 0c872h		;8081   ; toca lo que diga A y, si es musica, la apunta
	ld a,005h		;8084   ; la ultima opcion es salir
	ld (08307h),a		;8086   ; la opcion senalada
	jp a_donde_va		;8089
entra_en_el_sitio:
	ld a,014h		;808c   ; ruido de aceptar
	call 0c872h		;808e   ; toca lo que diga A y, si es musica, la apunta
	ld hl,082f8h		;8091   ; la orden que limpia la ventana
	call 0c806h		;8094   ; da al VDP la orden de 15 bytes de HL
	call 0c80fh		;8097   ; limpia el cuadro de texto
	ld a,(08307h)		;809a   ; la opcion senalada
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
	defb 013h,083h,0adh,083h,06eh,085h,01ch,087h,0b6h,080h	; 80ac  ....n.....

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
	ld a,(08307h)		;80c5   ; la opcion senalada
	dec a			;80c8
	jr nz,L_80CD		;80c9
	ld a,005h		;80cb   ; antes de la primera, la ultima
L_80CD:
	ld (08307h),a		;80cd   ; la opcion senalada
	jp a_donde_va		;80d0
sitio_siguiente:
	ld a,013h		;80d3   ; ruido de mover la flecha
	call 0c872h		;80d5   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;80d8   ; la opcion senalada
	cp 005h		;80db
	jr nz,L_80E0		;80dd
	xor a			;80df   ; despues de la ultima, la primera
L_80E0:
	inc a			;80e0
	ld (08307h),a		;80e1   ; la opcion senalada
	jp a_donde_va		;80e4
piensa_a_donde_ir:		; El ordenador mira por turno: hombres, armas, objetos, monos y salir
	ld hl,0924fh		;80e7   ; que contesta ante un si o no
	ld (0cfa9h),hl		;80ea   ; que hace el ordenador ante un si o no
	ld hl,(0d0cah)		;80ed   ; sin dinero, fuera
	ld a,l			;80f0
	or h			;80f1   ; ni una moneda
	jr z,$+27		;80f2
	ld a,(082cch)		;80f4   ; cada vez, lo siguiente
	inc a			;80f7
	ld (082cch),a		;80f8   ; por que idea va el ordenador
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
; CODIGO 0x810d..0x82cc  (447 bytes)
; ======================================================================


se_va:
	ld a,005h		;810d
	ld (08307h),a		;810f   ; la opcion senalada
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
a_la_plaza:
	ld a,001h		;8129
	ld (08307h),a		;812b   ; la opcion senalada
	ld (082cdh),a		;812e   ; que diga que si
	ret			;8131
completa_los_hombres:
	ld a,(0d0dch)		;8132   ; los hombres que puede llevar
	ld c,a			;8135
	ld a,(0d0c2h)		;8136   ; sus hombres
	cp c			;8139
	jr z,$-83		;813a
	ld a,001h		;813c
	ld (08307h),a		;813e   ; la opcion senalada
	ld (082cdh),a		;8141   ; lo que contestara el ordenador
	ret			;8144
le_falta_arma:
	ld a,(0d0d1h)		;8145   ; su arma
	cp 00dh		;8148   ; 0D: la mejor
	jr nc,$-99		;814a
	ld hl,(0d0cah)		;814c   ; su dinero
	ld de,00064h		;814f   ; cien monedas, la mas barata
	or a			;8152
	sbc hl,de		;8153
	jr c,$-110		;8155
	ld a,002h		;8157
	ld (08307h),a		;8159   ; manda la idea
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
	ld hl,08562h		;816b   ; lo que cuesta cada arma
	call palabra_a		;816e   ; el precio de esa arma
	scf			;8171
	sbc hl,de		;8172
	jr c,es_mejor		;8174   ; le llega
	dec c			;8176
	jr nz,mira_un_arma		;8177
no_compra_arma:
	xor a			;8179
	ld (08308h),a		;817a   ; en que hoja de la lista esta
	ld a,005h		;817d
	ld (08307h),a		;817f   ; la opcion senalada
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
	ld (08307h),a		;8193   ; la opcion senalada
	xor a			;8196
	ld (08308h),a		;8197   ; en que hoja de la lista esta
	ret			;819a
L_819B:
	sub 004h		;819b
	ld (08307h),a		;819d   ; la opcion senalada
	ld a,001h		;81a0
	ld (08308h),a		;81a2   ; en que hoja de la lista esta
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
hay_hueco:
	ld a,c			;81b4
	or a			;81b5
	jp z,piensa_a_donde_ir		;81b6   ; el ordenador mira por turno
	ld hl,(0d0cah)		;81b9   ; su dinero
	ld de,000c8h		;81bc   ; doscientas monedas
	or a			;81bf
	sbc hl,de		;81c0
	jp c,piensa_a_donde_ir		;81c2   ; menos de doscientas
	ld a,003h		;81c5
	ld (08307h),a		;81c7   ; la opcion senalada
	ret			;81ca
el_ordenador_compra_el_objeto:
	call 0c86fh		;81cb   ; los 30 cuadros que el ordenador espera antes de contestar
	jp compra_el_objeto		;81ce
piensa_que_objeto:
	ld hl,0d0d2h		;81d1   ; sus siete objetos
	ld bc,00700h		;81d4
	ld d,000h		;81d7   ; cuenta los huecos y las pildoras
L_81D9:
	ld a,(hl)			;81d9
	inc hl			;81da
	or a			;81db
	jr nz,L_81DF		;81dc
	inc d			;81de
L_81DF:
	sub 001h		;81df
	jr c,L_81E8		;81e1
	cp 003h		;81e3
	jr nc,L_81E8		;81e5
	inc c			;81e7
L_81E8:
	djnz L_81D9		;81e8
	ld a,d			;81ea
	or a			;81eb
	jp z,no_compra_objeto		;81ec
con_tres_pildoras:
	ld a,c			;81ef
	cp 003h		;81f0
	jr c,una_pildora		;81f2
	ld a,064h		;81f4   ; de 0 a 99
	call azar_hasta		;81f6
	ld c,a			;81f9
	ld a,(0d0d1h)		;81fa   ; su arma
	cp 00dh		;81fd   ; la mejor es la 13
	ld a,c			;81ff
	jr z,el_libro		;8200
	cp 01eh		;8202   ; una de cada tres veces piensa en algo especial
	jr nc,una_pildora		;8204
el_libro:
	cp 014h		;8206
	jr c,la_carta		;8208
	ld hl,(0d0cah)		;820a   ; su dinero
	ld de,00320h		;820d   ; ochocientas
	sbc hl,de		;8210
	jp c,no_compra_objeto		;8212
	ld a,007h		;8215   ; 7: el libro de Sun Wu
	call cuantos_lleva		;8217   ; C, uno mas de los que tenga del objeto A
	dec c			;821a
	jp z,no_compra_objeto		;821b
	ld a,004h		;821e
	jp marca_el_objeto		;8220
la_carta:
	cp 00ah		;8223
	jr c,el_caballo		;8225
	ld a,(0d0e6h)		;8227   ; con cinco generales no la quiere
	cp 005h		;822a
	jr z,una_pildora		;822c
	ld hl,(0d0cah)		;822e   ; su dinero
	ld de,003e8h		;8231   ; mil
	or a			;8234
	sbc hl,de		;8235
	jr c,una_pildora		;8237
	ld a,006h		;8239   ; mira si lleva el objeto 6, que es el caballo: tenia que ser el 5
	call cuantos_lleva		;823b   ; C, uno mas de los que tenga del objeto A
	dec c			;823e
	jp z,no_compra_objeto		;823f
	ld a,006h		;8242   ; lo sexto de la tienda: la carta secreta
	jp marca_el_objeto		;8244
el_caballo:
	ld hl,(0d0cah)		;8247   ; su dinero
	ld de,001f4h		;824a   ; quinientas
	or a			;824d
	sbc hl,de		;824e
	jr c,no_compra_objeto		;8250
	ld a,005h		;8252   ; mira si lleva el objeto 5, que es la carta: tenia que ser el 6
	call cuantos_lleva		;8254   ; C, uno mas de los que tenga del objeto A
	dec c			;8257
	jp z,no_compra_objeto		;8258
	ld a,005h		;825b   ; lo quinto de la tienda: el caballo veloz
	jp marca_el_objeto		;825d
cuantos_lleva:		; C, uno mas de los que tenga del objeto A
	ld hl,0d0d2h		;8260   ; sus siete objetos
	ld bc,00700h		;8263
L_8266:
	ld d,(hl)			;8266
	inc hl			;8267
	cp d			;8268
	jr nz,L_826C		;8269
	inc c			;826b
L_826C:
	djnz L_8266		;826c
	ret			;826e
una_pildora:
	ld a,(0d0dch)		;826f   ; los hombres que puede llevar
	cp 046h		;8272   ; la de cien, si le caben 70
	jr c,L_8285		;8274
	ld hl,(0d0cah)		;8276   ; su dinero
	ld de,003e8h		;8279
	sbc hl,de		;827c
	jr c,L_8285		;827e
	ld a,003h		;8280
	jp marca_el_objeto		;8282
L_8285:
	ld a,(0d0dch)		;8285   ; la de cincuenta, si le caben 35
	cp 023h		;8288
	jr c,la_barata		;828a
	ld hl,(0d0cah)		;828c   ; su dinero
	ld de,001f4h		;828f
	sbc hl,de		;8292
	jr c,la_barata		;8294
	ld a,002h		;8296
	jp marca_el_objeto		;8298
la_barata:
	or a			;829b
	ld hl,(0d0cah)		;829c   ; su dinero
	ld de,000c8h		;829f
	sbc hl,de		;82a2
	jr c,no_compra_objeto		;82a4
	ld a,001h		;82a6
	jp marca_el_objeto		;82a8
no_compra_objeto:
	xor a			;82ab
	ld (08308h),a		;82ac   ; en que hoja de la lista esta
	ld a,005h		;82af
	ld (08307h),a		;82b1   ; la opcion senalada
	ret			;82b4
marca_el_objeto:
	cp 005h		;82b5
	jr nc,L_82C1		;82b7
	ld (08307h),a		;82b9   ; la opcion senalada
	xor a			;82bc
	ld (08308h),a		;82bd   ; en que hoja de la lista esta
	ret			;82c0
L_82C1:
	sub 004h		;82c1
	ld (08307h),a		;82c3   ; la opcion senalada
	ld a,001h		;82c6
	ld (08308h),a		;82c8   ; en que hoja de la lista esta
	ret			;82cb

; ----------------------------------------------------------------------
; DATOS por_que_idea_va_el_ordenador: Por que idea va el ordenador
;   0x82cc..0x82cd  (1 bytes)
DATA_por_que_idea_va_el_ordenador:
	defb 000h	; 82cc

; ----------------------------------------------------------------------
; DATOS lo_que_contestara_el_ordenador: Lo que contestara el ordenador
;   0x82cd..0x82ce  (1 bytes)
DATA_lo_que_contestara_el_ordenador:
	defb 000h	; 82cd

; ======================================================================
; CODIGO 0x82ce..0x82da  (12 bytes)
; ======================================================================


espera_un_cuadro:
	xor a			;82ce
	ld (0cf53h),a		;82cf   ; cuenta de cuadros
L_82D2:
	ld a,(0cf53h)		;82d2   ; la interrupcion lo sube
	or a			;82d5
	ret nz			;82d6
	jp L_82D2		;82d7

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha: La orden que pinta la flecha
;   0x82da..0x82e0  (6 bytes)
DATA_la_orden_que_pinta_la_flecha:
	defb 020h,000h,0c0h,000h,060h,000h	; 82da

; ----------------------------------------------------------------------
; DATOS la_linea_de_la_flecha: La linea de la flecha
;   0x82e0..0x82e9  (9 bytes)
DATA_la_linea_de_la_flecha:
	defb 020h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 82e0   ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_las_flechas: La orden que borra las flechas
;   0x82e9..0x82f8  (15 bytes)
DATA_la_orden_que_borra_las_flechas:
	defb 000h,000h,000h,000h,060h,000h,020h,000h,008h,000h,050h,000h,000h,000h,0c0h	; 82e9  ....`. ...P....

; ----------------------------------------------------------------------
; DATOS la_orden_que_limpia_la_ventana: La orden que limpia la ventana
;   0x82f8..0x8307  (15 bytes)
DATA_la_orden_que_limpia_la_ventana:
	defb 000h,000h,000h,000h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0c0h	; 82f8  ........8.p....

; ----------------------------------------------------------------------
; DATOS la_opcion_senalada: La opcion senalada
;   0x8307..0x8308  (1 bytes)
DATA_la_opcion_senalada:
	defb 000h	; 8307

; ----------------------------------------------------------------------
; DATOS en_que_hoja_de_la_lista_esta: En que hoja de la lista esta
;   0x8308..0x8313  (11 bytes)
DATA_en_que_hoja_de_la_lista_esta:
	defb 000h,000h,000h,020h,000h,0e0h,0ffh,001h,000h,0ffh,0ffh	; 8308  ... .......

; ======================================================================
; CODIGO 0x8313..0x839e  (139 bytes)
; ======================================================================


plaza:		; «Los que quieran luchar por la justicia, que vengan»
	ld hl,0839eh		;8313   ; el dibujo de los voluntarios
	call 0c806h		;8316   ; da al VDP la orden de 15 bytes de HL
	call 0c85ah		;8319   ; pasa el dibujo que hay preparado a la ventana grande
	ld hl,088d8h		;831c   ; «Quien quiera luchar por la justicia»
	call 0c851h		;831f   ; el que llama a los voluntarios
	ld a,(0d0c2h)		;8322   ; los que le faltan
	ld c,a			;8325
	ld a,(0d0dch)		;8326   ; los hombres que puede llevar
	sub c			;8329
	or a			;832a
	jr z,nadie_viene		;832b   ; ya esta completo
	ld l,a			;832d
	ld h,000h		;832e
	push hl			;8330
	call numero		;8331   ; HL en cinco letras
	ld hl,08b84h		;8334   ; las tres ultimas cifras
	ld (0cfbfh),hl		;8337   ; los que se han apuntado
	ld hl,08a7dh		;833a   ; pregunta si los contrata
	call 0c851h		;833d   ; escribe el texto de HL en el cuadro
	ld hl,08b82h		;8340   ; las cinco cifras
	ld (0cfbfh),hl		;8343   ; las cifras del numero
	ld a,(0cfb1h)		;8346   ; la respuesta
	or a			;8349
	pop hl			;834a
	jp nz,elige_sitio		;834b
	push hl			;834e
	ld de,(0d0cah)		;834f   ; dos monedas cada uno
	srl d		;8353   ; la mitad del dinero: a dos monedas cada uno
	rr e		;8355
	sbc hl,de		;8357   ; si no le llega, los que pueda pagar
	pop hl			;8359
	jr c,paga_a_los_hombres		;835a
	ex de,hl			;835c
paga_a_los_hombres:
	push hl			;835d
	ld a,(0d0c2h)		;835e   ; sus hombres
	add a,l			;8361   ; los nuevos
	ld (0d0c2h),a		;8362   ; sus hombres
	add hl,hl			;8365   ; dos monedas por hombre
	ex de,hl			;8366
	ld hl,(0d0cah)		;8367   ; su dinero
	or a			;836a
	sbc hl,de		;836b
	ld (0d0cah),hl		;836d   ; su dinero
	call pon_el_dinero		;8370
	call pon_los_hombres		;8373
	pop hl			;8376   ; los hombres y el dinero, en el marco
	call numero		;8377   ; HL en cinco letras
	ld hl,08b84h		;837a   ; las tres ultimas cifras
	ld (0cfbfh),hl		;837d   ; las cifras del numero
	ld hl,088f7h		;8380   ; cuantos han entrado
	call 0c851h		;8383   ; escribe el texto de HL en el cuadro
	ld hl,08b82h		;8386   ; cuantos han entrado
	ld (0cfbfh),hl		;8389   ; las cifras del numero
	call 0c80fh		;838c   ; limpia el cuadro de texto
	jp elige_sitio		;838f
nadie_viene:		; Con todos los hombres no se apunta nadie
	ld hl,08a42h		;8392   ; «No se ha presentado nadie»
	call 0c851h		;8395   ; escribe el texto de HL en el cuadro
	call 0c80fh		;8398   ; limpia el cuadro de texto
	jp elige_sitio		;839b

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_de_los_voluntarios: La orden del dibujo de los
;   voluntarios
;   0x839e..0x83ad  (15 bytes)
DATA_la_orden_del_dibujo_de_los_voluntarios:
	defb 000h,000h,070h,001h,090h,000h,000h,002h,070h,000h,070h,000h,000h,000h,0d0h	; 839e  ..p.....p.p....

; ======================================================================
; CODIGO 0x83ad..0x851f  (370 bytes)
; ======================================================================


tienda_de_armas:
	ld hl,0853dh		;83ad   ; el armero
	call 0c806h		;83b0   ; da al VDP la orden de 15 bytes de HL
	ld hl,08881h		;83b3   ; el armero saluda
	call 0c851h		;83b6   ; escribe el texto de HL en el cuadro
	xor a			;83b9   ; la primera hoja
	ld (08308h),a		;83ba   ; en que hoja de la lista esta
	ld a,001h		;83bd
	ld (08307h),a		;83bf   ; la opcion senalada
hoja_de_armas:
	call 0c86ch		;83c2   ; con acarreo si el que juega ahora lo lleva el ordenador
	call c,piensa_que_arma		;83c5   ; la mas cara que pueda pagar, si es mejor que la suya
	call 0c857h		;83c8   ; pasa la ventana de la derecha, columna a columna
	ld a,(08308h)		;83cb   ; en que hoja de la lista esta
	ld hl,0854ch		;83ce   ; las dos hojas de armas
	call palabra_a		;83d1
	ld e,050h		;83d4   ; la lista de esta hoja
	ld d,010h		;83d6
	call 0c854h		;83d8   ; escribe el texto de HL en la columna E y la linea D
flecha_de_armas:
	ld hl,0852eh		;83db   ; la orden que borra las flechas
	call 0c806h		;83de   ; da al VDP la orden de 15 bytes de HL
	ld a,(08307h)		;83e1   ; la opcion senalada
	dec a			;83e4
	add a,a			;83e5
	add a,a			;83e6
	add a,a			;83e7
	add a,a			;83e8
	add a,020h		;83e9
	ld (08525h),a		;83eb   ; 16 lineas por opcion, desde la 32
	ld hl,0851fh		;83ee   ; la orden que pinta la flecha de las armas
	call 0c806h		;83f1   ; da al VDP la orden de 15 bytes de HL
	call 0c86ch		;83f4   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp c,el_ordenador_compra_el_arma		;83f7
que_arma:
	call espera_un_cuadro		;83fa
	ld a,(0cf49h)		;83fd   ; lo que se acaba de apretar
	bit 0,a		;8400   ; arriba
	jr nz,arma_anterior		;8402   ; arriba
	bit 1,a		;8404   ; abajo
	jr nz,arma_siguiente		;8406
	bit 2,a		;8408   ; izquierda: la otra hoja
	jr nz,otra_hoja_de_armas		;840a
	bit 3,a		;840c   ; derecha: la otra hoja
	jr nz,otra_hoja_de_armas		;840e
	bit 4,a		;8410   ; la barra
	jr nz,compra_el_arma		;8412
	bit 5,a		;8414   ; SHIFT
	jr z,que_arma		;8416
	ld a,013h		;8418   ; ruido de mover la flecha
	call 0c872h		;841a   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08308h)		;841d   ; en que hoja de la lista esta
	ld hl,08550h		;8420   ; cuantas opciones tiene cada hoja
	call byte_a		;8423
	ld (08307h),a		;8426   ; la opcion senalada
	jp flecha_de_armas		;8429
arma_anterior:
	ld a,013h		;842c   ; ruido de mover la flecha
	call 0c872h		;842e   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;8431   ; la opcion senalada
	dec a			;8434
	jr nz,L_8440		;8435
	ld a,(08308h)		;8437   ; en que hoja de la lista esta
	ld hl,08550h		;843a   ; cuantas opciones tiene cada hoja
	call byte_a		;843d
L_8440:
	ld (08307h),a		;8440   ; la opcion senalada
	jp flecha_de_armas		;8443
arma_siguiente:
	ld a,013h		;8446   ; ruido de mover la flecha
	call 0c872h		;8448   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;844b   ; la opcion senalada
	ld c,a			;844e
	ld a,(08308h)		;844f   ; en que hoja de la lista esta
	ld hl,08550h		;8452   ; cuantas opciones tiene cada hoja
	call byte_a		;8455
	cp c			;8458
	jr nz,L_845D		;8459
	ld c,000h		;845b
L_845D:
	inc c			;845d
	ld a,c			;845e
	ld (08307h),a		;845f   ; la opcion senalada
	jp flecha_de_armas		;8462
compra_el_arma:
	ld a,014h		;8465   ; ruido de aceptar
	call 0c872h		;8467   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;846a   ; la opcion senalada
	ld c,a			;846d
	ld a,(08308h)		;846e   ; en que hoja de la lista esta
	or a			;8471
	jr z,L_8477		;8472
	ld a,(08550h)		;8474   ; las de la segunda hoja van detras
L_8477:
	add a,c			;8477
	dec a			;8478
	ld hl,08552h		;8479   ; que hace cada opcion
	call palabra_a		;847c
	jp (hl)			;847f   ; salta ahi
otra_hoja_de_armas:
	ld a,013h		;8480   ; ruido de mover la flecha
	call 0c872h		;8482   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08308h)		;8485   ; en que hoja de la lista esta
	xor 001h		;8488
	ld (08308h),a		;848a   ; en que hoja de la lista esta
	ld a,001h		;848d
	ld (08307h),a		;848f   ; la opcion senalada
	jp hoja_de_armas		;8492
arma_de_la_segunda_hoja:
	ld a,(08307h)		;8495   ; la opcion senalada
	add a,004h		;8498
	ld (0871bh),a		;849a   ; lo que se compra, de 1 en adelante
	jp L_84A6		;849d
arma_de_la_primera_hoja:
	ld a,(08307h)		;84a0   ; la opcion senalada
	ld (0871bh),a		;84a3   ; lo que se compra, de 1 en adelante
L_84A6:
	ld c,a			;84a6   ; la que lleva ahora
	ld hl,0d0d1h		;84a7   ; su arma
	ld a,(hl)			;84aa
	or a			;84ab
	jr z,L_84B0		;84ac   ; de 8 a 13; le quita 7
	sub 007h		;84ae
L_84B0:
	cp c			;84b0   ; la suya es igual o mejor
	jr c,la_paga		;84b1
	call 0c80fh		;84b3   ; la que lleva es igual o mejor
	ld hl,08b0ah		;84b6   ; «Con la que lleva le basta»
	call 0c851h		;84b9   ; escribe el texto de HL en el cuadro
	jp flecha_de_armas		;84bc
la_paga:
	ld a,(0871bh)		;84bf   ; lo que se compra, de 1 en adelante
	ld hl,08562h		;84c2   ; lo que cuesta
	dec a			;84c5
	call palabra_a		;84c6
	ex de,hl			;84c9
	ld hl,(0d0cah)		;84ca   ; su dinero
	or a			;84cd   ; no le llega
	sbc hl,de		;84ce
	jr c,no_le_llega_para_el_arma		;84d0
	ld (0d0cah),hl		;84d2   ; su dinero
cambia_el_arma:
	ld hl,0d0d1h		;84d5   ; su arma
	ld a,(hl)			;84d8   ; 0: no lleva ninguna
	or a			;84d9
	jr z,L_84DE		;84da
	sub 007h		;84dc
L_84DE:
	ld c,a			;84de
	ld a,(0d0dfh)		;84df   ; los puntos fijos de su ataque
	sub c			;84e2   ; quita lo que sumaba la de antes
	ld bc,(0871bh)		;84e3   ; lo que se compra, de 1 en adelante
	add a,c			;84e7   ; y suma lo de la nueva
	cp 00ah		;84e8
	jr c,L_84EE		;84ea
	ld a,009h		;84ec   ; no mas de 9
L_84EE:
	ld (0d0dfh),a		;84ee   ; los puntos fijos de su ataque
	ld a,c			;84f1   ; y lo que suma, para despues
	ld (0d0e7h),a		;84f2   ; lo que suma su arma
	add a,007h		;84f5   ; se apunta en el primer hueco
	ld (hl),a			;84f7
	call 0c80fh		;84f8   ; limpia el cuadro de texto
	ld hl,08a6ah		;84fb   ; el armero se despide
	call 0c851h		;84fe   ; escribe el texto de HL en el cuadro
	call pinta_los_objetos		;8501
	call pon_el_dinero		;8504
	call pon_el_ataque		;8507
	jp hoja_de_armas		;850a
no_le_llega_para_el_arma:
	call 0c80fh		;850d   ; limpia el cuadro de texto
	ld hl,08a35h		;8510   ; «No llega el dinero»
	call 0c851h		;8513   ; no le llega
	jp flecha_de_armas		;8516
sale_de_la_tienda:
	call 0c80fh		;8519   ; limpia el cuadro de texto
	jp elige_sitio		;851c

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha_de: La orden que pinta la flecha de las
;   armas
;   0x851f..0x8525  (6 bytes)
DATA_la_orden_que_pinta_la_flecha_de:
	defb 020h,000h,0c0h,000h,048h,000h	; 851f

; ----------------------------------------------------------------------
; DATOS su_linea: Su linea
;   0x8525..0x852e  (9 bytes)
DATA_su_linea:
	defb 020h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 8525   ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_las_flechas_852E: La orden que borra las flechas
;   0x852e..0x853d  (15 bytes)
DATA_la_orden_que_borra_las_flechas_852E:
	defb 000h,000h,000h,000h,048h,000h,020h,000h,008h,000h,050h,000h,000h,000h,0c0h	; 852e  ....H. ...P....

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_del_armero: La orden del dibujo del armero
;   0x853d..0x854c  (15 bytes)
DATA_la_orden_del_dibujo_del_armero:
	defb 038h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0d0h	; 853d  8.......8.p....

; ----------------------------------------------------------------------
; DATOS las_dos_hojas_de_armas: Las dos hojas de armas
;   0x854c..0x8550  (4 bytes)
DATA_las_dos_hojas_de_armas:
	defb 036h,089h,081h,089h	; 854c

; ----------------------------------------------------------------------
; DATOS cuantas_opciones_tiene_cada_hoja: Cuantas opciones tiene cada hoja
;   0x8550..0x8552  (2 bytes)
DATA_cuantas_opciones_tiene_cada_hoja:
	defb 005h,003h	; 8550

; ----------------------------------------------------------------------
; DATOS que_hace_cada_opcion: Que hace cada opcion
;   0x8552..0x8562  (16 bytes)
DATA_que_hace_cada_opcion:
	defb 0a0h,084h,0a0h,084h,0a0h,084h,0a0h,084h,019h,085h,095h,084h,095h,084h,019h,085h	; 8552  ................

; ----------------------------------------------------------------------
; DATOS lo_que_cuesta_cada_arma: Lo que cuesta cada arma
;   0x8562..0x856e  (12 bytes)
DATA_lo_que_cuesta_cada_arma:
	defb 064h,000h,02ch,001h,058h,002h,0e8h,003h,0dch,005h,0c4h,009h	; 8562  d.,.X.......

; ======================================================================
; CODIGO 0x856e..0x86c6  (344 bytes)
; ======================================================================


tienda_de_objetos:
	ld hl,086fah		;856e   ; la que atiende
	call 0c806h		;8571   ; da al VDP la orden de 15 bytes de HL
	ld hl,088b2h		;8574   ; la tendera saluda
	call 0c851h		;8577   ; escribe el texto de HL en el cuadro
	xor a			;857a
	ld (08308h),a		;857b   ; en que hoja de la lista esta
	ld a,001h		;857e
	ld (08307h),a		;8580   ; la opcion senalada
hoja_de_objetos:
	call 0c86ch		;8583   ; con acarreo si el que juega ahora lo lleva el ordenador
	call c,piensa_que_objeto		;8586
	call 0c857h		;8589   ; pasa la ventana de la derecha, columna a columna
	ld a,(08308h)		;858c   ; en que hoja de la lista esta
	ld hl,086e4h		;858f   ; las dos hojas de objetos
	call palabra_a		;8592
	ld e,050h		;8595
	ld d,010h		;8597
	call 0c854h		;8599   ; escribe el texto de HL en la columna E y la linea D
flecha_de_objetos:
	ld hl,086d5h		;859c   ; la orden que borra las flechas
	call 0c806h		;859f   ; da al VDP la orden de 15 bytes de HL
	ld a,(08307h)		;85a2   ; la opcion senalada
	dec a			;85a5
	add a,a			;85a6
	add a,a			;85a7
	add a,a			;85a8
	add a,a			;85a9
	add a,020h		;85aa
	ld (086cch),a		;85ac   ; su linea
	ld hl,086c6h		;85af   ; la orden que pinta la flecha de los objetos
	call 0c806h		;85b2   ; da al VDP la orden de 15 bytes de HL
	call 0c86ch		;85b5   ; con acarreo si el que juega ahora lo lleva el ordenador
	jp c,el_ordenador_compra_el_objeto		;85b8
que_objeto:
	call espera_un_cuadro		;85bb
	ld a,(0cf49h)		;85be   ; lo que se acaba de apretar
	bit 0,a		;85c1   ; arriba
	jr nz,objeto_anterior		;85c3
	bit 1,a		;85c5   ; bit 1: que diga que no
	jr nz,objeto_siguiente		;85c7
	bit 2,a		;85c9   ; izquierda: la opcion de antes
	jr nz,otra_hoja_de_objetos		;85cb
	bit 3,a		;85cd   ; derecha
	jr nz,otra_hoja_de_objetos		;85cf
	bit 4,a		;85d1   ; la barra
	jr nz,compra_el_objeto		;85d3
	bit 5,a		;85d5   ; SHIFT
	jr z,que_objeto		;85d7
	ld a,013h		;85d9   ; ruido de mover la flecha
	call 0c872h		;85db   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08308h)		;85de   ; en que hoja de la lista esta
	ld hl,086e8h		;85e1   ; cuantas opciones tiene cada hoja
	call byte_a		;85e4
	ld (08307h),a		;85e7   ; la opcion senalada
	jp flecha_de_objetos		;85ea
objeto_anterior:
	ld a,013h		;85ed   ; ruido de mover la flecha
	call 0c872h		;85ef   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;85f2   ; la opcion senalada
	dec a			;85f5
	jr nz,L_8601		;85f6
	ld a,(08308h)		;85f8   ; en que hoja de la lista esta
	ld hl,086e8h		;85fb   ; cuantas opciones tiene cada hoja
	call byte_a		;85fe
L_8601:
	ld (08307h),a		;8601   ; la opcion senalada
	jp flecha_de_objetos		;8604
objeto_siguiente:
	ld a,013h		;8607   ; ruido de mover la flecha
	call 0c872h		;8609   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;860c   ; la opcion senalada
	ld c,a			;860f
	ld a,(08308h)		;8610   ; en que hoja de la lista esta
	ld hl,086e8h		;8613   ; cuantas opciones tiene cada hoja
	call byte_a		;8616
	cp c			;8619
	jr nz,L_861E		;861a
	ld c,000h		;861c
L_861E:
	inc c			;861e
	ld a,c			;861f
	ld (08307h),a		;8620   ; la opcion senalada
	jp flecha_de_objetos		;8623
compra_el_objeto:
	ld a,014h		;8626   ; ruido de aceptar
	call 0c872h		;8628   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;862b   ; la opcion senalada
	ld c,a			;862e
	ld a,(08308h)		;862f   ; en que hoja de la lista esta
	or a			;8632
	jr z,L_8638		;8633
	ld a,(086e8h)		;8635   ; cuantas opciones tiene cada hoja
L_8638:
	add a,c			;8638   ; las de la segunda hoja van detras
	dec a			;8639
	ld hl,086eah		;863a   ; que hace cada opcion
	call palabra_a		;863d
	jp (hl)			;8640   ; salta ahi
otra_hoja_de_objetos:
	ld a,013h		;8641   ; ruido de mover la flecha
	call 0c872h		;8643   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08308h)		;8646   ; en que hoja de la lista esta
	xor 001h		;8649
	ld (08308h),a		;864b   ; en que hoja de la lista esta
	ld a,001h		;864e
	ld (08307h),a		;8650   ; la opcion senalada
	jp hoja_de_objetos		;8653
objeto_de_la_segunda_hoja:
	ld a,(08307h)		;8656   ; la opcion senalada
	add a,004h		;8659
	ld (0871bh),a		;865b   ; lo que se compra, de 1 en adelante
	jp L_8667		;865e
objeto_de_la_primera_hoja:
	ld a,(08307h)		;8661   ; la opcion senalada
	ld (0871bh),a		;8664   ; lo que se compra, de 1 en adelante
L_8667:
	ld hl,0d0d2h		;8667   ; siete huecos: el primero es del arma
	ld b,007h		;866a
	xor a			;866c
busca_el_hueco:
	cp (hl)			;866d
	jr z,lo_mete		;866e   ; hueco libre
	inc hl			;8670
	djnz busca_el_hueco		;8671   ; el siguiente
	call 0c80fh		;8673   ; limpia el cuadro de texto
	ld hl,08a55h		;8676   ; ya no puede llevar mas
	call 0c851h		;8679   ; escribe el texto de HL en el cuadro
	jp hoja_de_objetos		;867c
lo_mete:
	push hl			;867f   ; lo que cuesta
	ld hl,08709h		;8680   ; lo que cuesta cada objeto
	ld a,(0871bh)		;8683   ; lo que se compra, de 1 en adelante
	dec a			;8686
	call palabra_a		;8687
	ex de,hl			;868a
	ld hl,(0d0cah)		;868b   ; su dinero
	or a			;868e
	sbc hl,de		;868f
	pop de			;8691
	jr c,no_le_llega_para_el_objeto		;8692
	ld (0d0cah),hl		;8694   ; su dinero
	ld a,(0871bh)		;8697   ; el objeto, a su hueco
	dec a			;869a
	ld hl,08715h		;869b   ; que objeto es cada opcion
	call byte_a		;869e
	ld (de),a			;86a1
	call 0c80fh		;86a2   ; limpia el cuadro de texto
	ld hl,08a74h		;86a5   ; la tendera da las gracias
	call 0c851h		;86a8   ; escribe el texto de HL en el cuadro
	call pinta_los_objetos		;86ab   ; los objetos y el dinero, en el marco
	call pon_el_dinero		;86ae
	jp hoja_de_objetos		;86b1
no_le_llega_para_el_objeto:
	call 0c80fh		;86b4   ; limpia el cuadro de texto
	ld hl,08a35h		;86b7   ; «No llega el dinero»
	call 0c851h		;86ba   ; no le llega
	jp flecha_de_objetos		;86bd
sale_de_los_objetos:
	call 0c80fh		;86c0   ; limpia el cuadro de texto
	jp elige_sitio		;86c3

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha_de_86C6: La orden que pinta la flecha de
;   los objetos
;   0x86c6..0x86cc  (6 bytes)
DATA_la_orden_que_pinta_la_flecha_de_86C6:
	defb 020h,000h,0c0h,000h,048h,000h	; 86c6

; ----------------------------------------------------------------------
; DATOS su_linea_86CC: Su linea
;   0x86cc..0x86d5  (9 bytes)
DATA_su_linea_86CC:
	defb 020h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 86cc   ........

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_las_flechas_86D5: La orden que borra las flechas
;   0x86d5..0x86e4  (15 bytes)
DATA_la_orden_que_borra_las_flechas_86D5:
	defb 000h,000h,000h,000h,048h,000h,020h,000h,008h,000h,050h,000h,000h,000h,0c0h	; 86d5  ....H. ...P....

; ----------------------------------------------------------------------
; DATOS las_dos_hojas_de_objetos: Las dos hojas de objetos
;   0x86e4..0x86e8  (4 bytes)
DATA_las_dos_hojas_de_objetos:
	defb 0b1h,089h,002h,08ah	; 86e4

; ----------------------------------------------------------------------
; DATOS cuantas_opciones_tiene_cada_hoja_86E8: Cuantas opciones tiene cada
;   hoja
;   0x86e8..0x86ea  (2 bytes)
DATA_cuantas_opciones_tiene_cada_hoja_86E8:
	defb 005h,003h	; 86e8

; ----------------------------------------------------------------------
; DATOS que_hace_cada_opcion_86EA: Que hace cada opcion
;   0x86ea..0x86fa  (16 bytes)
DATA_que_hace_cada_opcion_86EA:
	defb 061h,086h,061h,086h,061h,086h,061h,086h,0c0h,086h,056h,086h,056h,086h,0c0h,086h	; 86ea  a.a.a.a...V.V...

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_de_la_tendera: La orden del dibujo de la tendera
;   0x86fa..0x8709  (15 bytes)
DATA_la_orden_del_dibujo_de_la_tendera:
	defb 000h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0d0h	; 86fa  ........8.p....

; ----------------------------------------------------------------------
; DATOS lo_que_cuesta_cada_objeto: Lo que cuesta cada objeto
;   0x8709..0x8715  (12 bytes)
DATA_lo_que_cuesta_cada_objeto:
	defb 0c8h,000h,0f4h,001h,0e8h,003h,020h,003h,0f4h,001h,0e8h,003h	; 8709  ...... .....

; ----------------------------------------------------------------------
; DATOS que_objeto_es_cada_opcion: Que objeto es cada opcion
;   0x8715..0x871b  (6 bytes)
DATA_que_objeto_es_cada_opcion:
	defb 003h,002h,001h,007h,006h,005h	; 8715

; ----------------------------------------------------------------------
; DATOS lo_que_se_compra_de_1_en: Lo que se compra, de 1 en adelante
;   0x871b..0x871c  (1 bytes)
DATA_lo_que_se_compra_de_1_en:
	defb 000h	; 871b

; ======================================================================
; CODIGO 0x871c..0x8767  (75 bytes)
; ======================================================================


carrera_de_monos:		; Tres monos trepan a un arbol; se apuesta por uno
	ld hl,08767h		;871c   ; la orden del dibujo del de los monos
	call 0c806h		;871f   ; da al VDP la orden de 15 bytes de HL
	ld hl,0879ah		;8722   ; lo que cuenta el de los monos
	call 0c851h		;8725   ; si juega
	ld a,(0cfb1h)		;8728   ; la respuesta: 0 si, 1 no
	or a			;872b
	jp nz,se_marcha		;872c
otra_carrera:
	ld a,00bh		;872f   ; la musica de los monos
	call 0c872h		;8731   ; toca lo que diga A y, si es musica, la apunta
	ld hl,0883bh		;8734   ; «probemos»
	call 0c851h		;8737   ; escribe el texto de HL en el cuadro
	ld hl,08776h		;873a   ; la orden del dibujo de los tres arboles
	call 0c806h		;873d   ; da al VDP la orden de 15 bytes de HL
	call 0c85ah		;8740   ; los tres arboles
	call corre_una_carrera		;8743   ; la carrera
	call 0c80fh		;8746   ; limpia el cuadro de texto
	ld a,009h		;8749   ; musica de la ciudad
	call 0c872h		;874b   ; toca lo que diga A y, si es musica, la apunta
	ld hl,08af8h		;874e   ; si quiere repetir
	call 0c851h		;8751   ; escribe el texto de HL en el cuadro
	ld a,(0cfb1h)		;8754   ; otra vez
	or a			;8757
	jp z,otra_carrera		;8758
se_marcha:
	ld hl,0884eh		;875b   ; «No, gracias»
	call 0c851h		;875e   ; escribe el texto de HL en el cuadro
	call 0c80fh		;8761   ; limpia el cuadro de texto
	jp elige_sitio		;8764

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_del_de_los: La orden del dibujo del de los monos
;   0x8767..0x8776  (15 bytes)
DATA_la_orden_del_dibujo_del_de_los:
	defb 070h,000h,000h,001h,0c0h,000h,008h,000h,038h,000h,070h,000h,000h,000h,0d0h	; 8767  p.......8.p....

; ----------------------------------------------------------------------
; DATOS la_orden_del_dibujo_de_los_tres: La orden del dibujo de los tres
;   arboles
;   0x8776..0x8785  (15 bytes)
DATA_la_orden_del_dibujo_de_los_tres:
	defb 070h,000h,070h,001h,090h,000h,000h,002h,070h,000h,070h,000h,000h,000h,0d0h	; 8776  p.p.....p.p....

; ======================================================================
; CODIGO 0x8785..0x879a  (21 bytes)
; ======================================================================


byte_a:
	add a,l			;8785
	ld l,a			;8786
	jr nc,L_878A		;8787
	inc h			;8789
L_878A:
	ld a,(hl)			;878a
	ret			;878b
palabra_a:
	add a,a			;878c
	jr nc,L_8790		;878d
	inc h			;878f
L_8790:
	add a,l			;8790
	ld l,a			;8791
	jr nc,L_8795		;8792
	inc h			;8794
L_8795:
	ld a,(hl)			;8795
	inc hl			;8796
	ld h,(hl)			;8797
	ld l,a			;8798
	ret			;8799

; ----------------------------------------------------------------------
; DATOS tenemos_carreras_de_monos: «Tenemos carreras de monos»
;   0x879a..0x883b  (161 bytes)
DATA_tenemos_carreras_de_monos:
	defb 0a2h,0f4h,091h,0f4h,091h,020h,092h,0f7h,08fh,09bh,092h,0a1h,020h,095h,09bh,0f9h	; 879a  ..... ...... ...
	defb 0dah,0b0h,0bdh,0e3h,0deh,020h,091h,09fh,0fdh,0e3h,0deh,020h,092h,096h,0fdh,096h	; 87aa  ..... ..... ....
	defb 0e8h,03fh,0a3h,05eh,0a2h,0e5h,091h,0e6h,020h,0f4h,0f8h,096h,0e0h,0eah,020h,096h	; 87ba  .?.^.... ..... .
	defb 0fdh,0e0h,0fdh,0a1h,020h,033h,0ebh,0deh,097h,0e9h,020h,09bh,0f9h,0e9h,093h,0e1h	; 87ca  .... 3.... .....
	defb 020h,0e4h,0deh,092h,0e2h,096h,0deh,020h,092h,0e1h,0eah,0deh,0fdh,0eah,0f4h,098h	; 87da   ...... ........
	defb 020h,097h,0e9h,0e3h,08fh,0edh,0dfh,0fdh,0efh,0e3h,0deh,020h,0e9h,0eeh,0deh,0f9h	; 87ea   .......... ....
	defb 096h,020h,091h,0e3h,0f9h,0e0h,0deh,099h,0e9h,0f3h,0e9h,09bh,0a1h,0a3h,05eh,0a2h	; 87fa  . ............^.
	defb 093h,0b0h,0fdh,020h,0e4h,0deh,093h,09dh,0f9h,096h,0e5h,087h,0a1h,0a3h,05eh,0a2h	; 880a  ... ..........^.
	defb 0eeh,0fah,0eeh,0fah,020h,0f4h,08fh,0e3h,092h,097h,0e5h,0eah,0fah,0a1h,020h,0f1h	; 881a  .... ......... .
	defb 08fh,0e1h,08ch,095h,0f3h,09ch,0fbh,092h,0e3h,0deh,08fh,09eh,0b0h,0a1h,0a3h,02ah	; 882a  ...............*
	defb 0ffh	; 883a

; ----------------------------------------------------------------------
; DATOS esta_bien_probemos: «Esta bien, probemos»
;   0x883b..0x884e  (19 bytes)
DATA_esta_bien_probemos:
	defb 0a2h,093h,0f1h,0f1h,020h,0f6h,09ch,021h,020h,0f4h,08fh,0e3h,0f0h,0f6h,093h,0a1h	; 883b  .... ..! .......
	defb 0a3h,05eh,0ffh	; 884b

; ----------------------------------------------------------------------
; DATOS no_gracias: «No, gracias»
;   0x884e..0x8881  (51 bytes)
DATA_no_gracias:
	defb 0a2h,092h,0a4h,092h,0f4h,020h,094h,0fdh,0f8h,08eh,09ch,0e3h,095h,09ah,093h,0a1h	; 884e  ..... ..........
	defb 0a3h,05eh,0a2h,09fh,093h,0e3h,0deh,09dh,096h,0b0h,03fh,020h,09ch,0deh,08ch,091h	; 885e  .^........? ....
	defb 020h,09ah,0fdh,0e4h,0deh,0efh,0e0h,097h,0e3h,098h,0e0h,0deh,09bh,092h,0f6h,0a1h	; 886e   ...............
	defb 0a3h,05eh,0ffh	; 887e

; ----------------------------------------------------------------------
; DATOS bienvenido_hay_armas_de_todo_tipo: «Bienvenido: hay armas de todo
;   tipo»
;   0x8881..0x88b2  (49 bytes)
DATA_bienvenido_hay_armas_de_todo_tipo:
	defb 0a2h,092h,0f7h,08fh,09ch,08ch,092h,0efh,09eh,0a1h,020h,0ech,0deh,097h,0e5h,0f7h	; 8881  .......... .....
	defb 020h,0e0h,0fdh,099h,0fdh,096h,0f7h,020h,0eeh,093h,0e3h,0fdh,099h,0deh,097h,0efh	; 8891   ...... ........
	defb 0e3h,0deh,040h,0e5h,0fdh,0e3h,0deh,0f3h,020h,091h,0f8h,0efh,09dh,0f6h,0a1h,0a3h	; 88a1  ..@..... .......
	defb 0ffh	; 88b1

; ----------------------------------------------------------------------
; DATOS hola_que_necesita: «Hola: que necesita?»
;   0x88b2..0x88d8  (38 bytes)
DATA_hola_que_necesita:
	defb 0a2h,0e6h,092h,0eah,095h,021h,020h,0e5h,0e6h,096h,020h,09ah,0deh,092h,0f8h,0f6h	; 88b2  .....! ... .....
	defb 093h,0e3h,0deh,09dh,096h,03fh,020h,092h,0fbh,092h,0fbh,020h,09fh,0fbh,08fh,0e3h	; 88c2  .....? .... ....
	defb 0efh,09dh,0f6h,0a1h,0a3h,0ffh	; 88d2

; ----------------------------------------------------------------------
; DATOS quien_quiera_luchar_por_la_justicia: «Quien quiera luchar por la
;   justicia»
;   0x88d8..0x88f7  (31 bytes)
DATA_quien_quiera_luchar_por_la_justicia:
	defb 0a2h,09bh,091h,09bh,091h,020h,09eh,092h,097h,0deh,0e9h,0e0h,0f2h,0e6h,020h,0e0h	; 88d8  ..... ........ .
	defb 0e0h,096h,093h,0f3h,0e9h,0eah,020h,092h,0e5h,092h,096h,03fh,0a3h,05eh,0ffh	; 88e8  ...... ....?.^.

; ----------------------------------------------------------------------
; DATOS se_han_repuesto_k_hombres: «Se han repuesto k hombres»
;   0x88f7..0x890b  (20 bytes)
DATA_se_han_repuesto_k_hombres:
	defb 0edh,092h,09ch,086h,06bh,0e6h,0fdh,020h,0eeh,09ch,0deh,08dh,093h,09ch,0efh,09ch	; 88f7  ....k.. ........
	defb 0e0h,0a1h,05eh,0ffh	; 8907

; ----------------------------------------------------------------------
; DATOS menu_de_la_ciudad: Menu de la ciudad
;   0x890b..0x8a35  (298 bytes)
DATA_menu_de_la_ciudad:
	defb 020h,020h,0f1h,0f7h,040h,040h,0ebh,0fbh,0eah,0deh,040h,040h,0ech,0deh,097h,0f4h	; 890b    ..@@....@@....
	defb 040h,040h,0e4h,0deh,093h,098h,0deh,0f4h,040h,040h,0e4h,0eah,0deh,098h,09ch,0deh	; 891b  @@......@@......
	defb 08eh,093h,040h,040h,0f1h,0f7h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0ech	; 892b  ..@@.......    .
	defb 0deh,097h,0f4h,040h,040h,09eh,092h,0f8h,08dh,093h,0e4h,093h,020h,020h,031h,030h	; 893b  ...@@.......  10
	defb 030h,040h,040h,0f4h,0f8h,020h,020h,020h,020h,020h,020h,020h,033h,030h,030h,040h	; 894b  0@@..       300@
	defb 040h,09ch,0e1h,09eh,092h,099h,0fdh,020h,020h,020h,036h,030h,030h,040h,040h,09eh	; 895b  @......   600@@.
	defb 092h,09ah,093h,0e9h,099h,0fdh,020h,031h,030h,030h,030h,040h,040h,0ech,0deh,097h	; 896b  ...... 1000@@...
	defb 0f4h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0ech,0deh,097h,0f4h,040h,040h	; 897b  ......    ....@@
	defb 092h,0e3h,0fdh,0e9h,099h,0fdh,020h,020h,031h,035h,030h,030h,040h,040h,0eeh,093h	; 898b  ......  1500@@..
	defb 0e3h,0fdh,099h,0deh,097h,020h,020h,032h,035h,030h,030h,040h,040h,0ech,0deh,097h	; 899b  .....  2500@@...
	defb 0f4h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0e4h,0deh,093h,098h,0deh,0f4h	; 89ab  ......    ......
	defb 040h,040h,09eh,097h,09ch,0fdh,0e0h,0fdh,020h,020h,020h,032h,030h,030h,040h,040h	; 89bb  @@......   200@@
	defb 097h,0deh,0fdh,09eh,0fdh,0e0h,0fdh,020h,020h,020h,035h,030h,030h,040h,040h,097h	; 89cb  .......   500@@.
	defb 0fdh,09eh,0fdh,0e0h,0fdh,020h,020h,031h,030h,030h,030h,040h,040h,09fh,0fdh,09ah	; 89db  .....  1000@@...
	defb 0deh,0e9h,09ch,08eh,020h,020h,020h,038h,030h,030h,040h,040h,0e4h,0deh,093h,098h	; 89eb  ....   800@@....
	defb 0deh,0f4h,086h,0e3h,0deh,0f9h,0ffh,020h,020h,020h,020h,0e4h,0deh,093h,098h,0deh	; 89fb  .......    .....
	defb 0f4h,040h,040h,0eah,0f4h,093h,0efh,020h,020h,020h,020h,020h,035h,030h,030h,040h	; 8a0b  .@@....     500@
	defb 040h,0f0h,08fh,09ch,08eh,020h,020h,020h,020h,031h,030h,030h,030h,040h,040h,0e4h	; 8a1b  @....    1000@@.
	defb 0deh,093h,098h,0deh,0f4h,086h,0e3h,0deh,0f9h,0ffh	; 8a2b  ..........

; ----------------------------------------------------------------------
; DATOS no_llega_el_dinero: «No llega el dinero»
;   0x8a35..0x8a42  (13 bytes)
DATA_no_llega_el_dinero:
	defb 095h,096h,0e8h,096h,0deh,020h,0e0h,0f8h,0efh,09eh,0fdh,0a1h,0ffh	; 8a35  ..... .......

; ----------------------------------------------------------------------
; DATOS no_se_ha_presentado_nadie: «No se ha presentado nadie»
;   0x8a42..0x8a55  (19 bytes)
DATA_no_se_ha_presentado_nadie:
	defb 0ebh,0e4h,0f8h,0f3h,020h,09ch,096h,0deh,0fdh,09ch,0e3h,09ah,0e5h,096h,08fh,0e0h	; 8a42  .... ...........
	defb 0a1h,05eh,0ffh	; 8a52

; ----------------------------------------------------------------------
; DATOS no_puede_llevar_mas: «No puede llevar mas»
;   0x8a55..0x8a6a  (21 bytes)
DATA_no_puede_llevar_mas:
	defb 095h,0e6h,092h,09bh,0fdh,020h,09ah,0fah,092h,09ch,0deh,08eh,093h,020h,0f3h,0e3h	; 8a55  ..... ....... ..
	defb 0e5h,092h,0f6h,0a1h,0ffh	; 8a65

; ----------------------------------------------------------------------
; DATOS vuelva_pronto: «Vuelva pronto»
;   0x8a6a..0x8a74  (10 bytes)
DATA_vuelva_pronto:
	defb 0a2h,0efh,092h,0e4h,0deh,091h,0f8h,088h,0a3h,0ffh	; 8a6a  ..........

; ----------------------------------------------------------------------
; DATOS gracias: «Gracias»
;   0x8a74..0x8a7d  (9 bytes)
DATA_gracias:
	defb 0a2h,091h,0f8h,096h,0deh,0e4h,093h,0a3h,0ffh	; 8a74  .........

; ----------------------------------------------------------------------
; DATOS se_han_apuntado_k_los_contratas: «Se han apuntado k: los contratas?»
;   0x8a7d..0x8ad2  (85 bytes)
DATA_se_han_apuntado_k_los_contratas:
	defb 09ch,096h,0deh,0fdh,0e9h,020h,0fch,096h,0f3h,0e9h,0e0h,0e1h,096h,0deh,06bh,0e6h	; 8a7d  ..... ........k.
	defb 0fdh,020h,091h,0e2h,0efh,08fh,0e3h,097h,0efh,09ch,0e0h,0a1h,040h,0f4h,0e4h,092h	; 8a8d  . ..........@...
	defb 0efh,09dh,096h,03fh,02ah,0ffh,09ch,0fbh,09bh,0deh,0f9h,096h,0deh,020h,096h,0e1h	; 8a9d  ...?*........ ..
	defb 0efh,09ch,0e0h,021h,0ffh,0f0h,0e4h,0deh,0f8h,09bh,0deh,0f9h,096h,0deh,020h,096h	; 8aad  ...!.......... .
	defb 0e1h,0efh,09ch,0e0h,021h,0ffh,097h,092h,0fbh,09bh,0f9h,096h,0deh,020h,096h,0e1h	; 8abd  ....!........ ..
	defb 0efh,09ch,0e0h,021h,0ffh	; 8acd

; ----------------------------------------------------------------------
; DATOS los_nombres_de_los_tres_monos: Los nombres de los tres monos
;   0x8ad2..0x8ae1  (15 bytes)
DATA_los_nombres_de_los_tres_monos:
	defb 020h,020h,09ch,0fbh,020h,020h,0f0h,0e4h,0deh,0f8h,020h,097h,092h,0fbh,0ffh	; 8ad2    ..  .... ....

; ----------------------------------------------------------------------
; DATOS cuanto_apuestas: «Cuanto apuestas?»
;   0x8ae1..0x8aeb  (10 bytes)
DATA_cuanto_apuestas:
	defb 092h,098h,0f7h,096h,099h,0efh,09dh,096h,03fh,0ffh	; 8ae1  ........?.

; ----------------------------------------------------------------------
; DATOS fallaste: «Fallaste»
;   0x8aeb..0x8af8  (13 bytes)
DATA_fallaste:
	defb 0eah,09dh,0deh,0fah,040h,020h,020h,0efh,09ch,0e0h,0a1h,05eh,0ffh	; 8aeb  ....@  ....^.

; ----------------------------------------------------------------------
; DATOS otra_vez: «Otra vez?»
;   0x8af8..0x8b0a  (18 bytes)
DATA_otra_vez:
	defb 0a2h,0e6h,092h,0e1h,08ch,0fdh,020h,0efh,0e0h,0deh,0f4h,0f9h,096h,092h,03fh,0a3h	; 8af8  ...... .......?.
	defb 02ah,0ffh	; 8b08

; ----------------------------------------------------------------------
; DATOS con_la_que_lleva_le_basta: «Con la que lleva le basta»
;   0x8b0a..0x8b2c  (34 bytes)
DATA_con_la_que_lleva_le_basta:
	defb 0a2h,092h,0efh,0e9h,0efh,0efh,0e3h,0deh,020h,09ch,0deh,08dh,093h,0ech,0deh,0fdh	; 8b0a  ........ .......
	defb 0e3h,0deh,09dh,0f6h,0a1h,0a3h,0ffh,02ah,088h,08bh,011h,008h,0b0h,0c3h,052h,08bh	; 8b1a  .......*......R.
	defb 026h,000h	; 8b2a

; ======================================================================
; CODIGO 0x8b2c..0x8b82  (86 bytes)
; ======================================================================


numero:		; HL en cinco letras
	ld bc,08b86h		;8b2c   ; la ultima cifra
	exx			;8b2f
	ld b,005h		;8b30
L_8B32:
	exx			;8b32
	ld de,0000ah		;8b33
	call 0c845h		;8b36   ; HL entre DE: cociente en HL, resto en DE
	ld a,e			;8b39   ; la cifra
	add a,030h		;8b3a
	ld (bc),a			;8b3c
	dec bc			;8b3d
	exx			;8b3e
	djnz L_8B32		;8b3f
	exx			;8b41
	ld hl,08b82h		;8b42   ; las cinco cifras
	ld bc,00400h		;8b45   ; los ceros de delante
L_8B48:
	ld a,(hl)			;8b48   ; los ceros de delante
	cp 030h		;8b49
	ret nz			;8b4b
	ld (hl),020h		;8b4c   ; en blanco
	inc hl			;8b4e
	djnz L_8B48		;8b4f
	ret			;8b51   ; ya solo quedan cifras de verdad
pon_cuatro_cifras:
	call numero_y_sigue		;8b52
	ld hl,08b83h		;8b55   ; las cuatro ultimas cifras
	jp 0c854h		;8b58   ; escribe el texto de HL en la columna E y la linea D
pon_tres_cifras:
	ld h,000h		;8b5b
	call numero_y_sigue		;8b5d
	ld hl,08b84h		;8b60   ; las tres ultimas cifras
	jp 0c854h		;8b63   ; escribe el texto de HL en la columna E y la linea D
pon_dos_cifras:
	ld h,000h		;8b66
	call numero_y_sigue		;8b68
	ld hl,08b85h		;8b6b   ; las dos ultimas cifras
	jp 0c854h		;8b6e   ; escribe el texto de HL en la columna E y la linea D
pon_una_cifra:
	ld h,000h		;8b71
	call numero_y_sigue		;8b73
	ld hl,08b86h		;8b76   ; la ultima cifra
	jp 0c854h		;8b79   ; escribe el texto de HL en la columna E y la linea D
numero_y_sigue:
	push de			;8b7c
	call numero		;8b7d   ; HL en cinco letras
	pop de			;8b80
	ret			;8b81

; ----------------------------------------------------------------------
; DATOS las_cinco_cifras: Las cinco cifras
;   0x8b82..0x8b83  (1 bytes)
DATA_las_cinco_cifras:
	defb 000h	; 8b82

; ----------------------------------------------------------------------
; DATOS las_cuatro_ultimas_cifras: Las cuatro ultimas cifras
;   0x8b83..0x8b84  (1 bytes)
DATA_las_cuatro_ultimas_cifras:
	defb 000h	; 8b83

; ----------------------------------------------------------------------
; DATOS las_tres_ultimas_cifras: Las tres ultimas cifras
;   0x8b84..0x8b85  (1 bytes)
DATA_las_tres_ultimas_cifras:
	defb 000h	; 8b84

; ----------------------------------------------------------------------
; DATOS las_dos_ultimas_cifras: Las dos ultimas cifras
;   0x8b85..0x8b86  (1 bytes)
DATA_las_dos_ultimas_cifras:
	defb 000h	; 8b85

; ----------------------------------------------------------------------
; DATOS la_ultima_cifra: La ultima cifra
;   0x8b86..0x8b8a  (4 bytes)
DATA_la_ultima_cifra:
	defb 000h,0ffh,000h,000h	; 8b86

; ======================================================================
; CODIGO 0x8b8a..0x8c6c  (226 bytes)
; ======================================================================


pinta_su_ficha:		; Como en la partida. Aqui no la llama nadie
	ld de,0d0c0h		;8b8a   ; la ficha del que juega: su turno, de 1 a 4
	ld bc,00030h		;8b8d
	ldir		;8b90   ; la columna de cada cosa del marco
	ld bc,(0d0c1h)		;8b92   ; que heroe es
	xor a			;8b96
	call pinta_la_cara		;8b97
	ld a,(0d0c0h)		;8b9a   ; la ficha del que juega: su turno, de 1 a 4
	call pinta_su_nombre		;8b9d
	call pon_los_hombres_abajo		;8ba0
	call pon_los_hombres		;8ba3
	call pon_los_mp		;8ba6
	call pon_el_dinero		;8ba9
	call pon_el_ataque		;8bac
	jp pinta_los_objetos		;8baf
pinta_su_nombre:
	ld l,038h		;8bb2
	ld a,(0d0c1h)		;8bb4   ; que heroe es
	call 0c84bh		;8bb7   ; A por L, en DE
	ld a,e			;8bba
	add a,010h		;8bbb
	ld (08c8ch),a		;8bbd   ; su linea
	ld hl,08c8ah		;8bc0   ; la orden que pinta el nombre
	jp 0c806h		;8bc3   ; da al VDP la orden de 15 bytes de HL
pon_los_hombres_abajo:
	ld l,030h		;8bc6
	ld a,(0d0c0h)		;8bc8   ; la ficha del que juega: su turno, de 1 a 4
	dec a			;8bcb
	call 0c84bh		;8bcc   ; A por L, en DE
	ld a,e			;8bcf
	add a,050h		;8bd0
	ld e,a			;8bd2
	ld d,0b0h		;8bd3
	ld hl,(0d0dch)		;8bd5   ; los hombres que puede llevar
	jp pon_tres_cifras		;8bd8
pon_los_hombres:
	ld hl,(0d0c2h)		;8bdb   ; sus hombres
	ld de,05828h		;8bde
	jp pon_tres_cifras		;8be1
pon_los_mp:
	ld hl,(0d0c3h)		;8be4   ; sus MP
	ld de,06028h		;8be7
	jp pon_tres_cifras		;8bea
pon_el_dinero:
	ld hl,(0d0cah)		;8bed   ; su dinero
	ld de,06820h		;8bf0
	jp pon_cuatro_cifras		;8bf3
pon_el_ataque:
	ld hl,(0d0deh)		;8bf6   ; los dados de su ataque
	ld de,07020h		;8bf9
	call pon_una_cifra		;8bfc
	ld hl,(0d0dfh)		;8bff   ; los puntos fijos de su ataque
	ld de,07038h		;8c02
	call pon_una_cifra		;8c05
	ld hl,(0d0c5h)		;8c08   ; su DF
	ld de,07820h		;8c0b
	jp pon_dos_cifras		;8c0e
pinta_la_cara:
	ld l,038h		;8c11
	call 0c84bh		;8c13   ; A por L, en DE
	ld a,e			;8c16
	ld (08c7bh),a		;8c17   ; la orden que pinta la cara
	ld a,c			;8c1a
	ld l,038h		;8c1b
	call 0c84bh		;8c1d   ; 56 puntos cada uno
	ld a,e			;8c20
	ld (08c7dh),a		;8c21   ; el gesto
	ld hl,08c7bh		;8c24   ; la orden que pinta la cara
	jp 0c806h		;8c27   ; da al VDP la orden de 15 bytes de HL
pinta_los_objetos:
	ld a,008h		;8c2a
	ld (08c70h),a		;8c2c   ; su columna
	ld a,088h		;8c2f
	ld (08c72h),a		;8c31   ; su linea
	ld iy,0d0d1h		;8c34   ; del primero, el arma
	ld b,008h		;8c38
	ld c,004h		;8c3a
L_8C3C:
	push bc			;8c3c
	ld a,(iy+000h)		;8c3d
	rlca			;8c40   ; por ocho: su columna en la lamina
	rlca			;8c41
	rlca			;8c42   ; el dibujo mide 8 puntos
	ld (08c6ch),a		;8c43   ; la orden que pinta un objeto
	ld hl,08c6ch		;8c46   ; la orden que pinta un objeto
	call 0c806h		;8c49   ; da al VDP la orden de 15 bytes de HL
	inc iy		;8c4c
	pop bc			;8c4e
	dec c			;8c4f
	jr z,segunda_fila		;8c50
	ld a,(08c70h)		;8c52   ; su columna
	add a,010h		;8c55
	ld (08c70h),a		;8c57   ; su columna
	djnz L_8C3C		;8c5a
	ret			;8c5c
segunda_fila:
	ld c,004h		;8c5d
	ld a,008h		;8c5f
	ld (08c70h),a		;8c61   ; su columna
	ld a,098h		;8c64
	ld (08c72h),a		;8c66   ; su linea
	djnz L_8C3C		;8c69
	ret			;8c6b

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_objeto: La orden que pinta un objeto
;   0x8c6c..0x8c70  (4 bytes)
DATA_la_orden_que_pinta_un_objeto:
	defb 000h,000h,0f0h,000h	; 8c6c

; ----------------------------------------------------------------------
; DATOS su_columna: Su columna
;   0x8c70..0x8c72  (2 bytes)
DATA_su_columna:
	defb 000h,000h	; 8c70

; ----------------------------------------------------------------------
; DATOS su_linea_8C72: Su linea
;   0x8c72..0x8c7b  (9 bytes)
DATA_su_linea_8C72:
	defb 000h,000h,008h,000h,008h,000h,000h,000h,0d0h	; 8c72  .........

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_cara: La orden que pinta la cara
;   0x8c7b..0x8c7d  (2 bytes)
DATA_la_orden_que_pinta_la_cara:
	defb 000h,000h	; 8c7b

; ----------------------------------------------------------------------
; DATOS el_gesto: El gesto
;   0x8c7d..0x8c8a  (13 bytes)
DATA_el_gesto:
	defb 000h,003h,008h,000h,008h,000h,038h,000h,038h,000h,000h,000h,0d0h	; 8c7d  ......8.8....

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_el_nombre: La orden que pinta el nombre
;   0x8c8a..0x8c8c  (2 bytes)
DATA_la_orden_que_pinta_el_nombre:
	defb 0e0h,000h	; 8c8a

; ----------------------------------------------------------------------
; DATOS su_linea_8C8C: Su linea
;   0x8c8c..0x8c99  (13 bytes)
DATA_su_linea_8C8C:
	defb 000h,003h,008h,000h,040h,000h,020h,000h,010h,000h,000h,000h,0d0h	; 8c8c  ....@. ......

; ======================================================================
; CODIGO 0x8c99..0x8e95  (508 bytes)
; ======================================================================


corre_una_carrera:
	ld hl,0908bh		;8c99   ; las fichas de los tres, como al principio
	ld de,0906ah		;8c9c   ; las fichas de los tres monos
	ld bc,00021h		;8c9f
	ldir		;8ca2   ; 33 bytes
	call 0c80fh		;8ca4   ; limpia el cuadro de texto
	ld hl,08ad2h		;8ca7   ; los nombres de los tres, abajo
	call 0c851h		;8caa   ; escribe el texto de HL en el cuadro
	ld a,0c0h		;8cad   ; lo torpe que es cada uno: de 64 a 255
	call azar_hasta		;8caf
	add a,040h		;8cb2
	ld (09074h),a		;8cb4   ; lo torpe que es el primero
	ld l,a			;8cb7
	ld h,000h		;8cb8
	ld a,0c0h		;8cba
	call azar_hasta		;8cbc
	add a,040h		;8cbf
	ld (0907fh),a		;8cc1   ; lo torpe que es el segundo
	ld e,a			;8cc4
	ld d,000h		;8cc5
	add hl,de			;8cc7
	ld a,0c0h		;8cc8
	call azar_hasta		;8cca
	add a,040h		;8ccd
	ld (0908ah),a		;8ccf   ; lo torpe que es el tercero
	ld e,a			;8cd2
	add hl,de			;8cd3
	ld (08ee9h),hl		;8cd4   ; la suma de lo torpes que son los tres
	ld ix,0906ah		;8cd7   ; las fichas de los tres monos
	call pinta_un_mono		;8cdb   ; la suma de los tres
	call pon_lo_que_paga		;8cde   ; se paga diez veces la parte que le toca de la torpeza de los tres
	ld ix,09075h		;8ce1   ; la ficha del segundo
	call pinta_un_mono		;8ce5
	call pon_lo_que_paga		;8ce8   ; se paga diez veces la parte que le toca de la torpeza de los tres
	ld ix,09080h		;8ceb   ; la ficha del tercero
	call pinta_un_mono		;8cef
	call pon_lo_que_paga		;8cf2   ; se paga diez veces la parte que le toca de la torpeza de los tres
apuesta:
	call pide_la_apuesta		;8cf5   ; por cual y cuanto
L_8CF8:
	ld ix,0906ah		;8cf8   ; los tres monos, por turno
	ld b,003h		;8cfc
mueve_a_un_mono:
	push bc			;8cfe
	call espera_un_cuadro		;8cff   ; un cuadro
	ld a,(ix+001h)		;8d02   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	cp 002h		;8d05   ; 2: resbala
	jr z,cae_un_poco		;8d07
	ld a,(ix+004h)		;8d09   ; 63 (hex.): el suelo
	cp 063h		;8d0c
	jr nc,trepa		;8d0e
	call azar_largo		;8d10   ; un numero al azar, de 0 a 65535
	ld e,(ix+00ah)		;8d13   ; lo torpe que es
	ld d,000h		;8d16   ; el doble de su numero
	sla e		;8d18
	rl d		;8d1a
	sbc hl,de		;8d1c   ; si sale menor, resbala: cuanto mas alto su numero, mas resbala
	jr c,resbala		;8d1e
trepa:
	ld a,(ix+003h)		;8d20   ; la linea, la fraccion
	ld h,(ix+004h)		;8d23   ; la linea
	ld (ix+005h),h		;8d26   ; la linea de antes
	ld l,(ix+006h)		;8d29   ; lo que sube, con su fraccion
	sub l			;8d2c
	ld l,a			;8d2d
	jr nc,sube_un_poco		;8d2e
	dec h			;8d30
	ld a,(ix+001h)		;8d31   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	xor 001h		;8d34   ; cambia de mano
	ld (ix+001h),a		;8d36   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
sube_un_poco:
	ld (ix+003h),l		;8d39   ; la linea, la fraccion
	ld (ix+004h),h		;8d3c   ; la linea
	dec (ix+007h)		;8d3f   ; cuadros hasta el cambio
	jr nz,sigue_el_mono		;8d42
	ld a,040h		;8d44   ; al azar, cambia de paso
	call azar_hasta		;8d46
	add a,028h		;8d49   ; de 40 a 103
	ld (ix+006h),a		;8d4b   ; lo que trepa en cada cuadro
	ld a,03ch		;8d4e
	call azar_hasta		;8d50
	add a,03ch		;8d53
	ld (ix+007h),a		;8d55   ; de 60 a 119 cuadros
sigue_el_mono:
	call pinta_un_mono		;8d58
	pop bc			;8d5b
	ld a,(ix+004h)		;8d5c   ; la linea
	cp 00dh		;8d5f   ; 0D: la copa
	jr z,ha_llegado		;8d61
	ld de,0000bh		;8d63   ; el siguiente
	add ix,de		;8d66   ; la ficha siguiente
	djnz mueve_a_un_mono		;8d68
otra_vuelta:
	jp L_8CF8		;8d6a
un_ret:		; Nadie llega
	ret			;8d6d
resbala:
	ld a,010h		;8d6e   ; ruido de resbalar
	call 0c872h		;8d70   ; toca lo que diga A y, si es musica, la apunta
	ld (ix+001h),002h		;8d73   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	ld a,008h		;8d77   ; de 4 a 11 cuadros
	call azar_hasta		;8d79
	add a,004h		;8d7c
	ld (ix+007h),a		;8d7e   ; cuadros hasta el cambio
cae_un_poco:
	dec (ix+007h)		;8d81   ; cuadros hasta el cambio
	jr nz,baja_dos		;8d84
	ld (ix+001h),000h		;8d86   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	ld (ix+007h),001h		;8d8a   ; cuadros hasta el cambio
baja_dos:
	ld a,(ix+004h)		;8d8e   ; la linea
	add a,002h		;8d91   ; dos lineas
	cp 063h		;8d93
	jr c,donde_queda		;8d95
	ld (ix+001h),000h		;8d97   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
donde_queda:
	ld (ix+004h),a		;8d9b   ; a donde baja
	jp sigue_el_mono		;8d9e
ha_llegado:
	ld a,b			;8da1
	sub 003h		;8da2   ; cual de los tres
	neg		;8da4
	ld (090ach),a		;8da6   ; cual ha ganado
	ld hl,08ea7h		;8da9   ; quien ha ganado
	call palabra_a		;8dac
	ld de,09850h		;8daf   ; quien ha ganado
	call 0c854h		;8db2   ; escribe el texto de HL en la columna E y la linea D
	ld a,00fh		;8db5   ; musica de la llegada
	call 0c872h		;8db7   ; toca lo que diga A y, si es musica, la apunta
	ld a,003h		;8dba
	ld (ix+001h),a		;8dbc   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	ld b,008h		;8dbf
celebra:
	push bc			;8dc1
	call pinta_un_mono		;8dc2
	ld b,00ah		;8dc5   ; diez cuadros cada postura
L_8DC7:
	push bc			;8dc7
	call espera_un_cuadro		;8dc8
	pop bc			;8dcb
	djnz L_8DC7		;8dcc
	ld a,(ix+001h)		;8dce   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	inc a			;8dd1   ; las posturas de 3 a 6
	cp 007h		;8dd2
	jr c,L_8DD8		;8dd4
	ld a,003h		;8dd6
L_8DD8:
	ld (ix+001h),a		;8dd8   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	pop bc			;8ddb
	djnz celebra		;8ddc
	ld a,010h		;8dde   ; ruido de resbalar
	call 0c872h		;8de0   ; toca lo que diga A y, si es musica, la apunta
	ld b,032h		;8de3
caen_los_otros:
	push bc			;8de5
	ld ix,0906ah		;8de6   ; las fichas de los tres monos
	ld b,003h		;8dea
L_8DEC:
	push bc			;8dec
	call espera_un_cuadro		;8ded
	ld a,(ix+001h)		;8df0   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	cp 003h		;8df3   ; el que gana se queda arriba
	jr nc,L_8E07		;8df5
	ld a,(ix+004h)		;8df7   ; la linea
	cp 063h		;8dfa
	jr nc,L_8E00		;8dfc
	add a,002h		;8dfe   ; dos lineas
L_8E00:
	ld (ix+004h),a		;8e00   ; la linea
	ld (ix+001h),002h		;8e03   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
L_8E07:
	call pinta_un_mono		;8e07   ; el dibujo nuevo
	pop bc			;8e0a
	ld de,0000bh		;8e0b
	add ix,de		;8e0e
	djnz L_8DEC		;8e10
	pop bc			;8e12
	djnz caen_los_otros		;8e13
mira_la_apuesta:
	ld a,(090ach)		;8e15   ; cual ha ganado
	ld c,a			;8e18
	ld a,(0901fh)		;8e19   ; por cual se apuesta
	dec a			;8e1c   ; por el que aposto
	cp c			;8e1d
	jr nz,ha_perdido		;8e1e
	add a,a			;8e20   ; once bytes cada ficha
	ld e,a			;8e21
	add a,a			;8e22
	add a,a			;8e23
	add a,e			;8e24
	add a,c			;8e25
	ld e,a			;8e26
	ld d,000h		;8e27
	ld ix,0906ah		;8e29   ; las fichas de los tres monos
	add ix,de		;8e2d
	ld hl,(09020h)		;8e2f   ; cuanto se apuesta
	ld de,080d0h		;8e32   ; lo que habia apostado
	call pon_cuatro_cifras		;8e35
	call pon_lo_que_paga		;8e38   ; se paga diez veces la parte que le toca de la torpeza de los tres
	ld hl,08eedh		;8e3b   ; el premio, en letras: n.n
	ld de,088d8h		;8e3e
	call 0c854h		;8e41   ; escribe el texto de HL en la columna E y la linea D
	ld hl,08e95h		;8e44   ; la orden que limpia el cartel del premio
	call 0c806h		;8e47   ; da al VDP la orden de 15 bytes de HL
	ld hl,(09020h)		;8e4a   ; cuanto se apuesta
	ld a,(ix+008h)		;8e4d   ; la parte que le tocaba
	call multiplica_por_un_byte		;8e50   ; HL por A, y se queda con lo de encima
	add a,a			;8e53   ; por diez
	adc hl,hl		;8e54
	ld c,a			;8e56
	ld e,l			;8e57
	ld d,h			;8e58
	add a,a			;8e59
	adc hl,hl		;8e5a
	add a,a			;8e5c
	adc hl,hl		;8e5d
	add a,c			;8e5f
	adc hl,de		;8e60
	push hl			;8e62
	ld de,098d0h		;8e63
	call pon_cuatro_cifras		;8e66   ; lo que gana
	ld hl,08ea4h		;8e69   ; «^»: espera una tecla
	ld de,088c8h		;8e6c
	call 0c854h		;8e6f   ; escribe el texto de HL en la columna E y la linea D
	pop de			;8e72   ; se suma al dinero
	ld hl,(0d0cah)		;8e73   ; su dinero
	add hl,de			;8e76
	ld de,02710h		;8e77   ; no mas de 9999
	push hl			;8e7a
	or a			;8e7b
	sbc hl,de		;8e7c
	pop hl			;8e7e
	jr c,L_8E84		;8e7f
	ld hl,0270fh		;8e81
L_8E84:
	ld (0d0cah),hl		;8e84   ; su dinero
	call pon_el_dinero		;8e87
	ret			;8e8a
ha_perdido:
	ld hl,08aebh		;8e8b   ; «Fallaste»
	ld de,088c8h		;8e8e
	call 0c854h		;8e91   ; escribe el texto de HL en la columna E y la linea D
	ret			;8e94

; ----------------------------------------------------------------------
; DATOS la_orden_que_limpia_el_cartel_del: La orden que limpia el cartel del
;   premio
;   0x8e95..0x8ea4  (15 bytes)
DATA_la_orden_que_limpia_el_cartel_del:
	defb 000h,000h,000h,000h,0c8h,000h,094h,000h,028h,000h,000h,000h,00fh,000h,070h	; 8e95  ........(.....p

; ----------------------------------------------------------------------
; DATOS espera_una_tecla: «^»: espera una tecla
;   0x8ea4..0x8ea7  (3 bytes)
DATA_espera_una_tecla:
	defb 058h,05eh,0ffh	; 8ea4

; ----------------------------------------------------------------------
; DATOS quien_ha_ganado: Quien ha ganado
;   0x8ea7..0x8ead  (6 bytes)
DATA_quien_ha_ganado:
	defb 0a3h,08ah,0b2h,08ah,0c3h,08ah	; 8ea7

; ======================================================================
; CODIGO 0x8ead..0x8ee9  (60 bytes)
; ======================================================================


pon_lo_que_paga:		; Se paga diez veces la parte que le toca de la torpeza de los tres: el mas torpe, el que mas
	ld l,(ix+00ah)		;8ead   ; lo torpe que es
	ld h,000h		;8eb0
	ld de,(08ee9h)		;8eb2   ; la suma de lo torpes que son los tres
	call divide_con_decimales		;8eb6   ; HL entre DE
	ld (ix+008h),a		;8eb9   ; lo suyo, entre la suma de los tres
	ld iy,08eebh		;8ebc   ; el premio, en decimal
	call a_decimal		;8ec0   ; suma, por cada bit, lo que vale
	ld a,(08eebh)		;8ec3   ; en decimal
	ld c,a			;8ec6
	and 00fh		;8ec7
	add a,030h		;8ec9
	ld (08eefh),a		;8ecb   ; la segunda cifra
	ld a,c			;8ece
	rrca			;8ecf
	rrca			;8ed0
	rrca			;8ed1
	rrca			;8ed2
	and 00fh		;8ed3
	add a,030h		;8ed5
	ld (08eedh),a		;8ed7   ; el premio, en letras: n.n
	ld hl,08eedh		;8eda   ; el premio, en letras: n.n
	ld a,(ix+002h)		;8edd   ; la columna
	sub 008h		;8ee0
	ld e,a			;8ee2
	ld d,088h		;8ee3
	call 0c854h		;8ee5   ; escribe el texto de HL en la columna E y la linea D
	ret			;8ee8

; ----------------------------------------------------------------------
; DATOS la_suma_de_lo_torpes_que_son: La suma de lo torpes que son los tres
;   0x8ee9..0x8eeb  (2 bytes)
DATA_la_suma_de_lo_torpes_que_son:
	defb 000h,000h	; 8ee9

; ----------------------------------------------------------------------
; DATOS el_premio_en_decimal: El premio, en decimal
;   0x8eeb..0x8eed  (2 bytes)
DATA_el_premio_en_decimal:
	defb 000h,000h	; 8eeb

; ----------------------------------------------------------------------
; DATOS el_premio_en_letras_n_n: El premio, en letras: n.n
;   0x8eed..0x8eef  (2 bytes)
DATA_el_premio_en_letras_n_n:
	defb 000h,02eh	; 8eed

; ----------------------------------------------------------------------
; DATOS la_segunda_cifra: La segunda cifra
;   0x8eef..0x8ef1  (2 bytes)
DATA_la_segunda_cifra:
	defb 000h,0ffh	; 8eef

; ======================================================================
; CODIGO 0x8ef1..0x8fad  (188 bytes)
; ======================================================================


pide_la_apuesta:
	ld a,001h		;8ef1
	ld (08307h),a		;8ef3   ; la opcion senalada
	ld a,050h		;8ef6
	ld (09014h),a		;8ef8   ; su columna
por_cual:
	ld a,0c0h		;8efb
	ld (0901eh),a		;8efd   ; si se pinta o se borra
	ld hl,09010h		;8f00   ; la orden que pinta la flecha de la apuesta
	call 0c806h		;8f03   ; da al VDP la orden de 15 bytes de HL
	ld a,(08307h)		;8f06   ; la opcion senalada
	add a,a			;8f09
	add a,a			;8f0a
	add a,a			;8f0b
	add a,a			;8f0c
	add a,a			;8f0d
	add a,030h		;8f0e
	ld (09014h),a		;8f10   ; su columna
	ld a,0d0h		;8f13
	ld (0901eh),a		;8f15   ; si se pinta o se borra
	ld hl,09010h		;8f18   ; la orden que pinta la flecha de la apuesta
	call 0c806h		;8f1b   ; da al VDP la orden de 15 bytes de HL
espera_por_cual:
	call espera_un_cuadro		;8f1e
	ld a,(0cf49h)		;8f21   ; lo que se acaba de apretar
	bit 2,a		;8f24   ; izquierda
	jr nz,el_de_antes		;8f26
	bit 3,a		;8f28   ; derecha
	jr nz,el_siguiente		;8f2a
	bit 4,a		;8f2c   ; la barra
	jr nz,cuanto		;8f2e
	bit 5,a		;8f30   ; SHIFT: no juega
	jr z,espera_por_cual		;8f32
	ld a,015h		;8f34   ; ruido de no
	call 0c872h		;8f36   ; toca lo que diga A y, si es musica, la apunta
	pop hl			;8f39
	ret			;8f3a
el_de_antes:
	ld a,013h		;8f3b   ; ruido de mover la flecha
	call 0c872h		;8f3d   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;8f40   ; la opcion senalada
	dec a			;8f43
	jr nz,L_8F48		;8f44
	ld a,003h		;8f46
L_8F48:
	ld (08307h),a		;8f48   ; la opcion senalada
	jp por_cual		;8f4b
el_siguiente:
	ld a,013h		;8f4e   ; ruido de mover la flecha
	call 0c872h		;8f50   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;8f53   ; la opcion senalada
	cp 003h		;8f56
	jr nz,L_8F5B		;8f58
	xor a			;8f5a
L_8F5B:
	inc a			;8f5b
	ld (08307h),a		;8f5c   ; la opcion senalada
	jp por_cual		;8f5f
cuanto:
	ld a,014h		;8f62   ; ruido de aceptar
	call 0c872h		;8f64   ; toca lo que diga A y, si es musica, la apunta
	ld a,(08307h)		;8f67   ; la opcion senalada
	ld (0901fh),a		;8f6a   ; por cual se apuesta
	ld hl,08ae1h		;8f6d   ; «Cuanto apuestas?»
	ld de,09050h		;8f70
	call 0c854h		;8f73   ; escribe el texto de HL en la columna E y la linea D
	ld hl,00064h		;8f76   ; empieza en cien
	ld (09020h),hl		;8f79   ; cuanto se apuesta
ensena_cuanto:
	ld hl,(09020h)		;8f7c   ; cuanto se apuesta
	ld e,098h		;8f7f
	ld d,090h		;8f81
	call pon_cuatro_cifras		;8f83
espera_cuanto:
	call espera_un_cuadro		;8f86
	ld a,(0cf49h)		;8f89   ; lo que se acaba de apretar
	bit 0,a		;8f8c   ; arriba
	jr nz,$+46		;8f8e
	bit 1,a		;8f90   ; bit 1: que diga que no
	jr nz,$+66		;8f92
	bit 4,a		;8f94   ; la barra
	jr nz,$+89		;8f96
	bit 5,a		;8f98   ; SHIFT
	jr z,espera_cuanto		;8f9a
	ld a,015h		;8f9c   ; lo deja
	call 0c872h		;8f9e   ; toca lo que diga A y, si es musica, la apunta
	ld hl,08fadh		;8fa1   ; catorce blancos
	ld de,09050h		;8fa4
	call 0c854h		;8fa7   ; escribe el texto de HL en la columna E y la linea D
	jp por_cual		;8faa

; ----------------------------------------------------------------------
; DATOS catorce_blancos: Catorce blancos
;   0x8fad..0x8fbc  (15 bytes)
DATA_catorce_blancos:
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,0ffh	; 8fad                .

; ======================================================================
; CODIGO 0x8fbc..0x9010  (84 bytes)
; ======================================================================


cien_mas:
	ld de,(09020h)		;8fbc   ; cuanto se apuesta
	ld hl,003e8h		;8fc0   ; despues de mil, cien
	or a			;8fc3
	sbc hl,de		;8fc4
	jr nz,L_8FCB		;8fc6
	ld de,00000h		;8fc8
L_8FCB:
	ld hl,00064h		;8fcb
	add hl,de			;8fce
	ld (09020h),hl		;8fcf   ; cuanto se apuesta
	jr $-86		;8fd2
cien_menos:
	ld de,(09020h)		;8fd4   ; cuanto se apuesta
	ld hl,00064h		;8fd8
	or a			;8fdb
	sbc hl,de		;8fdc
	jr nz,L_8FE3		;8fde
	ld de,0044ch		;8fe0   ; antes de cien, mil
L_8FE3:
	ld hl,00064h		;8fe3
	ex de,hl			;8fe6
	or a			;8fe7
	sbc hl,de		;8fe8
	ld (09020h),hl		;8fea   ; cuanto se apuesta
	jr $-113		;8fed
paga_la_apuesta:
	ld hl,(09020h)		;8fef   ; cuanto se apuesta
	ld de,(0d0cah)		;8ff2   ; su dinero
	ex de,hl			;8ff6
	or a			;8ff7
	sbc hl,de		;8ff8
	jr c,no_le_llega		;8ffa
	ld (0d0cah),hl		;8ffc   ; su dinero
	call pon_el_dinero		;8fff
	ld a,014h		;9002   ; ruido de aceptar
	call 0c872h		;9004   ; toca lo que diga A y, si es musica, la apunta
	ret			;9007
no_le_llega:
	ld a,015h		;9008   ; ruido de no
	call 0c872h		;900a   ; toca lo que diga A y, si es musica, la apunta
	jp ensena_cuanto		;900d

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_la_flecha_de_9010: La orden que pinta la flecha de
;   la apuesta
;   0x9010..0x9014  (4 bytes)
DATA_la_orden_que_pinta_la_flecha_de_9010:
	defb 020h,000h,0c0h,000h	; 9010

; ----------------------------------------------------------------------
; DATOS su_columna_9014: Su columna
;   0x9014..0x901e  (10 bytes)
DATA_su_columna_9014:
	defb 000h,000h,080h,000h,008h,000h,008h,000h,000h,000h	; 9014  ..........

; ----------------------------------------------------------------------
; DATOS si_se_pinta_o_se_borra: Si se pinta o se borra
;   0x901e..0x901f  (1 bytes)
DATA_si_se_pinta_o_se_borra:
	defb 0d0h	; 901e

; ----------------------------------------------------------------------
; DATOS por_cual_se_apuesta: Por cual se apuesta
;   0x901f..0x9020  (1 bytes)
DATA_por_cual_se_apuesta:
	defb 000h	; 901f

; ----------------------------------------------------------------------
; DATOS cuanto_se_apuesta: Cuanto se apuesta
;   0x9020..0x9022  (2 bytes)
DATA_cuanto_se_apuesta:
	defb 000h,000h	; 9020

; ======================================================================
; CODIGO 0x9022..0x906a  (72 bytes)
; ======================================================================


divide_con_decimales:		; HL entre DE: en A, la fraccion, de 0 a 255
	ld b,010h		;9022
L_9024:
	sla e		;9024
	rl d		;9026
	jr c,ya_esta_arriba		;9028
	djnz L_9024		;902a
	ret			;902c
ya_esta_arriba:
	rr d		;902d   ; un paso atras
	rr e		;902f
	ld a,019h		;9031   ; cuantos bits hay que sacar
	sub b			;9033
	ld b,a			;9034
	exx			;9035   ; el cociente, a cero
	ld bc,00000h		;9036
	ld e,000h		;9039
	exx			;903b
	xor a			;903c
	ld c,a			;903d
resta_y_mira:
	ld (09048h),hl		;903e   ; lo que queda
	sub c			;9041
	sbc hl,de		;9042   ; menos el divisor
	ccf			;9044
	jr c,mete_el_bit		;9045
	ld hl,00000h		;9047
	add a,c			;904a
	or a			;904b
mete_el_bit:
	exx			;904c   ; el bit entra en el cociente
	rl e		;904d
	rl c		;904f
	rl b		;9051
	exx			;9053   ; y el divisor baja uno
	srl d		;9054
	rr e		;9056
	rr c		;9058
	djnz resta_y_mira		;905a
	sbc a,c			;905c
	sbc hl,de		;905d
	exx			;905f
	ld a,e			;9060   ; el redondeo
	push bc			;9061
	exx			;9062
	pop bc			;9063
	ccf			;9064
	adc a,000h		;9065
	ret nc			;9067
	inc bc			;9068
	ret			;9069

; ----------------------------------------------------------------------
; DATOS las_fichas_de_los_tres_monos: Las fichas de los tres monos
;   0x906a..0x9074  (10 bytes)
DATA_las_fichas_de_los_tres_monos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 906a  ..........

; ----------------------------------------------------------------------
; DATOS lo_torpe_que_es_el_primero: Lo torpe que es el primero
;   0x9074..0x9075  (1 bytes)
DATA_lo_torpe_que_es_el_primero:
	defb 000h	; 9074

; ----------------------------------------------------------------------
; DATOS la_ficha_del_segundo: La ficha del segundo
;   0x9075..0x907f  (10 bytes)
DATA_la_ficha_del_segundo:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9075  ..........

; ----------------------------------------------------------------------
; DATOS lo_torpe_que_es_el_segundo: Lo torpe que es el segundo
;   0x907f..0x9080  (1 bytes)
DATA_lo_torpe_que_es_el_segundo:
	defb 000h	; 907f

; ----------------------------------------------------------------------
; DATOS la_ficha_del_tercero: La ficha del tercero
;   0x9080..0x908a  (10 bytes)
DATA_la_ficha_del_tercero:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9080  ..........

; ----------------------------------------------------------------------
; DATOS lo_torpe_que_es_el_tercero: Lo torpe que es el tercero
;   0x908a..0x908b  (1 bytes)
DATA_lo_torpe_que_es_el_tercero:
	defb 000h	; 908a

; ----------------------------------------------------------------------
; DATOS las_fichas_de_salida: Las fichas de salida
;   0x908b..0x90ac  (33 bytes)
DATA_las_fichas_de_salida:
	defb 001h,000h,060h,000h,064h,064h,03ch,001h,000h,000h,07fh,003h,000h,080h,000h,064h	; 908b  ..`.dd<........d
	defb 064h,03ch,001h,000h,000h,07fh,004h,000h,0a0h,000h,064h,064h,03ch,001h,000h,000h	; 909b  d<........dd<...
	defb 07fh	; 90ab

; ----------------------------------------------------------------------
; DATOS cual_ha_ganado: Cual ha ganado
;   0x90ac..0x90ad  (1 bytes)
DATA_cual_ha_ganado:
	defb 000h	; 90ac

; ======================================================================
; CODIGO 0x90ad..0x90eb  (62 bytes)
; ======================================================================


pinta_un_mono:
	ld l,(ix+002h)		;90ad   ; la columna
	ld h,(ix+004h)		;90b0   ; la linea
	push hl			;90b3
	call borra_un_mono		;90b4
	pop de			;90b7
	ld l,(ix+000h)		;90b8   ; cual es
	ld h,(ix+001h)		;90bb   ; la postura: 0 y 1 trepa, 2 resbala, 3 a 6 celebra
	call pinta_mono_y_marca		;90be
	ret			;90c1
pinta_mono_y_marca:
	ld a,l			;90c2   ; 16 lineas cada mono
	add a,a			;90c3
	add a,a			;90c4
	add a,a			;90c5
	add a,a			;90c6
	add a,0a8h		;90c7
	ld (090ebh),a		;90c9   ; la orden que pinta un mono
	ld a,h			;90cc
	add a,a			;90cd   ; 16 puntos cada postura
	add a,a			;90ce
	add a,a			;90cf
	add a,a			;90d0
	ld (090edh),a		;90d1   ; la postura
	ld a,e			;90d4
	ld (090feh),a		;90d5   ; su columna
	ld a,d			;90d8
	sub 004h		;90d9
	ld (09100h),a		;90db   ; su linea
	ld hl,090ebh		;90de   ; la orden que pinta un mono
	call 0c806h		;90e1   ; da al VDP la orden de 15 bytes de HL
	ld hl,090fah		;90e4   ; la orden que lo ensena
	call 0c806h		;90e7   ; da al VDP la orden de 15 bytes de HL
	ret			;90ea

; ----------------------------------------------------------------------
; DATOS la_orden_que_pinta_un_mono: La orden que pinta un mono
;   0x90eb..0x90ed  (2 bytes)
DATA_la_orden_que_pinta_un_mono:
	defb 000h,000h	; 90eb

; ----------------------------------------------------------------------
; DATOS la_postura: La postura
;   0x90ed..0x90fa  (13 bytes)
DATA_la_postura:
	defb 000h,001h,0e0h,000h,074h,001h,010h,000h,010h,000h,000h,000h,098h	; 90ed  ....t........

; ----------------------------------------------------------------------
; DATOS la_orden_que_lo_ensena: La orden que lo ensena
;   0x90fa..0x90fe  (4 bytes)
DATA_la_orden_que_lo_ensena:
	defb 0e0h,000h,070h,001h	; 90fa

; ----------------------------------------------------------------------
; DATOS su_columna_90FE: Su columna
;   0x90fe..0x9100  (2 bytes)
DATA_su_columna_90FE:
	defb 000h,000h	; 90fe

; ----------------------------------------------------------------------
; DATOS su_linea_9100: Su linea
;   0x9100..0x9109  (9 bytes)
DATA_su_linea_9100:
	defb 000h,000h,010h,000h,018h,000h,000h,000h,0d0h	; 9100  .........

; ======================================================================
; CODIGO 0x9109..0x911c  (19 bytes)
; ======================================================================


borra_un_mono:
	ld a,l			;9109
	add a,028h		;910a
	ld (0911ch),a		;910c   ; la orden que borra un mono
	ld a,h			;910f
	add a,064h		;9110
	ld (0911eh),a		;9112   ; su linea
	ld hl,0911ch		;9115   ; la orden que borra un mono
	call 0c806h		;9118   ; da al VDP la orden de 15 bytes de HL
	ret			;911b

; ----------------------------------------------------------------------
; DATOS la_orden_que_borra_un_mono: La orden que borra un mono
;   0x911c..0x911e  (2 bytes)
DATA_la_orden_que_borra_un_mono:
	defb 000h,000h	; 911c

; ----------------------------------------------------------------------
; DATOS su_linea_911E: Su linea
;   0x911e..0x912b  (13 bytes)
DATA_su_linea_911E:
	defb 000h,001h,0e0h,000h,070h,001h,010h,000h,018h,000h,000h,000h,0d0h	; 911e  ....p........

; ======================================================================
; CODIGO 0x912b..0x92da  (431 bytes)
; ======================================================================


multiplica_por_un_byte:		; HL por A, y se queda con lo de encima
	ld c,a			;912b
	xor a			;912c
	ld de,00000h		;912d
	ex de,hl			;9130
	ld b,008h		;9131
un_bit_de_a:
	add hl,hl			;9133   ; el resultado, un bit a la izquierda
	rla			;9134
	rlc c		;9135   ; el bit que toca
	jr nc,otro_bit_de_a		;9137
	add hl,de			;9139   ; estaba puesto: suma
	adc a,000h		;913a
otro_bit_de_a:
	djnz un_bit_de_a		;913c
	ld c,a			;913e   ; deja los dieciseis bits de arriba
	ld a,l			;913f
	ld l,h			;9140
	ld h,c			;9141
	ret			;9142
multiplica_corto:
	push de			;9143   ; L por H, bit a bit
	ld e,l			;9144
	ld d,000h		;9145
	ld l,d			;9147
	add hl,hl			;9148
	jr nc,L_914C		;9149
	add hl,de			;914b   ; el bit estaba puesto: suma
L_914C:
	add hl,hl			;914c
	jr nc,L_9150		;914d
	add hl,de			;914f
L_9150:
	add hl,hl			;9150
	jr nc,L_9154		;9151
	add hl,de			;9153
L_9154:
	add hl,hl			;9154
	jr nc,L_9158		;9155
	add hl,de			;9157
L_9158:
	add hl,hl			;9158
	jr nc,L_915C		;9159
	add hl,de			;915b
L_915C:
	add hl,hl			;915c
	jr nc,L_9160		;915d
	add hl,de			;915f
L_9160:
	add hl,hl			;9160
	jr nc,L_9164		;9161
	add hl,de			;9163
L_9164:
	add hl,hl			;9164
	jr nc,L_9168		;9165
	add hl,de			;9167
L_9168:
	pop de			;9168   ; el resultado, en HL
	ret			;9169
multiplica_con_signo:		; Nadie la llama
	bit 7,h		;916a   ; si es negativo
	jr z,multiplica_y_redondea		;916c
	ex af,af'			;916e   ; le cambia el signo
	xor a			;916f
	sub l			;9170
	ld l,a			;9171
	sbc a,a			;9172
	sub h			;9173
	ld h,a			;9174
	ex af,af'			;9175   ; multiplica como si no lo fuera
	call multiplica_y_redondea		;9176
	xor a			;9179   ; y se lo vuelve a cambiar
	sub l			;917a
	ld l,a			;917b
	sbc a,a			;917c
	sub h			;917d
	ld h,a			;917e
	ret			;917f
multiplica_y_redondea:
	push de			;9180   ; un bit cada vez, ocho seguidas
	ex de,hl			;9181
	ld hl,00000h		;9182
	add a,a			;9185
	jr nc,L_918A		;9186
	ld l,e			;9188   ; el bit estaba puesto: suma
	ld h,d			;9189
L_918A:
	add hl,hl			;918a
	adc a,a			;918b
	jr nc,L_9191		;918c
	add hl,de			;918e
	adc a,000h		;918f
L_9191:
	add hl,hl			;9191
	adc a,a			;9192
	jr nc,L_9198		;9193
	add hl,de			;9195
	adc a,000h		;9196
L_9198:
	add hl,hl			;9198
	adc a,a			;9199
	jr nc,L_919F		;919a
	add hl,de			;919c
	adc a,000h		;919d
L_919F:
	add hl,hl			;919f
	adc a,a			;91a0
	jr nc,L_91A6		;91a1
	add hl,de			;91a3
	adc a,000h		;91a4
L_91A6:
	add hl,hl			;91a6
	adc a,a			;91a7
	jr nc,L_91AD		;91a8
	add hl,de			;91aa
	adc a,000h		;91ab
L_91AD:
	add hl,hl			;91ad
	adc a,a			;91ae
	jr nc,L_91B4		;91af
	add hl,de			;91b1
	adc a,000h		;91b2
L_91B4:
	add hl,hl			;91b4
	adc a,a			;91b5
	jr nc,L_91BB		;91b6
	add hl,de			;91b8
	adc a,000h		;91b9
L_91BB:
	ld l,h			;91bb   ; el byte que pasa de dieciseis bits
	ld h,a			;91bc
	pop de			;91bd
	ret			;91be
divide_entre_de:
	add a,a			;91bf   ; el bit siguiente baja al resto
	adc hl,hl		;91c0
	inc a			;91c2   ; si cabe, un 1
	sbc hl,de		;91c3
	jr nc,bit_6_del_cociente		;91c5
	add hl,de			;91c7   ; no cabia: se deshace
	dec a			;91c8
bit_6_del_cociente:
	add a,a			;91c9   ; el bit siguiente baja al resto
	adc hl,hl		;91ca
	inc a			;91cc
	sbc hl,de		;91cd
	jr nc,bit_5_del_cociente		;91cf
	add hl,de			;91d1
	dec a			;91d2
bit_5_del_cociente:
	add a,a			;91d3   ; el bit siguiente baja al resto
	adc hl,hl		;91d4
	inc a			;91d6
	sbc hl,de		;91d7
	jr nc,bit_4_del_cociente		;91d9
	add hl,de			;91db
	dec a			;91dc
bit_4_del_cociente:
	add a,a			;91dd   ; el bit siguiente baja al resto
	adc hl,hl		;91de
	inc a			;91e0
	sbc hl,de		;91e1
	jr nc,bit_3_del_cociente		;91e3
	add hl,de			;91e5
	dec a			;91e6
bit_3_del_cociente:
	add a,a			;91e7   ; el bit siguiente baja al resto
	adc hl,hl		;91e8
	inc a			;91ea
	sbc hl,de		;91eb
	jr nc,bit_2_del_cociente		;91ed
	add hl,de			;91ef
	dec a			;91f0
bit_2_del_cociente:
	add a,a			;91f1   ; el bit siguiente baja al resto
	adc hl,hl		;91f2
	inc a			;91f4
	sbc hl,de		;91f5
	jr nc,bit_1_del_cociente		;91f7
	add hl,de			;91f9
	dec a			;91fa
bit_1_del_cociente:
	add a,a			;91fb   ; el bit siguiente baja al resto
	adc hl,hl		;91fc
	inc a			;91fe
	sbc hl,de		;91ff
	jr nc,bit_0_del_cociente		;9201
	add hl,de			;9203
	dec a			;9204
bit_0_del_cociente:
	add a,a			;9205   ; el bit siguiente baja al resto
	adc hl,hl		;9206
	inc a			;9208
	sbc hl,de		;9209
	jr nc,L_920F		;920b
	add hl,de			;920d
	dec a			;920e
L_920F:
	ret			;920f
divide_largo:		; Nadie la llama
	push bc			;9210   ; guarda los registros
	ld a,l			;9211
	ld l,h			;9212   ; primero, el byte alto
	ld h,000h		;9213
	call divide_entre_de		;9215
	ld c,a			;9218
	xor a			;9219
	call divide_entre_de		;921a   ; y luego, el bajo
	ld h,c			;921d
	ld l,a			;921e
	pop bc			;921f
	ret			;9220
azar_mezclado:
	push de			;9221
	push hl			;9222
	ld hl,(0cfach)		;9223   ; la semilla de la biblioteca, por tres
	ld d,h			;9226
	ld e,l			;9227
	add hl,de			;9228
	add hl,de			;9229
	ld a,e			;922a
	add a,h			;922b
	ld h,a			;922c   ; la semilla nueva
	ld (0cfach),hl		;922d   ; la semilla del azar
	pop hl			;9230
	pop de			;9231
	ret			;9232
azar_largo:
	push de			;9233
	ld hl,(0cfach)		;9234   ; la semilla del azar
	ld d,h			;9237
	ld e,l			;9238
	add hl,de			;9239
	add hl,de			;923a
	ld a,e			;923b
	add a,h			;923c
	ld h,a			;923d
	ld (0cfach),hl		;923e   ; la semilla del azar
	pop de			;9241
	ret			;9242
azar_hasta:		; A = tope: devuelve un numero menor
	push hl			;9243
	ld l,a			;9244   ; multiplica el azar por el tope
	call azar_mezclado		;9245
	ld h,a			;9248
	call multiplica_corto		;9249
	ld a,h			;924c
	pop hl			;924d
	ret			;924e
contesta_el_ordenador:
	call 0c86fh		;924f   ; los 30 cuadros que el ordenador espera antes de contestar
	ld a,(082cdh)		;9252   ; bit 0: que diga que si
	bit 0,a		;9255
	jr nz,dice_que_si		;9257
	bit 1,a		;9259   ; bit 1: que diga que no
	jr nz,dice_que_no		;925b
	call 0c84eh		;925d   ; un numero al azar de 0 a 255, en A
	and 07fh		;9260   ; si no hay orden, a cara o cruz
	cp 03fh		;9262
	jr c,dice_que_no		;9264
dice_que_si:
	jp 0c863h		;9266   ; da por contestado el si o no
dice_que_no:
	ld hl,0cfb1h		;9269   ; la respuesta: 0 si, 1 no
	ld (hl),001h		;926c
	ld a,013h		;926e   ; ruido de mover la flecha
	call 0c872h		;9270   ; toca lo que diga A y, si es musica, la apunta
	ld bc,02024h		;9273
	ld hl,0cfb2h		;9276   ; la flecha del SI
	ld (hl),b			;9279
	ld a,c			;927a
	ld (0cfb5h),a		;927b   ; la flecha del NO
	ld de,09848h		;927e
	call 0c854h		;9281   ; escribe el texto de HL en la columna E y la linea D
	call 0c86fh		;9284   ; los 30 cuadros que el ordenador espera antes de contestar
	jp 0c863h		;9287   ; da por contestado el si o no
a_bcd_dos_cifras:		; Nadie la llama
	ld c,064h		;928a   ; 100: las centenas
	call cuantas_veces		;928c
	ld (iy+000h),b		;928f
	ld c,00ah		;9292   ; 10: las decenas
	call cuantas_veces		;9294
	sla b		;9297   ; a la mitad de arriba
	sla b		;9299
	sla b		;929b
	sla b		;929d
	or b			;929f
	ld (iy+001h),a		;92a0   ; y las unidades, abajo
	ret			;92a3
cuantas_veces:
	ld b,000h		;92a4   ; cuantas veces cabe C en A
resta_otra:
	inc b			;92a6   ; una mas
	sub c			;92a7
	jr nc,resta_otra		;92a8
	add a,c			;92aa   ; se ha pasado: devuelve lo que sobra
	dec b			;92ab
	ret			;92ac
a_decimal:		; Suma, por cada bit, lo que vale
	push hl			;92ad
	ld (iy+000h),000h		;92ae
	ld (iy+001h),000h		;92b2
	ld hl,092dbh		;92b6   ; los valores de los ocho bits
	ld b,008h		;92b9
	ld c,a			;92bb
L_92BC:
	rlc c		;92bc   ; el bit que toca
	call c,suma_en_decimal		;92be   ; si esta puesto, suma lo suyo
	inc hl			;92c1   ; el valor del bit siguiente
	inc hl			;92c2
	djnz L_92BC		;92c3
	pop hl			;92c5
	ret			;92c6
suma_en_decimal:
	ld a,(hl)			;92c7   ; lo que vale ese bit
	add a,(iy+001h)		;92c8   ; a las dos ultimas cifras
	daa			;92cb   ; suma de dos en dos cifras
	ld (iy+001h),a		;92cc
	dec hl			;92cf
	ld a,(hl)			;92d0   ; y lo que se lleva, a las dos primeras
	adc a,(iy+000h)		;92d1
	daa			;92d4
	ld (iy+000h),a		;92d5
	inc hl			;92d8
	ret			;92d9

; ----------------------------------------------------------------------
; DATOS los_valores_de_los_ocho_bits_en: Los valores de los ocho bits, en
;   decimal: 50, 25, 12.5...
;   0x92da..0x92db  (1 bytes)
DATA_los_valores_de_los_ocho_bits_en:
	defb 050h	; 92da

; ----------------------------------------------------------------------
; DATOS los_valores_de_los_ocho_bits: Los valores de los ocho bits
;   0x92db..0x92ea  (15 bytes)
DATA_los_valores_de_los_ocho_bits:
	defb 000h,025h,000h,012h,050h,006h,025h,003h,012h,001h,056h,000h,078h,000h,039h	; 92db  .%..P.%...V.x.9

; ======================================================================
; CODIGO 0x92ea..0x931c  (50 bytes)
; ======================================================================


a_bcd_largo:		; Nadie la llama
	ld de,0931ch		;92ea   ; 10000, 1000, 100 y 10
	ld bc,00400h		;92ed
una_cifra:
	push de			;92f0
	ex de,hl			;92f1   ; 10000, 1000, 100 o 10
	ld a,(hl)			;92f2
	inc hl			;92f3
	ld h,(hl)			;92f4
	ld l,a			;92f5
	ex de,hl			;92f6
	xor a			;92f7
resta_y_cuenta:
	inc a			;92f8
	sbc hl,de		;92f9   ; cuantas veces cabe
	jr nc,resta_y_cuenta		;92fb
	add hl,de			;92fd
	dec a			;92fe
	bit 0,b		;92ff   ; una cifra en cada mitad del byte
	jr nz,L_930C		;9301
	or c			;9303
	ld (iy+000h),a		;9304
	inc iy		;9307
	jp guarda_la_mitad		;9309
L_930C:
	rlca			;930c
	rlca			;930d
	rlca			;930e
	rlca			;930f
	ld c,a			;9310
guarda_la_mitad:
	pop de			;9311   ; a los cuatro bits de arriba
	inc de			;9312
	inc de			;9313
	djnz una_cifra		;9314
	ld a,l			;9316
	or c			;9317
	ld (iy+000h),a		;9318
	ret			;931b

; ----------------------------------------------------------------------
; DATOS 10000_1000_100_y_10: 10000, 1000, 100 y 10
;   0x931c..0x9324  (8 bytes)
DATA_931C:
	defb 010h,027h,0e8h,003h,064h,000h,00ah,000h	; 931c  .'..d...

; ======================================================================
; CODIGO 0x9324..0x93e2  (190 bytes)
; ======================================================================


de_bcd:		; Nadie la llama
	ld hl,00000h		;9324
	ld de,0931ch		;9327   ; 10000, 1000, 100 y 10
	ld b,005h		;932a
suma_una_cifra:
	push de			;932c
	ex de,hl			;932d   ; 10000, 1000, 100 o 10
	ld a,(hl)			;932e
	inc hl			;932f
	ld h,(hl)			;9330
	ld l,a			;9331
	ex de,hl			;9332
	ld a,(iy+000h)		;9333   ; la mitad de abajo del byte
	bit 0,b		;9336
	jr z,L_9340		;9338
	rrca			;933a   ; o la de arriba
	rrca			;933b
	rrca			;933c
	rrca			;933d
	dec iy		;933e
L_9340:
	and 00fh		;9340
	push bc			;9342
	ld b,a			;9343
cuenta_la_cifra:
	add hl,de			;9344
	djnz cuenta_la_cifra		;9345   ; lo que vale, tantas veces como diga
	pop bc			;9347
	inc iy		;9348
	pop de			;934a
	inc de			;934b
	inc de			;934c
	djnz suma_una_cifra		;934d
	ret			;934f
multiplica_en_bcd:		; Nadie la llama
	push de			;9350
	ld de,093e3h		;9351   ; lo que se multiplica
	ld bc,00003h		;9354
	ldir		;9357   ; 3 bytes
	pop hl			;9359
	ld de,093e6h		;935a
	ld bc,00003h		;935d
	ldir		;9360   ; 3 bytes
	ld (iy+000h),000h		;9362
	ld (iy+001h),000h		;9366
	ld (iy+002h),000h		;936a
	ld (iy+003h),000h		;936e
	ld (iy+004h),000h		;9372
	ld (iy+005h),000h		;9376
	ld hl,093e3h		;937a   ; lo que se multiplica
	ld de,093eah		;937d
	ld bc,00003h		;9380
	ldir		;9383   ; 3 bytes
	ex de,hl			;9385
	xor a			;9386
	ld b,004h		;9387
L_9389:
	dec hl			;9389
	rld		;938a
	djnz L_9389		;938c
	ld ix,093e8h		;938e
	ld c,003h		;9392
una_cifra_del_producto:
	ld de,093e5h		;9394   ; dos cifras en cada byte
	ld a,(ix+000h)		;9397   ; la de la derecha
	push af			;939a
	call suma_varias_veces		;939b
	pop af			;939e   ; la de la izquierda
	rrca			;939f
	rrca			;93a0
	rrca			;93a1
	rrca			;93a2
	ld de,093ech		;93a3
	call suma_varias_veces		;93a6
	dec ix		;93a9   ; el byte anterior
	dec iy		;93ab
	dec c			;93ad
	jr nz,una_cifra_del_producto		;93ae
	ld de,00003h		;93b0
	add iy,de		;93b3
	ret			;93b5
suma_varias_veces:
	and 00fh		;93b6
	ret z			;93b8
	ld b,a			;93b9
suma_una_vez:
	push de			;93ba   ; de dos en dos cifras, de derecha a izquierda
	ld a,(de)			;93bb
	add a,(iy+005h)		;93bc
	daa			;93bf   ; ajusta a decimal
	ld (iy+005h),a		;93c0
	dec de			;93c3
	ld a,(de)			;93c4
	adc a,(iy+004h)		;93c5   ; con lo que se lleva
	daa			;93c8
	ld (iy+004h),a		;93c9
	dec de			;93cc
	ld a,(de)			;93cd   ; la cifra de la izquierda
	adc a,(iy+003h)		;93ce
	daa			;93d1
	ld (iy+003h),a		;93d2
	dec de			;93d5
	ld a,(de)			;93d6
	adc a,(iy+002h)		;93d7
	daa			;93da
	ld (iy+002h),a		;93db
	pop de			;93de
	djnz suma_una_vez		;93df
	ret			;93e1

; ----------------------------------------------------------------------
; DATOS un_cero: Un cero
;   0x93e2..0x93e3  (1 bytes)
DATA_un_cero:
	defb 000h	; 93e2

; ----------------------------------------------------------------------
; DATOS lo_que_se_multiplica: Lo que se multiplica
;   0x93e3..0x93ee  (11 bytes)
DATA_lo_que_se_multiplica:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,030h	; 93e3  ..........0

; ----------------------------------------------------------------------
; DATOS lo_que_habia_en_la_memoria_al: Lo que habia en la memoria al grabar:
;   un trozo de la division, y E5
;   0x93ee..0x9400  (18 bytes)
DATA_lo_que_habia_en_la_memoria_al:
	defb 002h,019h,03dh,087h,0edh,06ah,03ch,0edh,052h,030h,002h,019h,03dh,087h,0edh,06ah	; 93ee  ..=..j<.R0..=..j
	defb 03ch,0edh	; 93fe
