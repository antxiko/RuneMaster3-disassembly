; ==========================================================================
; Rune Master III - motor de sonido y musica del disco 2 (disco 2, sector 06A, se ejecuta en 0100)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00100


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l0350h:	equ 0x00350

; ======================================================================
; CODIGO 0x0100..0x0559  (1113 bytes)
; ======================================================================


v_un_cuadro:		; Una vez por interrupcion
	ld hl,03d04h		;0100   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 2,(hl)		;0103   ; ya esta dentro
	ret nz			;0105   ; ya dentro: vuelve
	call sonidos_pedidos_por_la_partitura		;0106   ; corta los sonidos que se pidieron parar
	call calla_el_psg		;0109   ; a los chips lo del cuadro anterior
	set 2,(hl)		;010c   ; ya dentro
	bit 0,(hl)		;010e   ; bit 0: todas las voces como repetidas, siguen por donde iban
	jp z,cuantas_voces		;0110   ; cuadro_voces: En pausa, o si suena la voz 9, solo ella
	res 0,(hl)		;0113   ; ya no: piden pausa
	push hl			;0115
	sub a			;0116   ; A = 0: el sonido 0...
	call reparte_las_voces		;0117   ; pon_sonido: Reparte las voces del sonido A
	ld hl,03d6eh		;011a
	ld de,00028h		;011d
	ld b,00eh		;0120
cuadro:
	set 1,(hl)		;0122   ; pide a las voces que empiecen a la vez
	add hl,de			;0124   ; a la ficha siguiente
	djnz cuadro		;0125   ; todos
	pop hl			;0127   ; el estado
	jr cuantas_voces		;0128   ; cuadro_voces: En pausa, o si suena la voz 9, solo ella
cuadro_sola:		; Solo la voz 9
	ld b,001h		;012a   ; una sola
	ld ix,03f6ah		;012c   ; la voz que toca mientras hay pausa
	jr una_voz		;0130   ; voz: Una voz, si esta en marcha
cuantas_voces:
	bit 1,(hl)		;0132   ; bit 1: en pausa?
	jr nz,cuadro_sola		;0134   ; cuadro_sola: Solo la voz 9
	ld a,(03f6ah)		;0136   ; la voz que toca mientras hay pausa
	and a			;0139   ; la octava esta sonando
	jr nz,cuadro_sola		;013a   ; cuadro_sola: Solo la voz 9
	ld b,00dh		;013c
	ld ix,03d62h		;013e   ; las catorce voces
una_voz:
	ld a,(ix+000h)		;0142   ; a que da: 0 tono, 1 ruido, 7 en uso
	and a			;0145   ; parado?
	jp z,voz_siguiente		;0146   ; voz_siguiente: La ficha siguiente, 0x26 bytes mas alla
	ld d,a			;0149   ; D' = estado
	ld e,(ix+00bh)		;014a   ; avisos de la voz
	ld c,(ix+00ch)		;014d   ; mas avisos
	exx			;0150   ; el otro juego de registros: D que suena, E y C marcas
	ld a,(ix+005h)		;0151   ; lo deprisa que va
	and a			;0154   ; velocidad 0: una cuenta por cuadro
	jr z,voz_avanza		;0155   ; voz_avanza: Un tiempo mas de la nota
	add a,(ix+00fh)		;0157   ; cuenta del tiempo
	ld (ix+00fh),a		;015a   ; cuenta del tiempo
	jr nc,su_volumen		;015d   ; voz_volumen: Con envolvente o el volumen tal cual
voz_avanza:		; Un tiempo mas de la nota
	ld b,(ix+00dh)		;015f   ; cuadros que lleva la nota
	exx			;0162   ; al otro juego de registros: los avisos
	bit 2,e		;0163   ; bit 2: nota nueva
	exx			;0165
	jr z,cuenta_la_nota		;0166
	ld a,(ix+015h)		;0168   ; cuando se corta
	and a			;016b   ; no se corta
	jr z,cuenta_la_nota		;016c
	cp b			;016e
	jr z,voz_suelta		;016f   ; justo
	jr nc,cuenta_la_nota		;0171   ; aun no
voz_suelta:		; Suelta la nota
	exx			;0173   ; cambia de registros
	res 2,e		;0174   ; se suelta la nota
	ld (ix+00bh),e		;0176   ; avisos de la voz
	exx			;0179   ; cambia de registros
cuenta_la_nota:
	inc b			;017a   ; un cuadro mas
	ld (ix+00dh),b		;017b   ; cuadros que lleva la nota
	ld a,b			;017e
	cp (ix+00eh)		;017f   ; cuadros de la nota
	call z,lee_la_partitura		;0182   ; lee: La orden siguiente
su_volumen:
	ld a,(ix+002h)		;0185   ; envolvente
	add a,a			;0188
	jr z,volumen_tal_cual		;0189   ; ninguna: el volumen tal cual
	bit 4,(ix+001h)		;018b   ; la del PSG?
	jp z,voz_envolvente		;018f   ; no: la de la tabla
volumen_tal_cual:
	ld a,(ix+001h)		;0192   ; el volumen
	ld (03d61h),a		;0195   ; volumen de ahora
	jp lo_que_cambia_en_ella		;0198   ; sigue
voz_envolvente:		; Con envolvente
	call envolvente_del_volumen		;019b   ; envolvente: El volumen de este cuadro
lo_que_cambia_en_ella:
	exx			;019e   ; al otro juego de registros: los avisos
	bit 0,c		;019f   ; portamento?
	exx			;01a1
	call nz,desliza_hasta_la_nota		;01a2   ; portamento: el periodo se acerca al de la nota
	ld a,(ix+003h)		;01a5   ; temblor
	and 03fh		;01a8   ; cual
	add a,a			;01aa
	call nz,envolvente_del_tono		;01ab   ; ruido_cambia: El ruido cambia por cuadro
	exx			;01ae   ; al otro juego de registros: los avisos
	bit 1,d		;01af   ; bit 1: lleva ruido
	exx			;01b1
	call nz,cambia_el_ruido		;01b2   ; ruido_cambia: El ruido cambia por cuadro
	exx			;01b5   ; al otro juego de registros: los avisos
	bit 7,e		;01b6   ; bit 7: el tono cambia
	exx			;01b8
	call nz,desliza		;01b9   ; desliza: Pasa de una nota a otra: de semitono en semitono, o por fracciones
	call reparte_la_voz		;01bc   ; y a su chip
	exx			;01bf   ; cambia de registros
	bit 5,e		;01c0   ; ¿va bajando el volumen?
	jp z,a_la_siguiente		;01c2   ; ¿va bajando el volumen?
	ld a,(ix+018h)		;01c5   ; +0x18 lo deprisa que cambia el volumen
	add a,(ix+019h)		;01c8   ; +0x19 cuenta del volumen
	ld (ix+019h),a		;01cb   ; cuando se pasa de 255, un punto menos
	jr nc,a_la_siguiente		;01ce   ; voz_guarda: Guarda sus marcas
	ld a,(ix+001h)		;01d0   ; volumen
	cp (ix+01ah)		;01d3   ; hasta que volumen
	jp nz,sube_o_baja_el_volumen		;01d6   ; aun no ha llegado
	set 1,e		;01d9   ; ya ha llegado
	jp a_la_siguiente		;01db   ; a a_la_siguiente
sube_o_baja_el_volumen:
	res 1,e		;01de   ; ya no: ha llegado al volumen
	ld a,(ix+001h)		;01e0   ; volumen
	dec a			;01e3
	bit 4,e		;01e4   ; bit 4: baja
	jr nz,voz_baja_ya		;01e6
	add a,002h		;01e8   ; sube
voz_baja_ya:
	ld (ix+001h),a		;01ea   ; volumen
a_la_siguiente:
	ld (ix+00bh),e		;01ed   ; avisos de la voz
voz_siguiente:		; La ficha siguiente, 0x26 bytes mas alla
	ld a,(03d04h)		;01f0   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	and 03fh		;01f3   ; fuera los avisos de nota nueva
	ld (03d04h),a		;01f5   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	ld de,00028h		;01f8   ; 0x28
	add ix,de		;01fb   ; el canal siguiente
	dec b			;01fd
	jp nz,una_voz		;01fe   ; las siete
	call sonidos_pedidos_por_la_partitura		;0201   ; los que se pidieron parar mientras
	ld hl,03d04h		;0204   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 5,(hl)		;0207   ; bit 5: fundido?
	jr z,vuelca_a_los_chips		;0209
	ld de,(03d16h)		;020b   ; cuenta del volumen general
	ld a,(03d15h)		;020f   ; lo deprisa que cambia el volumen general
	add a,e			;0212   ; + el acumulador
	ld (03d16h),a		;0213   ; cuenta del volumen general
	jr nc,vuelca_a_los_chips		;0216   ; sin acarreo: aun no
	ld a,(03d18h)		;0218   ; volumen general
	cp d			;021b   ; ya ha llegado
	jr z,vuelca_a_los_chips		;021c   ; ya esta donde tenia que estar
	bit 4,(hl)		;021e   ; cual es su meta
	jr nz,voz_siguiente_2		;0220   ; hacia arriba o hacia abajo
	inc a			;0222
	ld (03d18h),a		;0223   ; volumen general
	cp d			;0226
	jr nz,vuelca_a_los_chips		;0227
	call volumen_general_a_tope		;0229   ; al llegar, lo deja
	jr vuelca_a_los_chips		;022c
voz_siguiente_2:
	dec a			;022e   ; hacia abajo
	ld (03d18h),a		;022f   ; volumen general
vuelca_a_los_chips:
	ld hl,03d04h		;0232   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	res 2,(hl)		;0235   ; ya se puede volver a entrar
a_los_chips:		; Manda solo lo que ha cambiado
	ld a,(03d5fh)		;0237   ; que chip hay
	and a			;023a   ; sin FM, solo el PSG
	jp p,vuelca_al_psg		;023b   ; psg: Los once registros del PSG, siempre
	ld bc,012bbh		;023e
	bit 5,a		;0241   ; bit 5: MSX-AUDIO
	jp z,vuelca_al_msx_music		;0243   ; music: El instrumento propio, si ha cambiado
	push bc			;0246   ; MSX-AUDIO, por los puertos 0xC0 y 0xC1
	ld d,000h		;0247   ; D = canal
	ld e,000h		;0249   ; E = el primer operador del canal
	ld ix,03d19h		;024b   ; los tonos de las voces de FM
	exx			;024f   ; cambia de registros
	ld de,03d48h		;0250   ; lo que tiene el chip: apretadas
	ld hl,03d51h		;0253   ; lo que tiene el chip: volumenes
	ld b,006h		;0256   ; seis voces y ritmo
	bit 6,a		;0258   ; bit 6: sin ritmo
	jr z,las_voces_del_msx_audio		;025a
	ld b,009h		;025c   ; nueve
las_voces_del_msx_audio:
	exx			;025e   ; cambia de registros
una_voz_del_msx_audio:		; Puertos C0 y C1
	ld a,(ix+01bh)		;025f   ; cuanto sube el tono
	ld l,a			;0262   ; ocho bytes por instrumento
	ld h,000h		;0263
	add hl,hl			;0265
	add hl,hl			;0266
	add hl,hl			;0267   ; 8 bytes por instrumento
	pop bc			;0268   ; la apilada
	push bc			;0269
	add hl,bc			;026a   ; + el instrumento x 8
	push hl			;026b
	pop iy		;026c   ; IY = sus 8 bytes
	cp (ix+024h)		;026e   ; instrumento ya puesto
	jp z,volumen_del_msx_audio		;0271   ; ya lo tiene puesto
	ld (ix+024h),a		;0274   ; instrumento ya puesto
	ld a,e			;0277   ; 0x20 + operador: modulador
	or 020h		;0278   ; registro 20: el primer operador
	out (0c0h),a		;027a   ; MSX-AUDIO: que registro
	ld a,(iy+000h)		;027c   ; a que da: 0 tono, 1 ruido, 7 en uso
	out (0c1h),a		;027f   ; y con que valor
	call espera_fm		;0281   ; una espera
	ld a,e			;0284   ; 0x23 + operador: portador
	or 020h		;0285
	add a,003h		;0287   ; el segundo, tres mas alla
	out (0c0h),a		;0289   ; MSX-AUDIO: que registro
	ld a,(iy+001h)		;028b   ; volumen
	out (0c1h),a		;028e   ; y con que valor
	call espera_corta		;0290   ; el chip necesita un respiro
	bit 5,(iy+003h)		;0293   ; temblor
	jp nz,operadores_del_msx_audio		;0297   ; si: su 0x40 lo pone el volumen
	ld a,e			;029a   ; registros 0x40: nivel
	or 040h		;029b   ; registro 40: volumen
	out (0c0h),a		;029d   ; MSX-AUDIO: que registro
	ld a,(iy+002h)		;029f   ; envolvente
	out (0c1h),a		;02a2   ; y con que valor
	call espera_fm		;02a4   ; espera_chip: Una espera entre escrituras al chip
	add a,000h		;02a7   ; (relleno)
operadores_del_msx_audio:
	ld a,e			;02a9   ; 0x60 + operador: ataque y caida del modulador
	or 060h		;02aa   ; registro 60: ataque y caida
	out (0c0h),a		;02ac   ; MSX-AUDIO: que registro
	ld a,(iy+004h)		;02ae   ; transporte
	out (0c1h),a		;02b1   ; y con que valor
	call espera_fm		;02b3   ; espera_chip: Una espera entre escrituras al chip
	ld a,e			;02b6   ; 0x63: los del portador
	or 060h		;02b7   ; el segundo
	add a,003h		;02b9
	out (0c0h),a		;02bb   ; MSX-AUDIO: que registro
	ld a,(iy+005h)		;02bd   ; lo deprisa que va
	out (0c1h),a		;02c0   ; y con que valor
	call espera_fm		;02c2   ; espera_chip: Una espera entre escrituras al chip
	ld a,e			;02c5   ; 0x80 + operador: sostenido y relajacion del modulador
	or 080h		;02c6   ; registro 80: cuanto aguanta y suelta
	add a,000h		;02c8
	out (0c0h),a		;02ca   ; MSX-AUDIO: que registro
	ld a,(iy+006h)		;02cc   ; lo que desafina
	out (0c1h),a		;02cf   ; y con que valor
	bit 5,(ix+009h)		;02d1   ; instrumento de FM
	ld a,(iy+007h)		;02d5   ; la partitura, byte bajo
	jp z,audio_rel		;02d8   ; audio_rel: La caida de la portadora
	and 0f0h		;02db   ; bit 5: se queda sonando
	or 005h		;02dd
audio_rel:		; La caida de la portadora
	ld b,a			;02df
	ld a,e			;02e0   ; el segundo
	or 080h		;02e1
	add a,003h		;02e3
	out (0c0h),a		;02e5   ; MSX-AUDIO: que registro
	ld a,b			;02e7
	out (0c1h),a		;02e8   ; y con que valor
	ld a,(iy+003h)		;02ea   ; temblor
	add a,a			;02ed   ; la realimentacion
	bit 6,a		;02ee   ; bit 6: la conexion
	jr z,audio_realimenta		;02f0
	or 001h		;02f2   ; ... al bit 0
audio_realimenta:
	and 00fh		;02f4   ; y como se juntan los operadores
	ld b,a			;02f6
	ld a,d			;02f7   ; 0xC0 + canal
	or 0c0h		;02f8   ; registro C0
	out (0c0h),a		;02fa   ; MSX-AUDIO: que registro
	ld a,b			;02fc
	out (0c1h),a		;02fd   ; y con que valor
	nop			;02ff   ; tiempo
	and 000h		;0300
volumen_del_msx_audio:
	ld a,(ix+009h)		;0302   ; instrumento de FM
	and a			;0305   ; 0: callado
	jr nz,audio_nivel		;0306   ; es un silencio
	exx			;0308   ; cambia de registros
	cp (hl)			;0309   ; ya estaba callado?
	jp z,audio_otro		;030a   ; ya lo era
	exx			;030d   ; cambia de registros
	ld (ix+012h),00fh		;030e   ; la duracion de antes
audio_nivel:		; De 4 bits a los 6 del chip
	ld a,e			;0312   ; 0x43 + operador: el nivel del portador
	or 040h		;0313   ; registro 40, del segundo
	add a,003h		;0315
	out (0c0h),a		;0317   ; MSX-AUDIO: que registro
	ld a,(ix+012h)		;0319   ; la duracion de antes
	add a,a			;031c   ; por cuatro
	add a,a			;031d
	cp 03ch		;031e   ; el maximo
	jr nz,audio_suma		;0320   ; audio_suma: Con la escala del instrumento
	add a,003h		;0322   ; del todo callado
audio_suma:		; Con la escala del instrumento
	ld c,a			;0324
	ld a,(iy+003h)		;0325   ; temblor
	and 0c0h		;0328   ; lo que es del instrumento
	or c			;032a   ; + el nivel
	out (0c1h),a		;032b   ; y con que valor
	bit 5,(iy+003h)		;032d   ; temblor
	jp z,tono_del_msx_audio		;0331   ; el primero solo si suenan los dos
	ld a,(iy+002h)		;0334   ; envolvente
	and 0c0h		;0337   ; su escala
	or c			;0339   ; + el nivel
	ld c,a			;033a
	ld a,e			;033b   ; registro 40, del primero
	or 040h		;033c
	out (0c0h),a		;033e   ; MSX-AUDIO: que registro
	ld a,c			;0340
	out (0c1h),a		;0341   ; y con que valor
	push hl			;0343   ; para dar tiempo
	pop hl			;0344
	bit 0,a		;0345   ; tiempo
tono_del_msx_audio:
	ld a,(ix+000h)		;0347   ; a que da: 0 tono, 1 ruido, 7 en uso
	ld b,(ix+009h)		;034a   ; instrumento de FM
	add a,a			;034d
	rl b		;034e   ; la octava, corrida
L_0350:
	jp nc,suena_o_calla_en_el_msx_audio		;0350   ; sin el...
	ld c,a			;0353   ; C = los 8 bits bajos
	exx			;0354   ; cambia de registros
	ex de,hl			;0355   ; DE' = la copia
	cp (hl)			;0356   ; la misma?
	ld (hl),a			;0357   ; la nueva
	ex de,hl			;0358
	exx			;0359   ; cambia de registros
	jp z,suena_o_calla_en_el_msx_audio		;035a   ; ya estaba
	ld a,d			;035d   ; 0xA0 + canal
	or 0a0h		;035e   ; registro A0: el tono, byte bajo
	out (0c0h),a		;0360   ; MSX-AUDIO: que registro
	ld a,c			;0362
	out (0c1h),a		;0363   ; y con que valor
	bit 0,a		;0365   ; para dar tiempo
	bit 0,a		;0367   ; tiempo
	and 000h		;0369
suena_o_calla_en_el_msx_audio:
	ld a,b			;036b   ; el 0xB0
	exx			;036c   ; cambia de registros
	cp (hl)			;036d   ; el mismo de antes?
	jp z,audio_otro		;036e   ; ya estaba
	exx			;0371   ; cambia de registros
	ld a,d			;0372   ; 0xB0 + canal
	or 0b0h		;0373
	out (0c0h),a		;0375   ; MSX-AUDIO: que registro
	ld a,b			;0377
	bit 7,a		;0378   ; bit 7: soltar y golpear otra vez?
	jp z,audio_sigue		;037a   ; audio_sigue: Sin volver a pulsar
	and 0dfh		;037d   ; primero la suelta
	out (0c1h),a		;037f   ; y con que valor
	and 040h		;0381   ; bit 6: sostenido
	ld a,(iy+007h)		;0383   ; la partitura, byte bajo
	jr z,audio_pulsa		;0386   ; no hay que mantenerla
	and 0f0h		;0388   ; si: relajacion 5
	or 005h		;038a
audio_pulsa:		; Y la vuelve a pulsar
	ld c,a			;038c
	ld a,b			;038d   ; el tono y la octava
	and 03fh		;038e   ; sin los bits 6-7
	exx			;0390   ; cambia de registros
	ld (hl),a			;0391   ; a la copia
	out (0c1h),a		;0392   ; y la vuelve a tocar
	exx			;0394   ; cambia de registros
	ld a,e			;0395   ; 0x83 + operador
	or 080h		;0396   ; registro 80, del segundo
	add a,003h		;0398
	call espera_corta		;039a   ; espera_corta: Solo la llamada y el `ret`
	bit 0,a		;039d   ; tiempo
	and 0ffh		;039f   ; no hace nada: pierde tiempo
	out (0c0h),a		;03a1   ; MSX-AUDIO: que registro
	ld a,c			;03a3   ; la relajacion
	out (0c1h),a		;03a4   ; y con que valor
	nop			;03a6   ; tiempo
	exx			;03a7   ; cambia de registros
	jp audio_otro		;03a8   ; audio_otro: El canal siguiente
audio_sigue:		; Sin volver a pulsar
	out (0c1h),a		;03ab   ; y con que valor
	and 03fh		;03ad   ; sin el aviso de nota
	exx			;03af   ; cambia de registros
	ld (hl),a			;03b0   ; a la copia
audio_otro:		; El canal siguiente
	inc de			;03b1   ; las copias...
	inc hl			;03b2
	inc ix		;03b3   ; ... y los registros del canal siguiente
	dec b			;03b5
	jp z,ritmo_del_msx_audio		;03b6   ; no quedan
	exx			;03b9   ; cambia de registros
	inc d			;03ba   ; el canal siguiente
	inc e			;03bb   ; y su operador: 0, 1, 2...
	ld a,e			;03bc
	cp 003h		;03bd   ; van de tres en tres
	jp nz,audio_hueco		;03bf   ; audio_hueco: El hueco
	ld e,008h		;03c2   ; la segunda tanda
	jp una_voz_del_msx_audio		;03c4   ; audio_canal: Un canal del MSX-AUDIO
audio_hueco:		; El hueco
	jp c,una_voz_del_msx_audio		;03c7   ; audio_canal: Un canal del MSX-AUDIO
	cp 00bh		;03ca   ; tras el 10...
	jp nz,una_voz_del_msx_audio		;03cc   ; audio_canal: Un canal del MSX-AUDIO
	ld e,010h		;03cf   ; y la tercera
	jp una_voz_del_msx_audio		;03d1   ; audio_canal: Un canal del MSX-AUDIO
ritmo_del_msx_audio:
	pop bc			;03d4   ; registro 0xBD: los tambores
	ld a,0bdh		;03d5   ; registro BD: el ritmo
	out (0c0h),a		;03d7   ; MSX-AUDIO: que registro
	ld a,(03d47h)		;03d9   ; tambores que se han soltado
	ld c,a			;03dc
	or 0c0h		;03dd
	out (0c1h),a		;03df   ; y con que valor
	ld a,(03d46h)		;03e1   ; tambores que suenan
	cp c			;03e4   ; distinta?
	jp z,audio_vol_tambores		;03e5   ; los mismos tambores
	or 0c0h		;03e8
	call espera_corta		;03ea   ; espera_corta: Solo la llamada y el `ret`
	nop			;03ed   ; para dar tiempo
	out (0c1h),a		;03ee   ; y con que valor
	and 03fh		;03f0
audio_vol_tambores:		; Sus volumenes
	and a			;03f2   ; hay percusion?
	jp z,vuelca_al_psg		;03f3   ; psg: Los once registros del PSG, siempre
	ld bc,l0350h		;03f6
	ld de,03d31h		;03f9   ; volumenes de los tambores
	ld hl,03d5ah		;03fc   ; lo que tiene el chip: tambores
volumen_del_ritmo:
	ld a,(de)			;03ff   ; ha cambiado
	cp (hl)			;0400   ; el mismo?
	jr z,audio_tambor2		;0401   ; ya estaba
	ld a,c			;0403   ; el volumen de ese tambor
	add a,003h		;0404
	out (0c0h),a		;0406   ; MSX-AUDIO: que registro
	ld a,(de)			;0408   ; los 4 bits bajos...
	add a,a			;0409
	add a,a			;040a
	and 03ch		;040b
	cp 03ch		;040d   ; el maximo
	jr nz,audio_nivel1		;040f   ; audio_nivel1: El del bajo
	add a,003h		;0411   ; si: el silencio
audio_nivel1:		; El del bajo
	out (0c1h),a		;0413   ; y con que valor
	ld a,c			;0415   ; el primero (0x50)?
	cp 050h		;0416   ; el bombo lleva el suyo abajo
	ld a,(de)			;0418   ; segun cual sea
	jp nz,audio_nivel2		;0419   ; audio_nivel2: Los otros, en la mitad alta
	add a,a			;041c
	add a,a			;041d
	jp audio_nivel3		;041e   ; audio_nivel3: A 6 bits
audio_nivel2:		; Los otros, en la mitad alta
	rrca			;0421   ; y los demas, arriba
	rrca			;0422
audio_nivel3:		; A 6 bits
	and 03ch		;0423
	cp 03ch		;0425   ; el maximo
	jr nz,audio_manda		;0427   ; audio_manda: Al chip
	add a,003h		;0429   ; el silencio
audio_manda:		; Al chip
	ex af,af'			;042b
	ld a,c			;042c   ; 0x50 + n
	out (0c0h),a		;042d   ; MSX-AUDIO: que registro
	ex af,af'			;042f   ; su valor
	out (0c1h),a		;0430   ; y con que valor
	ld a,(de)			;0432   ; se apunta
	ld (hl),a			;0433   ; apuntado
audio_tambor2:		; El siguiente
	inc c			;0434   ; el siguiente
	inc de			;0435
	inc hl			;0436
	djnz volumen_del_ritmo		;0437   ; audio_tambor: Un nivel
	jp vuelca_al_psg		;0439   ; y ahora el PSG
vuelca_al_msx_music:		; Puertos 7C y 7D
	ld hl,03d5dh		;043c   ; instrumento propio que hay puesto
	bit 7,(hl)		;043f   ; por cambiar?
	jr z,voces_del_msx_music		;0441   ; no ha cambiado
	res 7,(hl)		;0443   ; ya atendido
	ld a,(hl)			;0445   ; su numero
	ld l,a			;0446
	ld h,000h		;0447   ; ocho bytes por instrumento
	add hl,hl			;0449
	add hl,hl			;044a
	add hl,hl			;044b
	add hl,bc			;044c   ; + la tabla
	ld bc,00800h		;044d   ; registros 0 a 7
instrumento_propio:
	ld a,c			;0450   ; el registro
	out (07ch),a		;0451   ; cual
	ld a,(hl)			;0453
	out (07dh),a		;0454   ; y que
	inc c			;0456   ; el siguiente
	inc hl			;0457   ; el siguiente
	push hl			;0458   ; para dar tiempo
	pop hl			;0459
	bit 0,a		;045a   ; tiempo
	bit 0,a		;045c   ; tiempo
	djnz instrumento_propio		;045e   ; music_byte: Un byte
voces_del_msx_music:
	ld hl,03d19h		;0460   ; los tonos de las voces de FM
	ld de,03d22h		;0463
	ld bc,03d2bh		;0466   ; volumen de las voces de FM
	exx			;0469   ; cambia de registros
	ld de,03d48h		;046a   ; lo que tiene el chip: apretadas
	ld hl,03d51h		;046d   ; lo que tiene el chip: volumenes
	ld c,000h		;0470   ; C' = canal
	ld b,006h		;0472   ; 6 canales
	bit 6,a		;0474   ; 9 sin percusion?
	jr z,una_voz_del_msx_music		;0476   ; music_canal: Un canal: registro 0x30, instrumento y volumen
	ld b,009h		;0478
una_voz_del_msx_music:
	ld a,c			;047a   ; 0x30 + canal
	or 030h		;047b   ; registro 30: volumen e instrumento
	exx			;047d   ; cambia de registros
	out (07ch),a		;047e   ; MSX-MUSIC: que registro
	ld a,(de)			;0480   ; el 0x2x
	and a			;0481   ; 0: callado
	jr nz,tono_del_msx_music		;0482   ; suena
	ld a,01fh		;0484   ; 1F: callada
	out (07dh),a		;0486   ; y con que valor
	ld a,(de)			;0488
	inc bc			;0489   ; los siguientes
	inc de			;048a
	inc hl			;048b
	exx			;048c   ; cambia de registros
	cp (hl)			;048d   ; ya estaba asi?
	jr z,music_otro		;048e   ; ya lo estaba
	ld (hl),a			;0490   ; a la copia
	ld a,c			;0491   ; 0x20 + canal
	or 020h		;0492   ; registro 20
	out (07ch),a		;0494   ; MSX-MUSIC: que registro
	ld a,(hl)			;0496   ; 0: suelta
	out (07dh),a		;0497   ; y con que valor
	nop			;0499   ; para dar tiempo
	nop			;049a   ; tiempo
	jp music_otro		;049b   ; music_otro: El canal siguiente
music_salta:		; No ha cambiado el tono alto
	inc de			;049e   ; no ha cambiado nada
	inc hl			;049f
	exx			;04a0   ; cambia de registros
music_otro:		; El canal siguiente
	inc de			;04a1   ; la siguiente
	inc hl			;04a2
	inc c			;04a3   ; el canal siguiente
	djnz una_voz_del_msx_music		;04a4   ; music_canal: Un canal: registro 0x30, instrumento y volumen
	jp ritmo_del_msx_music		;04a6   ; music_tambores: Registro 0x0E: los tambores
tono_del_msx_music:
	ld a,(bc)			;04a9   ; instrumento y volumen
	out (07dh),a		;04aa   ; su volumen y su instrumento
	inc bc			;04ac
	ld a,(de)			;04ad   ; el 0x2x
	exx			;04ae   ; cambia de registros
	cp (hl)			;04af   ; el mismo?
	jp z,music_tono		;04b0   ; el tono es el mismo
	bit 6,a		;04b3   ; bit 6: nota nueva
	ex af,af'			;04b5
	ld a,c			;04b6   ; 0x20 + canal
	set 5,a		;04b7   ; registros 0x20 a 0x25
	exx			;04b9   ; cambia de registros
	out (07ch),a		;04ba   ; MSX-MUSIC: que registro
	ex af,af'			;04bc
	jr z,music_pulsa		;04bd   ; sigue la de antes
	and 0efh		;04bf   ; la suelta
	out (07dh),a		;04c1   ; y con que valor
	or 010h		;04c3   ; y la vuelve a tocar
	call espera_fm		;04c5   ; espera_chip: Una espera entre escrituras al chip
	and 0ffh		;04c8   ; no hace nada: pierde tiempo
	nop			;04ca   ; tiempo
music_pulsa:		; Registro 0x20
	out (07dh),a		;04cb   ; y con que valor
	and 09fh		;04cd   ; sin los avisos
	exx			;04cf   ; cambia de registros
	ld (hl),a			;04d0   ; ... a la copia
music_tono:		; Registro 0x10: tono, bajo
	ld a,(de)			;04d1   ; la copia del 0x1x
	exx			;04d2   ; cambia de registros
	cp (hl)			;04d3   ; la misma?
	jp z,music_salta		;04d4   ; el mismo
	exx			;04d7   ; cambia de registros
	ld a,c			;04d8   ; 0x10 + canal
	or 010h		;04d9   ; registro 10: el tono, byte bajo
	exx			;04db   ; cambia de registros
	out (07ch),a		;04dc   ; MSX-MUSIC: que registro
	ld a,(hl)			;04de   ; la frecuencia
	out (07dh),a		;04df   ; y con que valor
	inc de			;04e1
	inc hl			;04e2
	exx			;04e3   ; cambia de registros
	ld (de),a			;04e4   ; a la copia
	inc de			;04e5
	inc hl			;04e6
	inc c			;04e7   ; el canal siguiente
	dec b			;04e8
	jp nz,una_voz_del_msx_music		;04e9   ; las que queden
ritmo_del_msx_music:
	ld a,00eh		;04ec   ; registro 0E: el ritmo
	out (07ch),a		;04ee   ; MSX-MUSIC: que registro
	ld a,(03d47h)		;04f0   ; tambores que se han soltado
	out (07dh),a		;04f3   ; y con que valor
	ld c,a			;04f5
	ld a,(03d46h)		;04f6   ; tambores que suenan
	cp c			;04f9   ; distinta?
	jp z,music_vol_tambores		;04fa   ; los mismos tambores
	push hl			;04fd   ; para dar tiempo
	pop hl			;04fe
	and 0ffh		;04ff   ; no hace nada: pierde tiempo
	and 0ffh		;0501   ; no hace nada: pierde tiempo
	out (07dh),a		;0503   ; y otra vez
music_vol_tambores:		; Sus volumenes
	and a			;0505   ; hay percusion?
	jr z,vuelca_al_psg		;0506   ; psg: Los once registros del PSG, siempre
	ld bc,00336h		;0508   ; 3 registros desde 0x36: los volumenes de la percusion
	ld de,03d31h		;050b   ; volumenes de los tambores
	ld hl,03d5ah		;050e   ; lo que tiene el chip: tambores
volumen_del_ritmo_2:
	ld a,(de)			;0511   ; ha cambiado
	cp (hl)			;0512   ; el mismo?
	jr z,music_tambor2		;0513   ; ya estaba
	ex af,af'			;0515
	ld a,c			;0516   ; 0x36 + n
	out (07ch),a		;0517   ; MSX-MUSIC: que registro
	ex af,af'			;0519
	out (07dh),a		;051a   ; y con que valor
	ld (hl),a			;051c   ; apuntado
music_tambor2:		; El siguiente
	inc c			;051d   ; el tambor siguiente
	inc de			;051e
	inc hl			;051f
	djnz volumen_del_ritmo_2		;0520   ; music_tambor: Registros 0x36 a 0x38
vuelca_al_psg:
	ld hl,03d05h		;0522   ; los registros del PSG
	sub a			;0525   ; A = 0: el registro 0
un_registro_del_psg:
	di			;0526   ; de uno en uno, sin que se cuele nadie
	out (0a0h),a		;0527   ; cual
	push af			;0529
	ld a,(hl)			;052a
	out (0a1h),a		;052b   ; y que
	ei			;052d   ; con interrupciones
	pop af			;052e   ; el que sigue
	inc hl			;052f   ; el siguiente
	inc a			;0530
	cp 00bh		;0531   ; once registros
	jp nz,un_registro_del_psg		;0533   ; psg_registro: Uno, con la BIOS
	ld a,(hl)			;0536   ; la forma de la envolvente propia del PSG
	and a			;0537   ; 0: ninguna
	ret z			;0538
	res 7,a		;0539   ; sin el bit 7...
	ld (03d13h),a		;053b   ; la ultima envolvente
	jp m,envolvente_del_psg		;053e   ; con bit 7 solo el periodo
	ld a,00dh		;0541   ; el registro 13: la forma (la reinicia)
	out (0a0h),a		;0543   ; PSG: que registro
	ld a,(hl)			;0545
	out (0a1h),a		;0546   ; y con que valor
envolvente_del_psg:		; Lo que dura
	inc hl			;0548
	ld a,00bh		;0549   ; el registro 11: el periodo
	out (0a0h),a		;054b   ; PSG: que registro
	ld a,(hl)			;054d
	out (0a1h),a		;054e   ; y con que valor
	inc hl			;0550
	ld a,00ch		;0551   ; el registro 12
	out (0a0h),a		;0553   ; PSG: que registro
	ld a,(hl)			;0555
	out (0a1h),a		;0556   ; y con que valor
	ret			;0558

; ----------------------------------------------------------------------
; DATOS dos_bytes_que_nadie_lee: Dos bytes que nadie lee
;   0x0559..0x055b  (2 bytes)
DATA_dos_bytes_que_nadie_lee:
	defb 0e5h,0e1h	; 0559

; ======================================================================
; CODIGO 0x055b..0x060d  (178 bytes)
; ======================================================================


espera_fm:		; push hl / pop hl / ret: tiempo para el chip FM entre escrituras
	push hl			;055b   ; el tiempo...
	pop hl			;055c   ; ... para el chip FM
espera_corta:		; Solo la llamada y el `ret`
	ret			;055d
sonidos_pedidos_por_la_partitura:
	ld a,(03d02h)		;055e   ; sonido que pide una partitura
	and a			;0561
	call nz,v_toca		;0562   ; (funcion 3) el sonido A con las interrupciones cerradas
	ld a,(03d03h)		;0565   ; otro sonido que pide una partitura
	and a			;0568
	call nz,v_toca		;0569   ; (funcion 3) el sonido A con las interrupciones cerradas
	sub a			;056c
	ld (03d02h),a		;056d   ; sonido que pide una partitura
	ld (03d03h),a		;0570   ; otro sonido que pide una partitura
	ret			;0573
desliza:		; Pasa de una nota a otra: de semitono en semitono, o por fracciones
	ld a,(ix+020h)		;0574   ; +0x20 paso del deslizamiento
	cp 040h		;0577   ; de nota en nota?
	jp c,tono_por_fraccion		;0579   ; desliza_fraccion: Suma o resta una parte del periodo
	and 03fh		;057c   ; 0x40 en adelante: semitonos por cuadro
	ld c,a			;057e   ; en C
	ld a,(03d04h)		;057f   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 7,a		;0582   ; nota nueva: de ella parte
	jr z,desliza_semitonos		;0584   ; desliza_semitonos: La siguiente nota
	ld a,(ix+013h)		;0586   ; +0x13 la nota
	and a			;0589
	jr z,desliza_parte		;058a   ; desliza_parte: La nota de partida
	add a,(ix+004h)		;058c   ; +0x04 cuanto se transporta
desliza_parte:		; La nota de partida
	ld (ix+01bh),a		;058f   ; +0x1B cuanto se acerca el tono
	ret			;0592
desliza_semitonos:		; La siguiente nota
	ld a,(ix+01bh)		;0593   ; +0x1B cuanto se acerca el tono
	and a			;0596
	ret z			;0597   ; no hay nota
	exx			;0598   ; al otro juego de registros: los avisos
	bit 6,e		;0599   ; bit 6: hacia abajo
	exx			;059b
	jr nz,desliza_arriba		;059c   ; hacia arriba o hacia abajo
	sub c			;059e
	jr desliza_mira		;059f   ; desliza_mira: ¿Se sale de la tabla?
desliza_arriba:		; Hacia arriba
	add a,c			;05a1   ; hacia arriba
desliza_mira:
	jr z,desliza_calla		;05a2   ; desliza_calla: Callada
	ld b,(ix+009h)		;05a4   ; el instrumento FM; 0, va al PSG
	rlc b		;05a7   ; lleva FM
	jr z,desliza_psg		;05a9   ; 0: va al PSG
	ld hl,01147h		;05ab
	cp 061h		;05ae   ; 96 notas: ocho octavas
	jr desliza_tono		;05b0   ; desliza_tono: Su periodo
desliza_psg:
	ld hl,01207h		;05b2
	cp 079h		;05b5
desliza_tono:
	jr nc,desliza_fin		;05b7   ; se ha salido
	ld (ix+01bh),a		;05b9   ; la nota del deslizado
	add a,a			;05bc   ; dos bytes por nota
	ld e,a			;05bd
	ld d,000h		;05be
	add hl,de			;05c0
	ld e,(hl)			;05c1
	inc hl			;05c2
	ld d,(hl)			;05c3
	ld (ix+016h),e		;05c4   ; periodo, byte bajo
	ld (ix+017h),d		;05c7   ; periodo, byte alto
	ret			;05ca
desliza_fin:		; Fuera de la tabla
	sub a			;05cb   ; callada
desliza_calla:		; Callada
	ld (ix+01bh),a		;05cc   ; cuanto sube el tono
	ld (ix+016h),a		;05cf   ; periodo, byte bajo
	ld (ix+017h),a		;05d2   ; periodo, byte alto
	ret			;05d5
tono_por_fraccion:
	ld l,(ix+016h)		;05d6   ; periodo, byte bajo
	ld h,(ix+017h)		;05d9   ; periodo, byte alto
	ld b,h			;05dc
	ld c,l			;05dd
desliza_divide:		; Dividido por dos tantas veces
	srl b		;05de   ; el tono, entre dos tantas veces
	rr c		;05e0
	dec a			;05e2   ; tantas veces
	jp nz,desliza_divide		;05e3   ; desliza_divide: Dividido por dos tantas veces
	exx			;05e6   ; al otro juego de registros: los avisos
	bit 6,e		;05e7   ; ¿desliza hacia arriba?
	exx			;05e9
	jr nz,desliza_resta		;05ea   ; desliza_resta: Mas agudo en el PSG
	add hl,bc			;05ec   ; hacia arriba
	ld a,h			;05ed
	cp 010h		;05ee   ; doce bits
	jr c,desliza_guarda		;05f0   ; desliza_guarda: Lo apunta
	jp desliza_tope		;05f2   ; desliza_tope: Sin pasar de cero
desliza_resta:		; Mas agudo en el PSG
	and a			;05f5   ; sin acarreo
	sbc hl,bc		;05f6   ; menos
	jr nc,desliza_guarda		;05f8   ; desliza_guarda: Lo apunta
desliza_tope:		; Sin pasar de cero
	ld hl,00000h		;05fa
desliza_guarda:		; Lo apunta
	ld (ix+016h),l		;05fd   ; periodo, byte bajo
	ld (ix+017h),h		;0600   ; periodo, byte alto
	ret			;0603
lee_la_partitura:
	ld e,(ix+007h)		;0604   ; la partitura, byte bajo
	ld d,(ix+008h)		;0607   ; la partitura, byte alto
	jp lee_byte		;060a   ; lee_byte: Menos de 0x80, nota; de 0x80 a 0xBF, orden; de 0xC0 a 0xDF, tambor; de 0xE0 en adelante, sigue la misma nota

; ----------------------------------------------------------------------
; DATOS un_inc_de_la_vuelta_de_las: Un `inc de`: la vuelta de las ordenes,
;   060D se mete en la pila
;   0x060d..0x060e  (1 bytes)
DATA_un_inc_de_la_vuelta_de_las:
	defb 013h	; 060d

; ======================================================================
; CODIGO 0x060e..0x062b  (29 bytes)
; ======================================================================


lee_byte:		; Menos de 0x80, nota; de 0x80 a 0xBF, orden; de 0xC0 a 0xDF, tambor; de 0xE0 en adelante, sigue la misma nota
	ld a,(de)			;060e   ; el byte
	and a			;060f
	jp p,es_una_nota		;0610   ; nota: Una nota: su periodo y lo que dura
	cp 0c0h		;0613
	jp nc,instrumento_nota		;0615   ; nota_tambor: 0xC0 a 0xDF: un tambor
	inc de			;0618   ; el parametro
	ld hl,0060dh		;0619   ; un `inc de`: la vuelta de las ordenes, 060D se mete en la pila
	push hl			;061c
	ld hl,0062bh		;061d   ; que rutina atiende cada orden de la partitura, de 80 en adelante
	ld b,000h		;0620
	add a,a			;0622
	ld c,a			;0623
	add hl,bc			;0624
	ld a,(hl)			;0625   ; la rutina
	inc hl			;0626
	ld h,(hl)			;0627
	ld l,a			;0628
	ld a,(de)			;0629   ; A lleva el primer dato
	jp (hl)			;062a   ; dos bytes por orden

; ----------------------------------------------------------------------
; DATOS que_rutina_atiende_cada_orden_de_la: Que rutina atiende cada orden de
;   la partitura, de 80 en adelante
;   0x062b..0x0685  (90 bytes)
DATA_que_rutina_atiende_cada_orden_de_la:
	defb 085h,006h,08ch,006h,0a9h,006h,0b3h,006h,0bbh,006h,0adh,007h,0a3h,006h,012h,007h	; 062b  ................
	defb 0b7h,006h,0cfh,006h,0fch,006h,0c3h,00fh,08ah,006h,0dfh,006h,0e8h,006h,0ech,006h	; 063b  ................
	defb 0f8h,006h,02dh,007h,065h,008h,046h,007h,06bh,007h,087h,007h,0b7h,007h,048h,008h	; 064b  ..-.e.F.k.....H.
	defb 0d9h,007h,0bbh,007h,0c5h,007h,0d2h,007h,033h,007h,0ddh,007h,090h,007h,0e1h,007h	; 065b  ........3.......
	defb 04fh,008h,099h,007h,0a3h,007h,0a9h,008h,0b4h,008h,0b8h,008h,0c3h,008h,0cch,008h	; 066b  O...............
	defb 0d4h,008h,0deh,008h,016h,007h,05bh,014h,05bh,014h	; 067b  ......[.[.

; ======================================================================
; CODIGO 0x0685..0x0de3  (1886 bytes)
; ======================================================================


salta_en_la_partitura:
	ld l,a			;0685   ; la direccion viene en la partitura
	inc de			;0686   ; la direccion
	ld a,(de)			;0687
	ld h,a			;0688   ; la direccion nueva
	ex de,hl			;0689   ; la partitura sigue alli
o_nada:
	dec de			;068a   ; un byte atras, porque al volver se avanza
	ret			;068b
o_repite:
	inc de			;068c
	cp 011h		;068d   ; con 0x11, la cuenta de fuera
	jr z,o_repite2		;068f   ; hay dos cuentas de repeticion, una dentro de otra
	dec (ix+010h)		;0691   ; la otra cuenta
	ld a,(de)			;0694   ; falta alguna vuelta
	jp nz,salta_en_la_partitura		;0695   ; quedan vueltas
	inc de			;0698
	ret			;0699   ; o sigue adelante
o_repite2:
	dec (ix+011h)		;069a   ; vueltas que quedan, las de fuera
	ld a,(de)			;069d
	jp nz,salta_en_la_partitura		;069e   ; aun quedan
	inc de			;06a1   ; no: sigue
	ret			;06a2   ; o sigue adelante
orden_fin_aviso:
	ld a,(ix+014h)		;06a3   ; que sonido es
	ld (03d00h),a		;06a6   ; sin uso conocido: solo se escribe
orden_fin:		; 0x82: el canal se para
	ld (ix+000h),000h		;06a9   ; la ficha, libre
	pop hl			;06ad   ; no vuelve al que leia
	pop hl			;06ae   ; y la de la voz
	exx			;06af   ; cambia de registros
	jp voz_siguiente		;06b0   ; voz_siguiente: La ficha siguiente, 0x26 bytes mas alla
orden_temblor:
	ld (ix+003h),a		;06b3   ; temblor
	ret			;06b6
orden_envolvente:
	ld (ix+002h),a		;06b7   ; envolvente
	ret			;06ba
orden_desliza:
	and a			;06bb   ; cero: no
	jr z,o_portamento_no		;06bc   ; o_portamento_no: Con 0, ya no
	ld (ix+020h),a		;06be   ; paso del deslizamiento
	set 0,(ix+00ch)		;06c1   ; mas avisos
	ld (ix+013h),000h		;06c5   ; la nota
	ret			;06c9
o_portamento_no:		; Con 0, ya no
	res 0,(ix+00ch)		;06ca   ; mas avisos
	ret			;06ce
orden_transporte:
	cp 080h		;06cf   ; 80: a cero
	jr z,o_sin_transporte		;06d1   ; o_sin_transporte: 0x80: ninguno
	add a,(ix+004h)		;06d3   ; transporte
	ld (ix+004h),a		;06d6   ; transporte
	ret			;06d9
o_sin_transporte:
	ld (ix+004h),000h		;06da   ; el transporte
	ret			;06de
o_escribe:
	ld c,a			;06df   ; escribe en cualquier byte de la ficha
	push ix		;06e0   ; la ficha de la voz
	pop hl			;06e2
	add hl,bc			;06e3   ; el byte que diga
	inc de			;06e4   ; tal cual
	ld a,(de)			;06e5
	ld (hl),a			;06e6
	ret			;06e7
o_ruido_paso:
	ld (ix+01ch),a		;06e8   ; cuanto cambia el ruido
	ret			;06eb
o_ruido:
	and a			;06ec
	jr z,o_ruido2		;06ed   ; 0 lo deja a cero
	add a,(ix+01dh)		;06ef   ; el ruido
	and 01fh		;06f2   ; cinco bits de ruido
o_ruido2:		; Se guarda
	ld (ix+01dh),a		;06f4   ; meta del tono, byte alto, o el ruido
	ret			;06f7
o_marcas:		; 0x90: tono, ruido y demas
	ld (ix+000h),a		;06f8   ; el temblor propio de la voz
	ret			;06fb
orden_volumen_arriba_o_abajo:
	ld c,(ix+001h)		;06fc   ; volumen
	and a			;06ff   ; hacia abajo?
	jp p,o_volumen_mas		;0700   ; hacia arriba
	add a,c			;0703   ; + n (negativo)
	jr c,orden_volumen		;0704   ; no baja de cero
	ld (ix+001h),000h		;0706   ; el volumen
	ret			;070a
o_volumen_mas:
	add a,c			;070b
	cp 010h		;070c   ; quince es lo mas
	jr c,orden_volumen		;070e   ; quince como mucho
	ld a,00fh		;0710
orden_volumen:
	ld (ix+001h),a		;0712   ; volumen
	ret			;0715
orden_para:
	ld b,a			;0716   ; un sonido pedido por la musica
	ld a,(03d02h)		;0717   ; sonido que pide una partitura
	and a			;071a   ; libre?
	jr nz,segundo_pedido		;071b
	ld a,b			;071d
	ld (03d02h),a		;071e   ; sonido que pide una partitura
	ret			;0721
segundo_pedido:		; Si ya hay un sonido pedido, este va al otro hueco
	ld a,(03d03h)		;0722   ; otro sonido que pide una partitura
	and a			;0725   ; libre?
	jr nz,ya_pedido		;0726   ; no: se pierde
	ld a,b			;0728
	ld (03d03h),a		;0729   ; otro sonido que pide una partitura
ya_pedido:
	ret			;072c
orden_avisa_al_juego:
	ld hl,03d00h		;072d   ; sin uso conocido: solo se escribe
	or (hl)			;0730
	ld (hl),a			;0731   ; lo mira el programa de la partida
	ret			;0732
orden_transporte_segun_la_vuelta:
	sub (ix+010h)		;0733   ; de una lista, segun la vuelta
	ld c,a			;0736
	inc de			;0737   ; al parametro
	ld a,(de)			;0738
	ld l,a			;0739
	inc de			;073a   ; al parametro
	ld a,(de)			;073b
	ld h,a			;073c
	add hl,bc			;073d   ; transporta segun la vuelta que lleve
	ld a,(hl)			;073e
	add a,(ix+004h)		;073f   ; suma a lo que ya se transporta
	ld (ix+004h),a		;0742   ; transporte
	ret			;0745
orden_volumen_que_cambia:
	ld c,(ix+00bh)		;0746   ; avisos de la voz
	res 1,c		;0749   ; ni ha llegado ni baja
	res 4,c		;074b   ; bit 7 del dato: en vez de bajar, sube
	and a			;074d   ; bit 7?
	jp p,o_baja_volumen_ya		;074e   ; hacia arriba
	set 4,c		;0751   ; hacia abajo
o_baja_volumen_ya:
	and 00fh		;0753   ; hasta donde
	ld (ix+01ah),a		;0755   ; hasta que volumen
	inc de			;0758   ; al parametro
	ld a,(de)			;0759
	ld (ix+018h),a		;075a   ; lo deprisa que cambia el volumen
	ld (ix+019h),b		;075d   ; cuenta del volumen
	set 5,c		;0760   ; en marcha
	and a			;0762   ; velocidad 0?
	jr nz,o_baja_marca		;0763   ; lo deprisa que va; cero, parado
	res 5,c		;0765   ; si: sin rampa
o_baja_marca:		; Con paso 0, ya no
	ld (ix+00bh),c		;0767   ; avisos de la voz
	ret			;076a
orden_tono_que_cambia:
	ld b,(ix+00bh)		;076b   ; avisos de la voz
	res 6,b		;076e   ; hacia arriba
	and a			;0770   ; bit 7?
	jp p,o_desliza_paso		;0771   ; o_desliza_paso: El paso; con 0, no desliza
	set 6,b		;0774   ; hacia abajo
o_desliza_paso:		; El paso; con 0, no desliza
	set 7,b		;0776   ; en marcha
	and 07fh		;0778   ; la velocidad
	jr z,o_desliza_no		;077a   ; cero: se para
	ld (ix+020h),a		;077c   ; paso del deslizamiento
o_desliza_guarda:		; Lo apunta
	ld (ix+00bh),b		;077f   ; avisos de la voz
	ret			;0782
o_desliza_no:		; Ya no
	res 7,b		;0783   ; parado
	jr o_desliza_guarda		;0785   ; o_desliza_guarda: Lo apunta
orden_salta_si_llego_el_volumen:
	bit 1,(ix+00bh)		;0787   ; avisos de la voz
	jp z,salta_en_la_partitura		;078b   ; aun no
	inc de			;078e   ; ya: sigue adelante
	ret			;078f
orden_salta_si_ya_sonaba:
	bit 2,(ix+00ch)		;0790   ; mas avisos
	jp nz,salta_en_la_partitura		;0794   ; ya sonaba
	inc de			;0797   ; si no, adelante
	ret			;0798
orden_salta_si_hay_fm:
	ld a,(03d5fh)		;0799   ; que chip hay
	and a			;079c
	ld a,(de)			;079d
	jp m,salta_en_la_partitura		;079e   ; salta si hay FM
	inc de			;07a1   ; se salta la direccion
	ret			;07a2
orden_salta_si_no_hay_fm:
	ld a,(03d5fh)		;07a3   ; que chip hay
	and a			;07a6
	ld a,(de)			;07a7
	jp p,salta_en_la_partitura		;07a8   ; salta si no lo hay
	inc de			;07ab   ; se salta la direccion
	ret			;07ac
orden_salta_si_hay_msx_audio:
	ld a,(03d5fh)		;07ad   ; que chip hay
	bit 5,a		;07b0   ; MSX-AUDIO
	jp nz,salta_en_la_partitura		;07b2   ; hay MSX-AUDIO
	inc de			;07b5   ; si: sigue
	ret			;07b6
orden_rapidez:
	ld (ix+005h),a		;07b7   ; lo deprisa que va
	ret			;07ba
orden_nota_ligada:
	ld a,(ix+000h)		;07bb   ; a que da: 0 tono, 1 ruido, 7 en uso
	xor 010h		;07be   ; el bit 4, al reves
	ld (ix+000h),a		;07c0   ; a que da: 0 tono, 1 ruido, 7 en uso
	dec de			;07c3   ; sin parametro
	ret			;07c4
orden_llama_a_un_trozo:
	ld c,a			;07c5   ; el byte bajo
	inc de			;07c6   ; a donde
	ld a,(de)			;07c7   ; el alto
	ld (ix+026h),e		;07c8   ; donde volver
	ld (ix+027h),d		;07cb   ; +0x27 por donde seguir, byte alto
	ld e,c			;07ce
	ld d,a			;07cf
	dec de			;07d0   ; uno antes
	ret			;07d1
orden_vuelve:		; 0x9B: vuelve de la subrutina
	ld e,(ix+026h)		;07d2   ; +0x26 por donde seguir, byte bajo
	ld d,(ix+027h)		;07d5   ; +0x27 por donde seguir, byte alto
	ret			;07d8
orden_canal:		; 0x98 n: el canal del chip (+06) = n
	ld (ix+006h),a		;07d9   ; +0x06 su voz
	ret			;07dc
o_corte:		; 0x9D: cuando se corta la nota
	ld (ix+015h),a		;07dd   ; +0x15 cuando se corta
	ret			;07e0
orden_fundido:		; 0x9F c v s g: fundido de los canales de c (bits 4-7 el primero, 0-3 cuantos mas) hasta v (bit 7 hacia abajo) a la velocidad s, desde g (si no es negativo); 0x9F 0xFF lo quita
	ld hl,03d04h		;07e1   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	cp 0ffh		;07e4   ; FF: volumen general, entero
	jr nz,o_funde_pon		;07e6   ; o_funde_pon: Volumen de llegada, sentido y rapidez
volumen_general_a_tope:
	res 5,(hl)		;07e8   ; volumen general, a tope
	ld a,00fh		;07ea   ; el volumen general, al maximo
	ld (03d18h),a		;07ec   ; volumen general
	ld bc,00028h		;07ef
	ld hl,03d6dh		;07f2
	ld a,00dh		;07f5
desmarca_una_voz:
	res 3,(hl)		;07f7   ; sin el fundido
	add hl,bc			;07f9
	dec a			;07fa
	jr nz,desmarca_una_voz		;07fb
	ret			;07fd
o_funde_pon:		; Volumen de llegada, sentido y rapidez
	ld c,a			;07fe
	inc de			;07ff   ; al parametro
	ld a,(de)			;0800
	ld b,a			;0801
	and 00fh		;0802   ; hasta donde
	ld (03d17h),a		;0804   ; hasta que volumen general
	res 4,(hl)		;0807
	set 5,(hl)		;0809   ; en marcha
	bit 7,b		;080b   ; el bit 7: hacia arriba
	jr z,cambia_el_general		;080d
	set 4,(hl)		;080f
cambia_el_general:
	sub a			;0811
	ld (03d16h),a		;0812   ; cuenta del volumen general
	inc de			;0815   ; al parametro
	ld a,(de)			;0816
	ld (03d15h),a		;0817   ; lo deprisa que cambia el volumen general
	inc de			;081a   ; al parametro
	ld a,(de)			;081b
	and a			;081c
	jp m,marca_las_voces		;081d   ; desde el volumen que haya
	ld (03d18h),a		;0820   ; volumen general
marca_las_voces:
	push de			;0823
	ld a,c			;0824
	and 00fh		;0825   ; el nibble bajo: cuantas mas detras
	ld b,a			;0827
	ld a,c			;0828
	rrca			;0829   ; y desde cual
	rrca			;082a
	rrca			;082b
	and 01eh		;082c   ; el alto: desde cual
	ld e,a			;082e   ; DE = A
	ld d,000h		;082f
	ld hl,0112dh		;0831   ; donde esta la ficha de cada una de las catorce voces
	add hl,de			;0834
	ld e,(hl)			;0835   ; DE = la palabra de (HL)
	inc hl			;0836
	ld d,(hl)			;0837   ; cuantas voces, o cero si es una rutina
	ld hl,0000bh		;0838   ; la mitad de atras de la ficha, donde van los avisos
	add hl,de			;083b
	ld de,00028h		;083c   ; 0x28
marca_una:
	set 3,(hl)		;083f   ; con el fundido
	add hl,de			;0841   ; el siguiente
	dec b			;0842
	jp p,marca_una		;0843   ; todos
	pop de			;0846
	ret			;0847
orden_desafina_el_tono:
	add a,(ix+021h)		;0848   ; desafina
	ld (ix+021h),a		;084b   ; desafina
	ret			;084e
orden_dobla_la_voz:
	and a			;084f
	jr nz,o_doble_pon		;0850   ; la quita
	res 0,(ix+00bh)		;0852   ; avisos de la voz
	ret			;0856
o_doble_pon:		; Donde estan sus cuatro bytes
	set 0,(ix+00bh)		;0857   ; avisos de la voz
	ld (ix+022h),e		;085b   ; la voz doblada, byte bajo
	ld (ix+023h),d		;085e   ; la voz doblada, byte alto
	inc de			;0861   ; saltados
	inc de			;0862
	inc de			;0863
	ret			;0864
o_instrumento:		; 0xA3: el instrumento de FM
	ld hl,03d5fh		;0865   ; que chip hay
	bit 7,(hl)		;0868   ; hay FM
	ret p			;086a   ; sin FM no hay ritmo
	cp 006h		;086b   ; seis: lo quita
	jr z,o_modo_seis		;086d   ; o_modo_seis: De vuelta a seis canales y tambores
	bit 6,(hl)		;086f   ; sin tambores
	ret nz			;0871   ; ya esta quitado
	set 6,(hl)		;0872   ; sin tambores
	ld c,016h		;0874   ; las tres ultimas, para notas
	ld a,0ffh		;0876
	ld (03d3ah),a		;0878
	ld (03d3bh),a		;087b
	ld (03d3ch),a		;087e
	bit 5,(hl)		;0881   ; en el MSX-AUDIO son otros registros
	jr z,orden_sin_ritmo		;0883
	ld c,0a6h		;0885   ; 0xA6: los suyos
orden_sin_ritmo:
	push de			;0887   ; las tres voces de ritmo
	ld de,03d4eh		;0888
	ld hl,03d57h		;088b
	ld b,003h		;088e   ; tres voces
	call un_tono_a_cero		;0890   ; sus tres teclas sueltas
	pop de			;0893
	sub a			;0894
	ld (03d46h),a		;0895   ; tambores que suenan
	ret			;0898
o_modo_seis:		; De vuelta a seis canales y tambores
	bit 6,(hl)		;0899   ; con percusion ya?
	ret z			;089b   ; ya estaba puesto
	res 6,(hl)		;089c   ; con percusion
	push de			;089e
	call prepara_el_ritmo		;089f   ; otra vez los tonos de los tambores
	pop de			;08a2
	ld a,020h		;08a3   ; que suene
	ld (03d46h),a		;08a5   ; tambores que suenan
	ret			;08a8
orden_instrumento_de_fm:
	ld hl,03d5fh		;08a9   ; que chip hay
	bit 7,(hl)		;08ac   ; hay FM
	jr z,o_instrumento_fin		;08ae   ; o_instrumento_fin: Sin FM no se toca
	ld (ix+009h),a		;08b0   ; instrumento de FM
o_instrumento_fin:		; Sin FM no se toca
	ret			;08b3
o_tambor:		; 0xA4: el tambor
	ld (ix+00ah),a		;08b4   ; +0x0A octava o tambor
	ret			;08b7
o_solo_fm:		; 0xA5: con FM, se salta la orden siguiente
	ld a,(03d5fh)		;08b8   ; que chip hay
	and a			;08bb
	jp p,o_no_salta		;08bc   ; salta un dato segun el chip
o_salta_una:		; Un byte mas
	inc de			;08bf
	ret			;08c0
o_no_salta:		; Ninguno
	dec de			;08c1   ; no se la salta
	ret			;08c2
orden_sobra_un_byte_si_hay_fm:
	ld a,(03d5fh)		;08c3   ; que chip hay
	and a			;08c6
	jp p,o_salta_una		;08c7   ; o_salta_una: Un byte mas
	jr o_no_salta		;08ca   ; o_no_salta: Ninguno
o_si_canal:		; 0xA7: salta si la voz esta en ese canal
	cp (ix+006h)		;08cc   ; salta segun la nota que toque
	jr z,no_salta		;08cf   ; si es su voz
	inc de			;08d1   ; no: saltados
	inc de			;08d2
no_salta:
	ret			;08d3
orden_salta_canal:		; 0xA8 n nn nn: salta si va por el canal n del chip
	inc de			;08d4   ; el dato es cuantas vueltas quedan
	cp (ix+006h)		;08d5   ; +0x06 su voz
	ld a,(de)			;08d8
	jp z,salta_en_la_partitura		;08d9   ; o_salta: 0x80: sigue en otra direccion
	inc de			;08dc   ; no: sigue
	ret			;08dd
orden_envolvente_psg:		; 0xA9 f pp pp: la envolvente del PSG con la forma f y el periodo pp; 0xA9 0 e: la quita y pone la envolvente e
	and a			;08de
	jp z,o_forma_no		;08df   ; instrumento dibujado a mano
	ld (ix+002h),a		;08e2   ; envolvente
	set 4,(ix+001h)		;08e5   ; volumen
	inc de			;08e9
	ld a,(de)			;08ea   ; donde estan sus volumenes
	ld (ix+024h),a		;08eb   ; instrumento ya puesto
	inc de			;08ee
	ld a,(de)			;08ef
	ld (ix+025h),a		;08f0   ; vuelta que lleva la repeticion
	ret			;08f3
o_forma_no:		; Vuelve a la envolvente del programa
	res 4,(ix+001h)		;08f4   ; envolvente de la tabla
	inc de			;08f8
	ld a,(de)			;08f9   ; la de la tabla
	ld (ix+002h),a		;08fa   ; envolvente
	inc de			;08fd
	ret			;08fe
repite_nota:		; 0xDE-0xFF: la misma nota otra vez; el byte es ya su duracion
	ld a,(ix+013h)		;08ff   ; la nota de antes
	jp nota_pon		;0902   ; sin avanzar: el byte es la duracion
instrumento_nota:
	cp 0deh		;0905   ; 0xDE en adelante...
	jp nc,repite_nota		;0907   ; ... repetir
	sub 0c0h		;090a
	jr c,repite_nota		;090c   ; (no pasa)
	add a,a			;090e
	add a,a			;090f
	add a,a			;0910
	ld c,a			;0911
	ld b,000h		;0912   ; empieza a contar
	ld a,(ix+009h)		;0914   ; el instrumento FM
	and a			;0917   ; 0: el PSG
	jr z,tambor_psg		;0918   ; tambor_psg: En el PSG: envolvente, deslizado y ruido
	ld hl,0142bh		;091a
	jp lee_el_instrumento		;091d   ; periodo_lee: De la tabla
tambor_psg:		; En el PSG: envolvente, deslizado y ruido
	ld hl,013fbh		;0920
lee_el_instrumento:
	add hl,bc			;0923   ; la nota
	ld a,(hl)			;0924   ; volumen
	ld (ix+009h),a		;0925   ; instrumento de FM
	inc hl			;0928   ; byte 1
	ld a,(hl)			;0929   ; envolvente
	ld (ix+002h),a		;092a   ; envolvente
	inc hl			;092d   ; byte 2
	ld a,(hl)			;092e   ; temblor
	ld c,a			;092f   ; nibble y tres bits
	inc hl			;0930   ; byte 3
	ld a,(hl)			;0931
	ld b,a			;0932
	and 01fh		;0933   ; cinco bits: el ruido o la octava
	ld (ix+01dh),a		;0935   ; meta del tono, byte alto, o el ruido
	ld (ix+00ah),a		;0938   ; octava o tambor
	ld a,b			;093b   ; tono, ruido o los dos
	and 060h		;093c   ; y dos: a que da
	rlca			;093e   ; ... a los bits 0-1
	rlca			;093f
	rlca			;0940
	ld b,a			;0941
	ld a,(ix+000h)		;0942   ; a que da: 0 tono, 1 ruido, 7 en uso
	and 0fch		;0945   ; sin tono ni ruido
	or b			;0947   ; + los suyos
	ld (ix+000h),a		;0948   ; a que da: 0 tono, 1 ruido, 7 en uso
	bit 7,(hl)		;094b   ; bit 7: el tono se desliza
	jr nz,instrumento_sin_barrido		;094d
	res 7,(ix+00bh)		;094f   ; avisos de la voz
	jp tambor_vibra		;0953   ; tambor_vibra: Su vibrato
instrumento_sin_barrido:
	ld a,c			;0956   ; con esa rapidez
	call orden_tono_que_cambia		;0957   ; o_desliza: 0x94: desliza el tono
	ld c,000h		;095a   ; sin vibrato
tambor_vibra:		; Su vibrato
	ld (ix+003h),c		;095c   ; temblor
	inc hl			;095f   ; byte 4
	ld a,(hl)			;0960   ; su nota
es_una_nota:
	inc de			;0961   ; el byte siguiente: la duracion
nota_pon:		; La apunta
	ex af,af'			;0962   ; la nota, aparte
	ld a,(ix+013h)		;0963   ; la nota
	and a			;0966   ; silencio?
	ex af,af'			;0967   ; la nueva otra vez (y en la otra, si la de antes era silencio)
	ld (ix+013h),a		;0968   ; la nota
	call tono_de_la_nota		;096b   ; el tono que le toca
	ld a,(ix+013h)		;096e   ; la nota
	and a			;0971   ; silencio?
	jr z,pon_su_tono		;0972   ; no habia ninguna sonando
	bit 0,(ix+00ch)		;0974   ; mas avisos
	jr z,pon_su_tono		;0978   ; va de golpe
	ld (ix+01dh),b		;097a   ; meta del tono, byte alto, o el ruido
	ld (ix+01ch),c		;097d   ; meta del tono, byte bajo
	ex af,af'			;0980   ; la de antes era silencio?
	jp z,nota_nueva		;0981   ; si: de golpe
	ex af,af'			;0984
	jp cuanto_dura_2		;0985   ; se queda como meta
nota_nueva:
	ex af,af'			;0988
pon_su_tono:
	ld (ix+017h),b		;0989   ; periodo, byte alto
	ld (ix+016h),c		;098c   ; periodo, byte bajo
cuanto_dura_2:
	ld a,(de)			;098f   ; el byte siguiente
	sub 0efh		;0990   ; 0xEF?
	jp c,mira_la_duracion		;0992   ; menos: 0xDE-0xEE
	jp nz,nota_tabla		;0995   ; nota_tabla: 0xE1 en adelante: una de las de la tabla
	inc de			;0998   ; al parametro
	ld a,(de)			;0999   ; ... lo que diga el byte siguiente
	jp cuanto_dura		;099a   ; nota_dura: La lee
nota_tabla:		; 0xE1 en adelante: una de las de la tabla
	ld hl,0145ah		;099d
	ld c,a			;09a0   ; 0xF0-0xFF: la de la tabla
	ld b,000h		;09a1
	add hl,bc			;09a3
	ld a,(hl)			;09a4
cuanto_dura:
	inc de			;09a5
	ld (ix+015h),a		;09a6   ; cuando se corta
	ex de,hl			;09a9
	add a,(hl)			;09aa   ; + el byte siguiente: lo que calla
	ex de,hl			;09ab
	ld (ix+00eh),a		;09ac   ; cuadros de la nota
	inc de			;09af   ; ya no hay mas de esta nota
	jp empieza_la_nota		;09b0   ; empieza la nota
mira_la_duracion:
	sub 0efh		;09b3   ; - 0xDE
	jr z,duracion_en_cuadros		;09b5   ; uno solo: la duracion viene detras
	jp nc,duracion_de_la_tabla_2		;09b7   ; 0xDF-0xEE: la de la tabla
	jp empieza_la_nota		;09ba   ; menos: la misma duracion de antes (el byte es lo siguiente)
duracion_en_cuadros:
	inc de			;09bd   ; al parametro
	ld a,(de)			;09be   ; ... lo que diga el byte siguiente
	jp cuanto_dura_3		;09bf   ; nota_dura: La lee
duracion_de_la_tabla_2:
	ld hl,0145ah		;09c2
	ld c,a			;09c5   ; 0xF0-0xFF: la de la tabla
	ld b,000h		;09c6
	add hl,bc			;09c8
	ld a,(hl)			;09c9
cuanto_dura_3:
	inc de			;09ca
	ld (ix+00eh),a		;09cb   ; cuadros de la nota
empieza_la_nota:
	ld hl,03d04h		;09ce   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	sub a			;09d1
	ld (ix+00dh),a		;09d2   ; la nota empieza
	ld (ix+01fh),a		;09d5   ; y el vibrato
	ex af,af'			;09d8   ; la de antes era silencio?
	jr z,nota_nueva_2		;09d9   ; si: golpe
	bit 4,(ix+000h)		;09db   ; a que da: 0 tono, 1 ruido, 7 en uso
	jr nz,sigue_desde_aqui		;09df   ; nota_guarda: Por donde sigue la partitura
nota_nueva_2:		; Desde el principio
	ld (ix+01eh),000h		;09e1   ; por donde va la envolvente
	set 2,(ix+00bh)		;09e5   ; avisos de la voz
	set 6,(hl)		;09e9   ; bit 6: golpe en este cuadro
sigue_desde_aqui:
	res 1,(ix+00ch)		;09eb   ; mas avisos
	set 7,(hl)		;09ef   ; bit 7: nota nueva en este cuadro
	ld (ix+008h),d		;09f1   ; la partitura, byte alto
	ld (ix+007h),e		;09f4   ; la partitura, byte bajo
	exx			;09f7   ; cambia de registros
	ld d,(ix+000h)		;09f8   ; a que da: 0 tono, 1 ruido, 7 en uso
	ld e,(ix+00bh)		;09fb   ; avisos de la voz
	ld c,(ix+00ch)		;09fe   ; mas avisos
	exx			;0a01   ; cambia de registros
	ret			;0a02
tono_de_la_nota:
	ld bc,00000h		;0a03   ; silencio: 0
	and a			;0a06
	ret z			;0a07   ; sin nota, silencio
	bit 3,(ix+000h)		;0a08   ; a que da: 0 tono, 1 ruido, 7 en uso
	jr nz,ruido		;0a0c   ; es un ruido
	add a,(ix+004h)		;0a0e   ; transporte
	add a,a			;0a11   ; dos bytes por nota
	ld c,a			;0a12
	ld a,(ix+009h)		;0a13   ; instrumento de FM
	and a			;0a16   ; 0: PSG
	jr z,periodo_psg		;0a17   ; las del PSG
	ld hl,01147h		;0a19
	jp lee_el_instrumento_2		;0a1c   ; periodo_lee: De la tabla
periodo_psg:		; PSG
	ld hl,01207h		;0a1f   ; sin FM
lee_el_instrumento_2:
	add hl,bc			;0a22   ; la nota
	ld c,(hl)			;0a23
	inc hl			;0a24
	ld b,(hl)			;0a25
	ld a,(ix+021h)		;0a26   ; desafina
	and a			;0a29
	ret z			;0a2a   ; afinada
	ld h,000h		;0a2b   ; un poco mas arriba o mas abajo
	jp p,periodo_desafina		;0a2d   ; periodo_desafina: El desafinado, con signo
	dec h			;0a30   ; negativa: H = 0xFF
periodo_desafina:		; El desafinado, con signo
	ld l,a			;0a31
	add hl,bc			;0a32   ; + la frecuencia
	ld c,l			;0a33   ; con eso
	ld b,h			;0a34
	ret			;0a35
ruido:
	ld c,a			;0a36   ; C = la nota
	add a,(ix+004h)		;0a37   ; transporte
	dec a			;0a3a   ; la nota es el periodo del ruido
	ld (ix+01dh),a		;0a3b   ; meta del tono, byte alto, o el ruido
	ret			;0a3e
envolvente_del_volumen:
	ld hl,014f6h		;0a3f
	ld c,a			;0a42
	ld b,000h		;0a43
	add hl,bc			;0a45
	ld e,(hl)			;0a46   ; la envolvente
	inc hl			;0a47
	ld d,(hl)			;0a48   ; el alto
	ex de,hl			;0a49   ; por donde va
	ld c,(ix+01eh)		;0a4a   ; por donde va la envolvente
	add hl,bc			;0a4d   ; el punto que toca
	ld a,(hl)			;0a4e
	and a			;0a4f
	jp p,env_paso		;0a50   ; es un volumen
	cp 080h		;0a53   ; 80: se queda en el ultimo
	jr nz,env_orden		;0a55   ; env_orden: 0x81 a 0x84: ordenes
	dec hl			;0a57   ; se queda...
	ld a,(hl)			;0a58   ; ... en el de antes, sin avanzar
	jp env_suma		;0a59   ; env_suma: Mas el volumen de la voz, sin pasar de cero
env_orden:		; 0x81 a 0x84: ordenes
	call orden_de_la_envolvente		;0a5c   ; 81 a 84: ordenes
env_paso:		; Un paso mas
	inc c			;0a5f   ; el paso siguiente
	ld (ix+01eh),c		;0a60   ; por donde va la envolvente
env_suma:		; Mas el volumen de la voz, sin pasar de cero
	add a,(ix+001h)		;0a63   ; volumen
	sub 00fh		;0a66   ; quince es el maximo
	jp nc,volumen_calculado		;0a68   ; env_guarda: El volumen de la voz
	sub a			;0a6b   ; menos de 0: 0
volumen_calculado:
	ld (03d61h),a		;0a6c   ; volumen de ahora
	ret			;0a6f
orden_de_la_envolvente:
	cp 081h		;0a70   ; 0x81?
	jp nz,curva_vuelve		;0a72   ; 81: vuelve atras
curva_salta:		; 0x81: al punto que diga el byte siguiente
	inc hl			;0a75   ; a donde
	ld a,c			;0a76   ; el paso
	ld c,(hl)			;0a77
	sbc hl,bc		;0a78   ; tantos
	sub c			;0a7a   ; y se queda alli
	ld c,a			;0a7b
	dec hl			;0a7c
	ld a,(hl)			;0a7d
	ret			;0a7e
curva_vuelve:		; 0x82: al principio
	cp 082h		;0a7f
	jp nz,curva_espera		;0a81   ; 82: al principio
	sbc hl,bc		;0a84   ; al principio
	ld a,(hl)			;0a86   ; el primero
	ld c,000h		;0a87   ; paso 0
	ret			;0a89
curva_espera:		; 0x83: se queda hasta que se suelte la nota
	cp 083h		;0a8a   ; 0x83?
	jp nz,curva_repite		;0a8c   ; 83: espera a que se suelte la nota
	exx			;0a8f   ; al otro juego de registros: los avisos
	bit 2,e		;0a90   ; ¿nota soltada?
	exx			;0a92
	jr z,curva_suelta		;0a93   ; ya la ha soltado
	dec hl			;0a95   ; el ultimo que hubo
	ld a,(hl)			;0a96
	dec c			;0a97
	ret			;0a98
curva_suelta:		; Ya soltada: sigue
	inc c			;0a99   ; y pasa al siguiente
	inc hl			;0a9a
	ld a,(hl)			;0a9b
	ret			;0a9c
curva_repite:		; 0x84: salta mientras no se suelte
	exx			;0a9d   ; al otro juego de registros: los avisos
	bit 2,e		;0a9e   ; ¿nota soltada?
	exx			;0aa0
	jr nz,curva_salta		;0aa1   ; 84: vuelta mientras no la suelte
	inc c			;0aa3   ; y si no, adelante
	inc c			;0aa4
	inc hl			;0aa5
	inc hl			;0aa6
	ld a,(hl)			;0aa7
	ret			;0aa8
envolvente_del_tono:
	ld hl,01469h		;0aa9
	ld c,a			;0aac
	ld b,000h		;0aad
	add hl,bc			;0aaf
	ld e,(hl)			;0ab0   ; el vibrato
	inc hl			;0ab1
	ld d,(hl)			;0ab2   ; el alto
	ex de,hl			;0ab3   ; por donde va
	ld c,(ix+01fh)		;0ab4   ; por donde va el temblor
	add hl,bc			;0ab7
	ld a,(hl)			;0ab8
	and a			;0ab9
	jp p,vib_paso		;0aba   ; es un numero
	cp 085h		;0abd   ; 0x81-0x84?
	jp nc,vib_paso		;0abf   ; tambien
	call orden_de_la_envolvente		;0ac2   ; orden_curva: Ordenes de las envolventes y los vibratos
vib_paso:		; Un paso mas
	inc c			;0ac5   ; el paso siguiente
	ld (ix+01fh),c		;0ac6   ; por donde va el temblor
	ld e,(ix+003h)		;0ac9   ; temblor
	bit 7,e		;0acc   ; bit 7: al reves
	jp z,vib_suma		;0ace   ; bit 7: al reves
	cpl			;0ad1   ; si: al reves
	inc a			;0ad2
vib_suma:		; Se resta del periodo
	and a			;0ad3
	ret z			;0ad4   ; no cambia
	ld b,000h		;0ad5   ; BC = con signo
	ld c,a			;0ad7
	jp p,vib_pon		;0ad8   ; con signo
	dec b			;0adb   ; con signo
vib_pon:		; Lo apunta
	ld l,(ix+016h)		;0adc   ; periodo, byte bajo
	ld h,(ix+017h)		;0adf   ; periodo, byte alto
	ld a,h			;0ae2
	or l			;0ae3
	ret z			;0ae4   ; no suena
	ld a,h			;0ae5   ; temblor: el tono que pide
	sbc hl,bc		;0ae6   ; - el desplazamiento
	bit 6,e		;0ae8   ; sin cambiar el byte alto?
	jp z,tono_calculado		;0aea   ; en el FM el byte alto lleva la octava
	cp h			;0aed   ; cambio?
	jr z,tono_calculado		;0aee   ; no ha saltado
	bit 7,b		;0af0   ; se paso hacia abajo?
	jr z,vibrato_por_abajo		;0af2
	ld (ix+016h),0ffh		;0af4   ; periodo, byte bajo
	ret			;0af8   ; no se sale de la octava
vibrato_por_abajo:
	ld (ix+016h),000h		;0af9   ; periodo, byte bajo
	ret			;0afd
tono_calculado:
	ld (ix+016h),l		;0afe   ; periodo, byte bajo
	ld (ix+017h),h		;0b01   ; periodo, byte alto
	ret			;0b04
desliza_hasta_la_nota:
	ld h,(ix+017h)		;0b05   ; periodo, byte alto
	ld l,(ix+016h)		;0b08   ; periodo, byte bajo
	ld a,l			;0b0b   ; ¿HL = 0?
	or h			;0b0c
	ret z			;0b0d   ; no suena
	ld b,(ix+01dh)		;0b0e   ; meta del tono, byte alto, o el ruido
	ld c,(ix+01ch)		;0b11   ; meta del tono, byte bajo
	ld a,(ix+009h)		;0b14   ; instrumento de FM
	and a			;0b17
	jp nz,desliza_en_los_de_fm		;0b18   ; en FM se compara la octava aparte
	push hl			;0b1b
	sbc hl,bc		;0b1c
	pop hl			;0b1e
	ret z			;0b1f   ; ya esta
	jr c,portamento_mas		;0b20   ; portamento_mas: PSG, hacia arriba
	ld a,l			;0b22
	sub (ix+020h)		;0b23   ; +0x20 paso del deslizamiento
	ld l,a			;0b26
	jr nc,portamento_menos		;0b27   ; portamento_menos: Sin pasarse
	dec h			;0b29
	jp portamento_menos		;0b2a   ; portamento_menos: Sin pasarse
portamento_mas:		; PSG, hacia arriba
	ld a,l			;0b2d   ; sube el periodo poco a poco
	add a,(ix+020h)		;0b2e   ; +0x20 paso del deslizamiento
	ld l,a			;0b31
	jr nc,sube_un_paso		;0b32   ; sube
	inc h			;0b34
sube_un_paso:
	push hl			;0b35   ; se paso?
	and a			;0b36
	sbc hl,bc		;0b37   ; ya ha llegado?
	pop hl			;0b39
	jr z,portamento_guarda		;0b3a   ; ha llegado
	jr c,portamento_guarda		;0b3c   ; portamento_guarda: Lo apunta
portamento_llega:		; Ya: justo en la nota
	ld (ix+017h),b		;0b3e   ; periodo, byte alto
	ld (ix+016h),c		;0b41   ; periodo, byte bajo
	ret			;0b44
portamento_menos:		; Sin pasarse
	push hl			;0b45   ; se paso?
	and a			;0b46
	sbc hl,bc		;0b47
	pop hl			;0b49
	jr c,portamento_llega		;0b4a   ; se ha pasado
portamento_guarda:		; Lo apunta
	ld (ix+017h),h		;0b4c   ; periodo, byte alto
	ld (ix+016h),l		;0b4f   ; periodo, byte bajo
ya_ha_llegado:
	ret			;0b52
desliza_en_los_de_fm:
	ld a,h			;0b53   ; FM: el mismo bloque?
	cp b			;0b54
	jr nz,portamento_octava		;0b55   ; otra octava
	ld a,l			;0b57   ; el byte bajo
	cp c			;0b58   ; el mismo?
	jr z,ya_ha_llegado		;0b59   ; ya ha llegado
	jr c,fm_sube		;0b5b
	sub (ix+020h)		;0b5d   ; paso del deslizamiento
	jr c,fm_ha_llegado		;0b60
fm_baja:
	cp c			;0b62
	jr nc,fm_apunta		;0b63   ; aun no
fm_ha_llegado:
	ld (ix+016h),c		;0b65   ; periodo, byte bajo
	ret			;0b68
fm_sube:
	add a,(ix+020h)		;0b69   ; paso del deslizamiento
	jr c,fm_ha_llegado		;0b6c
fm_mira_si_ha_llegado:
	cp c			;0b6e
	jr nc,fm_ha_llegado		;0b6f   ; aun no
fm_apunta:
	ld (ix+016h),a		;0b71   ; periodo, byte bajo
	ret			;0b74
portamento_octava:		; De otra octava: suma o resta y, al pasar de 256, cambia de octava
	ld a,l			;0b75
	jr c,fm_octava_arriba		;0b76   ; hacia arriba
	sub (ix+020h)		;0b78   ; paso del deslizamiento
	jr z,fm_octava_abajo		;0b7b
	jr nc,fm_apunta		;0b7d   ; sin salir del byte
fm_octava_abajo:
	sub 001h		;0b7f   ; una octava menos
	ld l,a			;0b81
	dec h			;0b82   ; una octava menos
	dec h			;0b83   ; ... (H - 2)
	ld (ix+017h),h		;0b84   ; periodo, byte alto
	ld a,h			;0b87
	cp b			;0b88
	jr nz,fm_apunta_lo_bajo		;0b89   ; todavia no es la suya
	ld a,l			;0b8b   ; si: comparar el byte bajo
	jp fm_baja		;0b8c   ; fm baja
fm_octava_arriba:
	add a,(ix+020h)		;0b8f   ; paso del deslizamiento
	jr nc,fm_apunta		;0b92   ; no se sale de la octava
	inc a			;0b94   ; una octava mas
	ld l,a			;0b95
	inc h			;0b96   ; una octava mas
	inc h			;0b97   ; ... (H + 2)
	ld (ix+017h),h		;0b98   ; periodo, byte alto
	ld a,h			;0b9b   ; el del destino?
	cp b			;0b9c
	ld a,l			;0b9d
	jr z,fm_mira_si_ha_llegado		;0b9e   ; ya es la suya
fm_apunta_lo_bajo:
	ld (ix+016h),l		;0ba0   ; periodo, byte bajo
	ret			;0ba3
cambia_el_ruido:
	ld a,(ix+01ch)		;0ba4   ; meta del tono, byte bajo
	and a			;0ba7
	ret z			;0ba8
	jp m,ruido_tono		;0ba9   ; ruido_tono: Negativo: sale del propio tono
	add a,(ix+01dh)		;0bac   ; meta del tono, byte alto, o el ruido
	ld (ix+01dh),a		;0baf   ; meta del tono, byte alto, o el ruido
	ret			;0bb2
ruido_tono:		; Negativo: sale del propio tono
	ld a,(ix+016h)		;0bb3   ; periodo, byte bajo
	rrca			;0bb6
	rrca			;0bb7
	and 01fh		;0bb8   ; el tono hace de ruido
	ld (ix+01dh),a		;0bba   ; meta del tono, byte alto, o el ruido
	ret			;0bbd
calla_el_psg:
	ld a,0b8h		;0bbe   ; todo cerrado
	ld (03d0ch),a		;0bc0   ; el mezclador del PSG
	sub a			;0bc3   ; los tres volumenes
	ld (03d0dh),a		;0bc4   ; volumen del canal A
	ld (03d0eh),a		;0bc7   ; volumen del canal B
	ld (03d0fh),a		;0bca   ; volumen del canal C
	ld (03d10h),a		;0bcd   ; forma de la envolvente
	ld a,(03d5fh)		;0bd0   ; que chip hay
	and a			;0bd3
	ret p			;0bd4   ; sin FM: ya
	and 040h		;0bd5   ; con percusion?
	xor 040h		;0bd7   ; el ritmo, encendido si lo hay
	srl a		;0bd9   ; 0x20 (el modo percusion) o 0
	ld (03d46h),a		;0bdb   ; tambores que suenan
	ld (03d47h),a		;0bde   ; tambores que se han soltado
	sub a			;0be1   ; los nueve canales de FM
	ld (03d22h),a		;0be2
	ld (03d23h),a		;0be5
	ld (03d24h),a		;0be8
	ld (03d25h),a		;0beb
	ld (03d26h),a		;0bee
	ld (03d27h),a		;0bf1
	ld (03d28h),a		;0bf4
	ld (03d29h),a		;0bf7
	ld (03d2ah),a		;0bfa
	dec a			;0bfd   ; 0xFF
	ld (03d31h),a		;0bfe   ; volumenes de los tambores
	ld (03d32h),a		;0c01
	ld (03d33h),a		;0c04
	ret			;0c07
reparte_la_voz:
	exx			;0c08   ; al otro juego de registros: los avisos
	ld a,d			;0c09   ; el estado
	exx			;0c0a
	ld b,a			;0c0b   ; en B
	bit 5,a		;0c0c   ; bit 5: se rehace
	call nz,calla_el_psg		;0c0e   ; calla_chips: Mezclador cerrado y volumenes a cero
	exx			;0c11   ; cambia de registros
	ld a,e			;0c12   ; las banderas
	bit 1,c		;0c13   ; ¿repetida, no suena?
	exx			;0c15   ; cambia de registros
	ret nz			;0c16   ; bit 1: callada
	bit 3,a		;0c17   ; ¿esta en el fundido?
	jr z,lo_que_suena		;0c19
	ld de,(03d18h)		;0c1b   ; volumen general
	ld a,(03d61h)		;0c1f   ; volumen de ahora
	cp 010h		;0c22   ; con la envolvente del PSG?
	jr c,volumen_general		;0c24
	ld a,(03d18h)		;0c26   ; volumen general
	cp 00fh		;0c29   ; al maximo?
	jp c,lo_que_suena		;0c2b   ; no: callado
	jp volumen_cero		;0c2e   ; si: tal cual
volumen_general:
	add a,e			;0c31   ; + el general
	sub 00fh		;0c32   ; - 15
	jr nc,voz_chip		;0c34
volumen_cero:
	sub a			;0c36
voz_chip:
	ld (03d61h),a		;0c37   ; volumen de ahora
lo_que_suena:
	ld e,(ix+016h)		;0c3a   ; DE = la frecuencia
	ld d,(ix+017h)		;0c3d   ; periodo, byte alto
	ld c,(ix+006h)		;0c40   ; +0x06 su voz
	exx			;0c43   ; al otro juego de registros: los avisos
	bit 0,e		;0c44   ; ¿suena tambien en otro canal?
	exx			;0c46
	jp z,a_que_chip		;0c47   ; canal: Un canal: FM si tiene instrumento, PSG si no
	ld a,(ix+013h)		;0c4a   ; +0x13 la nota
	and a			;0c4d
	ret z			;0c4e   ; callada
	push bc			;0c4f
	ld h,(ix+009h)		;0c50   ; el instrumento FM; 0, va al PSG
	ld a,(03d61h)		;0c53   ; volumen de ahora
	ld l,a			;0c56
	push hl			;0c57   ; se guardan los de verdad
	ld l,(ix+022h)		;0c58   ; los datos de la voz doble, byte bajo
	ld h,(ix+023h)		;0c5b   ; los datos de la voz doble, byte alto
	push hl			;0c5e
	ld a,(hl)			;0c5f   ; el volumen de la primera
	and a			;0c60   ; volumen propio o el de la voz
	jp p,voz_doblada		;0c61   ; doble_primera: La primera
	exx			;0c64   ; al otro juego de registros: los avisos
	bit 3,e		;0c65   ; y la segunda voz, igual
	exx			;0c67
	ld a,(ix+001h)		;0c68   ; +0x01 volumen
	jp z,volumen_de_la_doble		;0c6b   ; volumen de la doble
	ld hl,(03d18h)		;0c6e   ; volumen general
	add a,l			;0c71
	sub 00fh		;0c72   ; quince es el maximo
	jp nc,volumen_de_la_doble		;0c74   ; volumen de la doble
	sub a			;0c77
volumen_de_la_doble:
	ld (03d61h),a		;0c78   ; volumen de ahora
voz_doblada:
	push de			;0c7b
	call a_que_chip		;0c7c   ; la primera
	pop de			;0c7f
	pop hl			;0c80   ; los de la primera
	pop bc			;0c81
	ld a,(hl)			;0c82
	add a,c			;0c83   ; el volumen de la segunda voz
	and 07fh		;0c84
	sub 00fh		;0c86   ; quince es el maximo
	jr nc,doble_segunda		;0c88   ; su volumen
	sub a			;0c8a
doble_segunda:		; El segundo canal, con su instrumento, octava y desafinado
	ld (03d61h),a		;0c8b   ; volumen de ahora
	inc hl			;0c8e
	ld a,(hl)			;0c8f   ; con que instrumento
	ld (ix+009h),a		;0c90   ; instrumento de FM
	inc hl			;0c93
	ld c,(hl)			;0c94   ; cuanto desafina
	inc hl			;0c95
	and a			;0c96
	ld a,(hl)			;0c97
	jp nz,doble_fm		;0c98   ; es de FM
	and 0f0h		;0c9b
	jr z,doble_desafina		;0c9d   ; doble_desafina: El desafinado, con signo
	jp m,doble_aguda		;0c9f   ; doble_aguda: Una octava mas grave
doble_grave:		; Una octava mas aguda
	srl d		;0ca2   ; una octava mas arriba, en el PSG es la mitad
	rr e		;0ca4
	sub 010h		;0ca6
	jr nz,doble_grave		;0ca8   ; doble_grave: Una octava mas aguda
	jp doble_desafina		;0caa   ; doble_desafina: El desafinado, con signo
doble_aguda:		; Una octava mas grave
	sla e		;0cad   ; y hacia abajo, el doble
	rl d		;0caf
	add a,010h		;0cb1
	jr nz,doble_aguda		;0cb3   ; doble_aguda: Una octava mas grave
	jp doble_desafina		;0cb5   ; doble_desafina: El desafinado, con signo
doble_fm:		; En FM se suma a la octava
	and 0f0h		;0cb8
	rrca			;0cba   ; de 16 en 16
	rrca			;0cbb
	rrca			;0cbc
	add a,d			;0cbd   ; y su octava
	and 00fh		;0cbe   ; la octava
	ld d,a			;0cc0
doble_desafina:		; El desafinado, con signo
	ld a,b			;0cc1   ; lo que desafina, con signo
	ld b,000h		;0cc2
	bit 7,c		;0cc4   ; con signo
	jr z,doble_toca		;0cc6   ; doble_toca: La segunda
	dec b			;0cc8
doble_toca:		; La segunda
	ex de,hl			;0cc9
	add hl,bc			;0cca
	ex de,hl			;0ccb
	pop bc			;0ccc
	push af			;0ccd   ; el instrumento de la segunda
	ld a,(hl)			;0cce   ; que instrumento lleva
	and 00fh		;0ccf   ; a que voz
	ld c,a			;0cd1
	call a_que_chip		;0cd2   ; y la segunda
	pop af			;0cd5
	ld (ix+009h),a		;0cd6   ; vuelve el suyo
	ret			;0cd9
a_que_chip:
	ld a,(ix+009h)		;0cda   ; 0: esta voz es del PSG
	and a			;0cdd   ; 0: PSG
	jp z,al_psg		;0cde   ; sin instrumento, al PSG
	bit 0,b		;0ce1   ; con tono?
	jp z,es_de_ritmo		;0ce3   ; bit 0: lleva tono
	ld hl,03d19h		;0ce6   ; los tonos de las voces de FM
	ld b,000h		;0ce9
	add hl,bc			;0ceb   ; + el canal
	ld c,009h		;0cec   ; de 9 en 9
	ld a,d			;0cee   ; sin periodo: apagado
	or e			;0cef
	jr nz,apunta_el_tono_de_fm		;0cf0   ; suena
	add hl,bc			;0cf2
	ld (hl),000h		;0cf3   ; callada
	add hl,bc			;0cf5
	ld (hl),01fh		;0cf6   ; al minimo
	jp es_de_ritmo		;0cf8   ; tambores: El tambor de la voz, si suena ruido
apunta_el_tono_de_fm:
	ld (hl),e			;0cfb
	add hl,bc			;0cfc   ; el byte bajo
	ld a,(ix+00ah)		;0cfd   ; octava o tambor
	and 020h		;0d00   ; la octava y el tono
	or d			;0d02   ; + bloque
	or 080h		;0d03   ; + 0x80: en uso
	exx			;0d05   ; al otro juego de registros: los avisos
	bit 2,e		;0d06   ; bit 2: la nota sigue
	exx			;0d08
	jr z,canal_tecla		;0d09   ; canal_tecla: La tecla
	set 4,a		;0d0b   ; suena
canal_tecla:		; La tecla
	ld (hl),a			;0d0d
	ld a,(03d04h)		;0d0e   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 7,a		;0d11   ; nota nueva
	jr z,canal_instrumento		;0d13   ; canal_instrumento: El instrumento
	bit 6,a		;0d15   ; y no es ligada
	jr z,canal_instrumento		;0d17   ; canal_instrumento: El instrumento
	set 6,(hl)		;0d19   ; que la vuelva a tocar
canal_instrumento:		; El instrumento
	add hl,bc			;0d1b
	ld a,(03d5fh)		;0d1c   ; que chip hay
	bit 5,a		;0d1f   ; MSX-AUDIO
	jp z,canal_music		;0d21   ; en el MSX-MUSIC el instrumento va con el volumen
	push hl			;0d24
	add hl,bc			;0d25
	ld a,(ix+009h)		;0d26   ; instrumento de FM
	ld (hl),a			;0d29   ; en el MSX-AUDIO va aparte
	pop hl			;0d2a
	ld c,b			;0d2b   ; C = 0
	jp canal_volumen		;0d2c   ; canal_volumen: El volumen va al reves
canal_music:		; En MSX-MUSIC, los 15 de la ROM del chip o el propio
	ld a,(ix+009h)		;0d2f   ; instrumento de FM
	ld b,a			;0d32
	cp 010h		;0d33   ; quince vienen hechos
	jr c,canal_propio		;0d35   ; del 0 al 15
	sub a			;0d37   ; los demas, por el propio
canal_propio:		; De 16 en adelante, el propio
	rlca			;0d38   ; a los bits 4-7
	rlca			;0d39
	rlca			;0d3a
	rlca			;0d3b
	ld c,a			;0d3c
	jr nz,canal_volumen		;0d3d   ; viene hecho
	ld a,(03d5dh)		;0d3f   ; instrumento propio que hay puesto
	cp b			;0d42   ; ¿es otro?
	jr z,canal_volumen		;0d43   ; ya esta puesto
	ld a,b			;0d45   ; no: cambiarlo...
	set 7,a		;0d46   ; hay que mandarlo
	ld (03d5dh),a		;0d48   ; instrumento propio que hay puesto
canal_volumen:		; El volumen va al reves
	ld a,(03d61h)		;0d4b   ; volumen de ahora
	xor 00fh		;0d4e   ; en el FM, quince es callado
	or c			;0d50   ; + el instrumento
	ld (hl),a			;0d51
es_de_ritmo:
	exx			;0d52   ; al otro juego de registros: los avisos
	bit 1,d		;0d53   ; bit 1: lleva ritmo
	exx			;0d55
	ret z			;0d56   ; no: ya
	ld a,(ix+00ah)		;0d57   ; octava o tambor
	and 007h		;0d5a   ; el golpe
	cp 005h		;0d5c   ; cinco tambores; de 5 en adelante, el ruido del PSG
	ld b,000h		;0d5e   ; bombo y caja llevan ademas el PSG
	jr c,tambor_fm		;0d60   ; tambor_fm: Uno de los cinco
	sub 005h		;0d62   ; el canal del PSG
	ld c,a			;0d64
	ld a,e			;0d65   ; ¿DE = 0?
	or d			;0d66
	jr nz,tambor_ruido_psg		;0d67   ; suena
	ld (03d61h),a		;0d69   ; volumen de ahora
	jp psg_sin_ruido		;0d6c   ; psg_sin_ruido: Cierra el ruido de su canal
tambor_ruido_psg:		; Al ruido del PSG
	ld de,00000h		;0d6f   ; solo ruido
	jp con_ruido		;0d72   ; psg_con_ruido: Abre el ruido
tambor_fm:		; Uno de los cinco
	ld c,a			;0d75   ; el golpe
	ld hl,00de3h		;0d76   ; el bit de cada tambor
	add hl,bc			;0d79
	ld a,e			;0d7a   ; ¿DE = 0?
	or d			;0d7b
	jr nz,tambor_pulsa		;0d7c   ; suena
	call apaga_un_tambor		;0d7e   ; tambor_quita: Lo suelta
	ld e,00fh		;0d81   ; callado
	jp volumen_del_tambor		;0d83   ; tambor_donde: El registro y la mitad que le toca
apaga_un_tambor:
	ld a,(hl)			;0d86   ; el bit de ese tambor, a cero
	xor 0ffh		;0d87   ; todos menos ese
	ld b,a			;0d89
	ld a,(03d46h)		;0d8a   ; tambores que suenan
	and b			;0d8d
	ld (03d46h),a		;0d8e   ; tambores que suenan
	ld (03d47h),a		;0d91   ; tambores que se han soltado
	ret			;0d94
tambor_pulsa:		; Suena
	exx			;0d95   ; al otro juego de registros: los avisos
	bit 2,e		;0d96   ; ¿nota soltada?
	exx			;0d98
	jr nz,tambor_nuevo		;0d99   ; bit 2: la nota sigue
	call apaga_un_tambor		;0d9b   ; ya la ha soltado
	jp tambor_volumen		;0d9e   ; tambor_volumen: Su volumen, al reves
tambor_nuevo:		; Y si es nota nueva, se vuelve a pulsar
	ld a,(03d46h)		;0da1   ; tambores que suenan
	or (hl)			;0da4   ; pone su bit
	ld (03d46h),a		;0da5   ; tambores que suenan
	ld a,(03d04h)		;0da8   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 7,a		;0dab   ; nota nueva
	jr nz,tambor_volumen		;0dad   ; tambor_volumen: Su volumen, al reves
	ld a,(03d47h)		;0daf   ; tambores que se han soltado
	or (hl)			;0db2   ; en el registro 0E
	ld (03d47h),a		;0db3   ; tambores que se han soltado
tambor_volumen:		; Su volumen, al reves
	ld a,(03d61h)		;0db6   ; volumen de ahora
	xor 00fh		;0db9   ; quince es callado
	ld e,a			;0dbb
volumen_del_tambor:
	ld hl,03d31h		;0dbc   ; volumenes de los tambores
	ld a,c			;0dbf   ; el golpe
	cp 003h		;0dc0   ; dos por registro
	jr c,tambor_donde2		;0dc2   ; tambor_donde2: Los otros
	inc hl			;0dc4
tambor_donde2:		; Los otros
	cp 001h		;0dc5   ; bombo; caja y charles; platillo y timbal
	jr c,tambor_mitad		;0dc7   ; tambor_mitad: Mitad alta o baja
	inc hl			;0dc9
	inc a			;0dca
tambor_mitad:		; Mitad alta o baja
	and 001h		;0dcb   ; par: los 4 bits bajos
	jr nz,tambor_alta		;0dcd   ; la mitad de arriba o la de abajo
	ld a,(hl)			;0dcf   ; la mitad de abajo
	and 0f0h		;0dd0   ; la de abajo
	or e			;0dd2   ; + el volumen
	ld (hl),a			;0dd3
	ret			;0dd4
tambor_alta:		; La mitad alta
	ld a,(hl)			;0dd5   ; impar: los altos
	and 00fh		;0dd6   ; la mitad baja se queda
	rlc e		;0dd8   ; cuatro bits a la izquierda
	rlc e		;0dda
	rlc e		;0ddc
	rlc e		;0dde
	or e			;0de0   ; la mitad de arriba
	ld (hl),a			;0de1   ; las dos mitades
	ret			;0de2

; ----------------------------------------------------------------------
; DATOS el_bit_de_cada_tambor: El bit de cada tambor
;   0x0de3..0x0de8  (5 bytes)
DATA_el_bit_de_cada_tambor:
	defb 010h,008h,001h,002h,004h	; 0de3

; ======================================================================
; CODIGO 0x0de8..0x0eb1  (201 bytes)
; ======================================================================


al_psg:
	ld a,e			;0de8   ; ¿DE = 0?
	or d			;0de9
	jr nz,mira_el_volumen		;0dea   ; suena
	exx			;0dec   ; al otro juego de registros: los avisos
	bit 2,d		;0ded   ; ¿sin tocar el volumen?
	exx			;0def
	ret nz			;0df0   ; la voz la usa otro
	ld (03d61h),a		;0df1   ; volumen de ahora
	jp forma_mira		;0df4   ; psg_tono: Con tono
mira_el_volumen:
	ld a,(03d61h)		;0df7   ; volumen de ahora
	and a			;0dfa
	jr nz,forma_mira		;0dfb   ; suena
	exx			;0dfd   ; al otro juego de registros: los avisos
	bit 2,d		;0dfe   ; ¿sin tocar el volumen?
	exx			;0e00
	ret nz			;0e01   ; la voz la usa otro
forma_mira:		; ¿Suena con la envolvente propia del PSG?
	bit 4,a		;0e02   ; con la envolvente del PSG?
	jp z,psg_tono		;0e04   ; con tono
	bit 2,(ix+00bh)		;0e07   ; la nota suena?
	jr z,forma_espera		;0e0b   ; no: callado
	ld a,(03d13h)		;0e0d   ; la ultima envolvente
	xor (ix+002h)		;0e10   ; la suya?
	and 07fh		;0e13
	jr nz,forma_otra		;0e15
	ld a,(03d14h)		;0e17   ; que sonido la puso
	cp (ix+014h)		;0e1a   ; de este?
	ld a,(ix+002h)		;0e1d   ; la suya
	jr nz,forma_nueva		;0e20
	bit 7,a		;0e22   ; bit 7: la toma siempre
	jp nz,forma_pon		;0e24   ; forma_pon: La forma y su rapidez, a la espera de ir al PSG
	ld hl,03d04h		;0e27   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 7,(hl)		;0e2a
	jp nz,forma_pon		;0e2c   ; si: la toma
	jp psg_tono		;0e2f   ; no: la deja
forma_otra:		; Es otra forma
	ld a,(ix+002h)		;0e32   ; la suya
forma_nueva:		; Es otro sonido
	bit 7,a		;0e35   ; bit 7: la toma siempre
	res 7,a		;0e37
	jp nz,forma_pon		;0e39   ; forma_pon: La forma y su rapidez, a la espera de ir al PSG
	ld hl,03d04h		;0e3c   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 7,(hl)		;0e3f
	jp nz,forma_pon		;0e41   ; si: la toma
forma_espera:		; No le toca todavia
	set 1,(ix+00ch)		;0e44   ; no: el canal se calla (la envolvente es de otro)
	ret			;0e48
forma_pon:		; La forma y su rapidez, a la espera de ir al PSG
	ld (03d10h),a		;0e49   ; forma de la envolvente
	ld a,(ix+024h)		;0e4c   ; el periodo
	ld (03d11h),a		;0e4f   ; lo deprisa que va la envolvente
	ld a,(ix+025h)		;0e52   ; +0x25 periodo de la envolvente propia, byte alto
	ld (03d12h),a		;0e55   ; su byte alto
	ld a,(ix+014h)		;0e58   ; de que sonido
	ld (03d14h),a		;0e5b   ; que sonido la puso
psg_tono:		; Con tono
	bit 0,b		;0e5e   ; con tono?
	jr nz,psg_ruido		;0e60
	ld de,00000h		;0e62   ; no: periodo 0
psg_ruido:		; Con ruido
	bit 1,b		;0e65   ; con ruido?
	ld b,000h		;0e67   ; lleva ruido
	jr nz,con_ruido		;0e69
psg_sin_ruido:		; Cierra el ruido de su canal
	ld hl,00eb4h		;0e6b
	add hl,bc			;0e6e   ; + el canal
	ld a,(03d0ch)		;0e6f   ; el mezclador del PSG
	or (hl)			;0e72
	jp volumen_y_tono_del_psg		;0e73   ; psg_pon: Mezclador, volumen y periodo del canal
con_ruido:
	ld a,(ix+01dh)		;0e76   ; meta del tono, byte alto, o el ruido
	ld (03d0bh),a		;0e79   ; el ruido
	ld hl,00eb1h		;0e7c   ; las mascaras del mezclador
	add hl,bc			;0e7f   ; + el canal
	ld a,(03d0ch)		;0e80   ; el mezclador del PSG
	and (hl)			;0e83
volumen_y_tono_del_psg:
	push af			;0e84   ; R#7, aparte
	ld hl,03d0dh		;0e85   ; volumen del canal A
	add hl,bc			;0e88
	ld a,(hl)			;0e89   ; ya lo puso otro?
	and a			;0e8a   ; nadie la ha usado
	ld a,(03d61h)		;0e8b   ; volumen de ahora
	jr z,psg_periodo		;0e8e   ; psg_periodo: El periodo
	exx			;0e90   ; ¿se guarda el volumen que tuviera?
	bit 3,d		;0e91   ; bit 3: a medias con otra
	exx			;0e93   ; y esta no manda
	jr z,psg_periodo		;0e94   ; psg_periodo: El periodo
	exx			;0e96   ; al otro juego de registros: los avisos
	bit 2,d		;0e97   ; ¿sin tocar el volumen?
	exx			;0e99
	jr z,psg_periodo		;0e9a   ; psg_periodo: El periodo
	ld (hl),a			;0e9c   ; solo el volumen
	pop af			;0e9d
	ld (03d0ch),a		;0e9e   ; el mezclador del PSG
	ret			;0ea1
psg_periodo:		; El periodo
	ld (hl),a			;0ea2   ; el volumen
	ld hl,03d05h		;0ea3   ; los registros del PSG
	sla c		;0ea6   ; dos registros por tono
	add hl,bc			;0ea8
	ld (hl),e			;0ea9   ; el periodo
	inc hl			;0eaa
	ld (hl),d			;0eab
	pop af			;0eac
	ld (03d0ch),a		;0ead   ; el mezclador del PSG
	ret			;0eb0

; ----------------------------------------------------------------------
; DATOS las_mascaras_del_mezclador: Las mascaras del mezclador
;   0x0eb1..0x0eb7  (6 bytes)
DATA_las_mascaras_del_mezclador:
	defb 0f7h,0efh,0dfh,008h,010h,020h	; 0eb1

; ======================================================================
; CODIGO 0x0eb7..0x112d  (630 bytes)
; ======================================================================


v_prepara:		; A = que chip hay: 0 el PSG solo; bit 7, FM; bit 5, MSX-AUDIO
	ld (03d5fh),a		;0eb7   ; que chip hay
	and a			;0eba
	jp z,prepara_fin		;0ebb   ; solo el PSG
	ld b,009h		;0ebe   ; 9 pares
	bit 6,a		;0ec0   ; bit 6: nueve voces y sin ritmo
	call z,prepara_el_ritmo		;0ec2   ; si: sus registros
	jr calla_el_fm		;0ec5   ; los canales FM a cero
prepara_el_ritmo:
	ld hl,0130bh		;0ec7   ; con que registros arranca el FM
	ld bc,0067ch		;0eca   ; seis registros, puertos 7C y 7D
	bit 5,a		;0ecd   ; MSX-AUDIO?
	jr z,prepara_tono		;0ecf   ; prepara_tono: Registro y valor
	ld de,0000ch		;0ed1   ; los del MSX-AUDIO son otros
	add hl,de			;0ed4
	ld c,0c0h		;0ed5
prepara_tono:		; Registro y valor
	ld a,(hl)			;0ed7   ; el registro
	inc hl			;0ed8
	out (c),a		;0ed9   ; cual
	inc c			;0edb
	ld a,(hl)			;0edc
	out (c),a		;0edd   ; y que
	inc hl			;0edf
	dec c			;0ee0
	call espera_fm		;0ee1   ; espera_chip: Una espera entre escrituras al chip
	djnz prepara_tono		;0ee4   ; prepara_tono: Registro y valor
	ld a,c			;0ee6   ; OPLL?
	cp 07ch		;0ee7   ; el MSX-MUSIC ya esta
	jr z,prepara_music		;0ee9   ; prepara_music: Los volumenes de los tambores del MSX-MUSIC, a cero
prepara_op:		; Los operadores de los tambores del MSX-AUDIO
	ld c,030h		;0eeb   ; los tambores del MSX-AUDIO, a mano
prepara_reg:		; Un registro
	ld a,b			;0eed   ; ... + operador
	or c			;0eee   ; registros 20, 40, 60 y 80
	out (0c0h),a		;0eef   ; MSX-AUDIO: que registro
	ld a,(hl)			;0ef1
	out (0c1h),a		;0ef2   ; y con que valor
	inc hl			;0ef4
	and 000h		;0ef5   ; (espera)
	and 000h		;0ef7
	ld a,c			;0ef9   ; 0x30, 0x50, 0x70, 0x90
	add a,020h		;0efa
	ld c,a			;0efc
	cp 0b0h		;0efd   ; y nada mas
	jr nz,prepara_reg		;0eff   ; prepara_reg: Un registro
	inc b			;0f01   ; el operador siguiente
	ld a,b			;0f02
	cp 006h		;0f03   ; seis operadores
	jr nz,prepara_op		;0f05   ; prepara_op: Los operadores de los tambores del MSX-AUDIO
	ld hl,0ffffh		;0f07   ; y sus volumenes, por mandar
	ld (03d5ah),hl		;0f0a   ; lo que tiene el chip: tambores
	ld (03d5bh),hl		;0f0d
	ret			;0f10
prepara_music:		; Los volumenes de los tambores del MSX-MUSIC, a cero
	ld bc,00336h		;0f11   ; registros 36, 37 y 38
	ld hl,03d5ah		;0f14   ; lo que tiene el chip: tambores
prepara_vol:		; Uno
	ld a,c			;0f17
	out (07ch),a		;0f18   ; MSX-MUSIC: que registro
	ld a,0ffh		;0f1a   ; callados
	out (07dh),a		;0f1c   ; y con que valor
	ld (hl),a			;0f1e
	inc c			;0f1f   ; el siguiente
	inc hl			;0f20
	call espera_fm		;0f21   ; espera_chip: Una espera entre escrituras al chip
	djnz prepara_vol		;0f24   ; los tres
	ld b,006h		;0f26   ; B = 6
	ret			;0f28
calla_el_fm:
	call tonos_de_fm_a_cero		;0f29   ; las voces
	jr ritmo_a_cero		;0f2c   ; y el resto
tonos_de_fm_a_cero:
	ld a,(03d5fh)		;0f2e   ; que chip hay
	bit 5,a		;0f31   ; 5: MSX-AUDIO
	ld c,0a0h		;0f33   ; 0xA0
	jr nz,voces_mudas		;0f35   ; desde A0
	ld c,010h		;0f37   ; o desde 10
voces_mudas:
	ld de,03d48h		;0f39   ; lo que tiene el chip: apretadas
	ld hl,03d51h		;0f3c   ; lo que tiene el chip: volumenes
un_tono_a_cero:
	ld a,c			;0f3f   ; el registro
	cp 019h		;0f40   ; segun el chip
	jp c,muda_en_el_msx_music		;0f42   ; hasta 18, el MSX-MUSIC
	out (0c0h),a		;0f45   ; el tono, a cero
	sub a			;0f47
	out (0c1h),a		;0f48   ; y con que valor
	jr prepara_copia		;0f4a   ; prepara_copia: Y su copia
muda_en_el_msx_music:
	out (07ch),a		;0f4c   ; MSX-MUSIC: que registro
	sub a			;0f4e   ; el tono, a cero
	out (07dh),a		;0f4f   ; y con que valor
prepara_copia:		; Y su copia
	ld (de),a			;0f51   ; la copia del byte bajo
	ld (hl),0ffh		;0f52   ; que se vuelva a mandar
	inc de			;0f54
	inc hl			;0f55
	inc c			;0f56   ; el siguiente
	call espera_corta		;0f57   ; el chip necesita un respiro
	djnz un_tono_a_cero		;0f5a   ; todos
	ret			;0f5c
ritmo_a_cero:
	ld a,(03d5fh)		;0f5d   ; que chip hay
	bit 5,a		;0f60   ; MSX-AUDIO
	jr z,prepara_fin		;0f62   ; prepara_fin: Sin instrumento propio ni nota nueva
	ld hl,03d34h		;0f64
	ld de,03d35h		;0f67
	ld bc,00011h		;0f6a   ; 18 bytes
	ld (hl),0ffh		;0f6d   ; ... a 0xFF: distintos, se escribiran
	ldir		;0f6f   ; el registro 1, a cero
	ld a,001h		;0f71   ; registro 1 del MSX-AUDIO
	out (0c0h),a		;0f73   ; MSX-AUDIO: que registro
	sub a			;0f75
	out (0c1h),a		;0f76   ; y con que valor
prepara_fin:		; Sin instrumento propio ni nota nueva
	sub a			;0f78
	ld (03d5dh),a		;0f79   ; instrumento propio que hay puesto
	sub a			;0f7c
	ld (03d04h),a		;0f7d   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	ld (03d13h),a		;0f80   ; la ultima envolvente
	dec a			;0f83   ; 0xFF
	ld (03d0eh),a		;0f84   ; volumen del canal B
v_calla:
	push ix		;0f87
	ld ix,03d62h		;0f89   ; las catorce voces
	ld de,00028h		;0f8d   ; 0x28
	ld b,00eh		;0f90
	sub a			;0f92
calla_voz:		; Una voz
	ld (ix+000h),a		;0f93   ; +0x00 que suena
	add ix,de		;0f96   ; las catorce
	djnz calla_voz		;0f98   ; calla_voz: Una voz
	pop ix		;0f9a
	ld a,(03d04h)		;0f9c   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	res 5,a		;0f9f   ; ya no: hay fundido
	ld (03d04h),a		;0fa1   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	ld a,00fh		;0fa4   ; el volumen general, a tope
	ld (03d18h),a		;0fa6   ; volumen general
	sub a			;0fa9
	ld (03d02h),a		;0faa   ; sonido que pide una partitura
	ld (03d03h),a		;0fad   ; otro sonido que pide una partitura
	di			;0fb0   ; y ahora los chips
	call calla_el_psg		;0fb1   ; las salidas a cero
	push ix		;0fb4
	push iy		;0fb6
	call a_los_chips		;0fb8   ; a los chips
	pop iy		;0fbb
	pop ix		;0fbd
	ld a,(03d5fh)		;0fbf   ; que chip hay
	ret			;0fc2
v_toca:		; A = musica o ruido, de 0 a 1E
	push bc			;0fc3   ; guarda los registros
	push de			;0fc4   ; el juego no pierde ningun registro
	push hl			;0fc5   ; lo guarda todo
	push ix		;0fc6   ; y IX
	di			;0fc8   ; sin que se cuele la interrupcion
	call reparte_las_voces		;0fc9   ; y arranca desde el cuadro siguiente
	ei			;0fcc   ; abiertas otra vez
	pop ix		;0fcd
	pop hl			;0fcf
	pop de			;0fd0
	pop bc			;0fd1
	ret			;0fd2
v_cambia_el_volumen:		; A = lo deprisa, B = voces, C = hasta cual
	di			;0fd3
	push de			;0fd4
	push hl			;0fd5
	push ix		;0fd6
	ld (03d15h),a		;0fd8   ; lo deprisa que cambia el volumen general
	sub a			;0fdb
	ld (03d16h),a		;0fdc   ; cuenta del volumen general
	ld ix,03d62h		;0fdf   ; las catorce voces
marca_una_voz:
	ld e,a			;0fe3
	ld a,(ix+000h)		;0fe4   ; a que da: 0 tono, 1 ruido, 7 en uso
	and a			;0fe7
	ld a,e			;0fe8   ; esa voz no suena
	jr z,voz_sin_usar		;0fe9
	or (ix+00bh)		;0feb   ; avisos de la voz
	set 3,(ix+00bh)		;0fee   ; avisos de la voz
voz_sin_usar:
	ld de,00028h		;0ff2   ; las voces de la musica
	add ix,de		;0ff5
	djnz marca_una_voz		;0ff7
	pop ix		;0ff9
	push af			;0ffb   ; A trae si hay que empezar a la vez
	ld hl,03d04h		;0ffc   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	bit 7,c		;0fff   ; bit 7 de C: baja
	res 7,c		;1001
	jr nz,funde_arriba		;1003   ; funde_arriba: Hacia arriba
	res 4,(hl)		;1005   ; hasta donde
	ld a,c			;1007
	ld (03d17h),a		;1008   ; hasta que volumen general
	ld c,000h		;100b
	jr funde_pon		;100d   ; funde_pon: En marcha; si ya habia otro, desde donde iba
funde_arriba:		; Hacia arriba
	set 4,(hl)		;100f   ; fundido hacia arriba
	ld a,c			;1011
	ld (03d17h),a		;1012   ; hasta que volumen general
	ld c,00fh		;1015
funde_pon:		; En marcha; si ya habia otro, desde donde iba
	pop af			;1017
	bit 5,(hl)		;1018   ; hay fundido
	set 5,(hl)		;101a   ; hay fundido
	jr z,empieza_a_cambiar_2		;101c
	bit 3,a		;101e
	jr nz,ya_estaba_cambiando		;1020
empieza_a_cambiar_2:
	ld a,c			;1022   ; desde donde
	ld (03d18h),a		;1023   ; volumen general
ya_estaba_cambiando:
	pop hl			;1026   ; otra bajada en marcha: la deja
	pop de			;1027
	ei			;1028   ; ya puede entrar la interrupcion
	ret			;1029
pausa:
	and a			;102a
	jr nz,puerta_que_sobra		;102b   ; cero: en pausa
	ld a,003h		;102d   ; y que calle
pausa_pon:		; La apunta
	ld (03d04h),a		;102f   ; avisos: 0 callado, 1 pausa, 2 dentro, 4 sube, 5 cambiando el volumen
	ret			;1032
sigue_sonido3:		; Quita la pausa
	ld a,001h		;1033   ; callar todo una vez
	jr pausa_pon		;1035   ; pausa_pon: La apunta
puerta_que_sobra:		; Nadie la llama
	cp 001h		;1037
	jr z,sigue_sonido3		;1039   ; uno: sigue
	cp 002h		;103b
	jr nz,lee_aviso		;103d   ; dos: borra el aviso
	sub a			;103f   ; si: el aviso a 0
	ld (03d00h),a		;1040   ; sin uso conocido: solo se escribe
	ret			;1043
lee_aviso:		; El aviso del sonido, y lo borra
	di			;1044   ; sin interrupciones
calla_del_todo:		; Nadie salta aqui
	ld a,(03d00h)		;1045   ; sin uso conocido: solo se escribe
	push af			;1048
	sub a			;1049   ; borrado
	ld (03d00h),a		;104a   ; sin uso conocido: solo se escribe
	pop af			;104d   ; A = el aviso
	ei			;104e   ; con interrupciones
	ret			;104f
reparte_las_voces:
	ld c,a			;1050   ; C = el numero
	add a,a			;1051
	ld e,a			;1052   ; DE = A
	ld d,000h		;1053
	ld hl,016dbh		;1055   ; donde empieza cada uno de los 31 sonidos
	add hl,de			;1058
	ld e,(hl)			;1059   ; DE = la palabra de (HL)
	inc hl			;105a
	ld d,(hl)			;105b   ; cuantas voces, o cero si es una rutina
	ex de,hl			;105c
	ld a,(hl)			;105d   ; cuantas voces
	inc hl			;105e
	and a			;105f
	jr nz,elige_la_version		;1060   ; 0: es una rutina, no un sonido
	jp (hl)			;1062   ; si lo hiciera, lo que sigue seria programa
si_sigue_sonando:		; Solo lo corta si es el mismo sonido
	pop hl			;1063   ; una rutina suya
	ld a,(hl)			;1064
	add a,a			;1065   ; la primera voz
	ld e,a			;1066
	ld d,000h		;1067   ; cuantas voces hay que mirar
	inc hl			;1069
	push hl			;106a
	ld hl,0112dh		;106b   ; donde esta la ficha de cada una de las catorce voces
	add hl,de			;106e   ; su ficha
	ld e,(hl)			;106f
	inc hl			;1070
	ld d,(hl)			;1071
	push de			;1072
	pop ix		;1073   ; en IX
	ld a,(ix+011h)		;1075   ; prioridad
	cp 0ffh		;1078   ; FF: esta libre
	jr nz,sonido_entero		;107a
	ld a,(ix+014h)		;107c   ; que sonido es
	cp c			;107f   ; la tiene este mismo sonido
	jr nz,sonido_entero		;1080   ; lo lleva otro
	ld a,(ix+000h)		;1082   ; a que da: 0 tono, 1 ruido, 7 en uso
	and a			;1085
	jr z,sonido_entero		;1086
	ld (ix+000h),001h		;1088   ; que empiece otra vez
sonido_entero:
	pop hl			;108c
	ld a,(hl)			;108d
	and a			;108e
elige_la_version:
	ld b,a			;108f
	jp p,pon_voz		;1090   ; bit 7: tiene version de FM
	ld a,(03d5fh)		;1093   ; que chip hay
	and a			;1096
	jp p,pon_psg		;1097   ; pon_psg: La direccion de la version del PSG
	inc hl			;109a   ; la de FM, detras
	jp pon_cuantas		;109b   ; pon_cuantas: Con el bit 7 sigue siendo FM: 11 bytes por voz
pon_psg:		; La direccion de la version del PSG
	ld a,(hl)			;109e   ; la del PSG
	inc hl			;109f
	ld h,(hl)			;10a0
	ld l,a			;10a1
	ld b,(hl)			;10a2
pon_cuantas:
	inc hl			;10a3
	ld a,b			;10a4
	and 07fh		;10a5
	jp nz,pon_voz		;10a7   ; lleva voces
	jp (hl)			;10aa   ; si no, tambien seria programa
pon_voz:
	ld a,(hl)			;10ab   ; en que ficha
	inc hl			;10ac
	push hl			;10ad   ; su ficha
	add a,a			;10ae   ; la clase * 2
	ld e,a			;10af   ; DE = A
	ld d,000h		;10b0
	ld hl,0112dh		;10b2   ; donde esta la ficha de cada una de las catorce voces
	add hl,de			;10b5
	ld e,(hl)			;10b6   ; DE = la palabra de (HL)
	inc hl			;10b7
	ld d,(hl)			;10b8   ; cuantas voces, o cero si es una rutina
	pop hl			;10b9
	ld a,(hl)			;10ba
	and a			;10bb
	jr z,quita_una_voz		;10bc   ; 0: apaga la voz
	ld a,(de)			;10be
	bit 6,a		;10bf   ; bit 6: esta voz no se deja quitar
	ret nz			;10c1   ; bit 6: la voz no se deja quitar
	push de			;10c2
	pop ix		;10c3
	ld (ix+00ch),000h		;10c5   ; no la toca aun
	and a			;10c9
	jr z,pon_nueva		;10ca   ; el mismo sonido otra vez
	ld a,c			;10cc   ; ¿ya era de este sonido?
	cp (ix+014h)		;10cd   ; +0x14 que sonido es
	jr nz,pon_nueva		;10d0   ; pon_nueva: De quien es
	set 2,(ix+00ch)		;10d2   ; se apunta que se repite
	jp pon_formato		;10d6   ; pon_formato: 9 u 11 bytes
pon_nueva:		; De quien es
	ld (ix+014h),c		;10d9   ; que sonido es
pon_formato:		; 9 u 11 bytes
	ld a,(03d5fh)		;10dc   ; que chip hay
	and a			;10df
	jp m,pon_larga		;10e0   ; pon_larga: Con instrumento y tambor
pon_corta:		; Sin instrumento: para el PSG
	ld (ix+009h),000h		;10e3   ; una voz corta trae nueve bytes
	ld (ix+00ah),000h		;10e7   ; +0x0A octava o tambor
	ld c,009h		;10eb
	jp pon_copia		;10ed   ; pon copia
pon_larga:
	bit 7,b		;10f0   ; una larga, once
	jr z,pon_corta		;10f2   ; bit 7: esta voz es de FM
	ld c,00bh		;10f4   ; once bytes por voz
pon_copia:
	ld a,b			;10f6
	ld b,000h		;10f7
	ldir		;10f9   ; a su ficha
	ld b,a			;10fb
	ld c,(ix+014h)		;10fc   ; la prisa
	ld a,(ix+005h)		;10ff   ; lo deprisa que va
	cpl			;1102
	inc a			;1103
	ld (ix+00fh),a		;1104   ; cuenta del tiempo
	sub a			;1107   ; todo lo demas, a cero
	ld (ix+00bh),a		;1108   ; avisos de la voz
	ld (ix+00dh),a		;110b   ; cuadros que lleva la nota
	ld (ix+015h),a		;110e   ; cuando se corta
	ld (ix+021h),a		;1111   ; desafina
	ld (ix+013h),a		;1114   ; la nota
	ld (ix+01ch),a		;1117   ; meta del tono, byte bajo
	ld (ix+01dh),a		;111a   ; meta del tono, byte alto, o el ruido
	inc a			;111d
	ld (ix+00eh),a		;111e   ; y la nota, en el cuadro siguiente
	jr pon_otra		;1121   ; pon_otra: La voz siguiente
quita_una_voz:
	ld (de),a			;1123   ; libre
	inc hl			;1124
pon_otra:
	dec b			;1125   ; otra voz
	ld a,b			;1126
	and 07fh		;1127
	jp nz,pon_voz		;1129   ; otra voz
	ret			;112c

; ----------------------------------------------------------------------
; DATOS donde_esta_la_ficha_de_cada_una: Donde esta la ficha de cada una de
;   las catorce voces
;   0x112d..0x1149  (28 bytes)
DATA_donde_esta_la_ficha_de_cada_una:
	defb 062h,03dh,08ah,03dh,0b2h,03dh,0dah,03dh,002h,03eh,02ah,03eh,052h,03eh,07ah,03eh	; 112d  b=.=.=.=.>*>R>z>
	defb 0a2h,03eh,0cah,03eh,0f2h,03eh,01ah,03fh,042h,03fh,06ah,03fh	; 113d  .>.>.>.?B?j?

; ----------------------------------------------------------------------
; DATOS los_tonos_del_fm_y_del_psg: Los tonos del FM y del PSG, semitono a
;   semitono
;   0x1149..0x130b  (450 bytes)
DATA_los_tonos_del_fm_y_del_psg:
	defb 001h,001h,010h,001h,020h,001h,031h,001h,043h,001h,057h,001h,06bh,001h,081h,001h	; 1149  .... .1.C.W.k...
	defb 098h,001h,0b0h,001h,0cah,001h,0e5h,001h,001h,003h,010h,003h,020h,003h,031h,003h	; 1159  ............ .1.
	defb 043h,003h,057h,003h,06bh,003h,081h,003h,098h,003h,0b0h,003h,0cah,003h,0e5h,003h	; 1169  C.W.k...........
	defb 001h,005h,010h,005h,020h,005h,031h,005h,043h,005h,057h,005h,06bh,005h,081h,005h	; 1179  .... .1.C.W.k...
	defb 098h,005h,0b0h,005h,0cah,005h,0e5h,005h,001h,007h,010h,007h,020h,007h,031h,007h	; 1189  ............ .1.
	defb 043h,007h,057h,007h,06bh,007h,081h,007h,098h,007h,0b0h,007h,0cah,007h,0e5h,007h	; 1199  C.W.k...........
	defb 001h,009h,010h,009h,020h,009h,031h,009h,043h,009h,057h,009h,06bh,009h,081h,009h	; 11a9  .... .1.C.W.k...
	defb 098h,009h,0b0h,009h,0cah,009h,0e5h,009h,001h,00bh,010h,00bh,020h,00bh,031h,00bh	; 11b9  ............ .1.
	defb 043h,00bh,057h,00bh,06bh,00bh,081h,00bh,098h,00bh,0b0h,00bh,0cah,00bh,0e5h,00bh	; 11c9  C.W.k...........
	defb 001h,00dh,010h,00dh,020h,00dh,031h,00dh,043h,00dh,057h,00dh,06bh,00dh,081h,00dh	; 11d9  .... .1.C.W.k...
	defb 098h,00dh,0b0h,00dh,0cah,00dh,0e5h,00dh,001h,00fh,010h,00fh,020h,00fh,031h,00fh	; 11e9  ............ .1.
	defb 043h,00fh,057h,00fh,06bh,00fh,081h,00fh,098h,00fh,0b0h,00fh,0cah,00fh,0e5h,00fh	; 11f9  C.W.k...........
	defb 0fch,00fh,01ch,00fh,040h,00eh,074h,00dh,0b4h,00ch,0fch,00bh,050h,00bh,0ach,00ah	; 1209  ....@.t.....P...
	defb 014h,00ah,084h,009h,0fch,008h,078h,008h,0feh,007h,08eh,007h,020h,007h,0bah,006h	; 1219  ......x..... ...
	defb 05ah,006h,0feh,005h,0a8h,005h,056h,005h,00ah,005h,0c2h,004h,07eh,004h,03ch,004h	; 1229  Z.....V.....~.<.
	defb 0ffh,003h,0c7h,003h,090h,003h,05dh,003h,02dh,003h,0ffh,002h,0d4h,002h,0abh,002h	; 1239  ......].-.......
	defb 085h,002h,061h,002h,03fh,002h,01eh,002h,0ffh,001h,0e3h,001h,0c8h,001h,0aeh,001h	; 1249  ..a.?...........
	defb 096h,001h,07fh,001h,06ah,001h,055h,001h,042h,001h,030h,001h,01fh,001h,00fh,001h	; 1259  ....j.U.B.0.....
	defb 0ffh,000h,0f1h,000h,0e4h,000h,0d7h,000h,0cbh,000h,0bfh,000h,0b5h,000h,0aah,000h	; 1269  ................
	defb 0a1h,000h,098h,000h,08fh,000h,087h,000h,07fh,000h,078h,000h,072h,000h,06bh,000h	; 1279  ..........x.r.k.
	defb 065h,000h,05fh,000h,05ah,000h,055h,000h,050h,000h,04ch,000h,047h,000h,043h,000h	; 1289  e._.Z.U.P.L.G.C.
	defb 03fh,000h,03ch,000h,039h,000h,035h,000h,032h,000h,02fh,000h,02dh,000h,02ah,000h	; 1299  ?.<.9.5.2./.-.*.
	defb 028h,000h,026h,000h,023h,000h,021h,000h,01fh,000h,01eh,000h,01ch,000h,01ah,000h	; 12a9  (.&.#.!.........
	defb 019h,000h,017h,000h,016h,000h,015h,000h,014h,000h,013h,000h,011h,000h,010h,000h	; 12b9  ................
	defb 00fh,000h,00fh,000h,00eh,000h,00dh,000h,00ch,000h,00bh,000h,00bh,000h,00ah,000h	; 12c9  ................
	defb 00ah,000h,009h,000h,008h,000h,008h,000h,007h,000h,007h,000h,007h,000h,006h,000h	; 12d9  ................
	defb 006h,000h,005h,000h,005h,000h,005h,000h,005h,000h,004h,000h,004h,000h,004h,000h	; 12e9  ................
	defb 006h,00dh,03eh,020h,00eh,080h,0c3h,0d3h,00fh,006h,00dh,03eh,020h,00eh,00fh,0c3h	; 12f9  ..> .......> ...
	defb 0d3h,00fh	; 1309

; ----------------------------------------------------------------------
; DATOS con_que_registros_arranca_el_fm: Con que registros arranca el FM
;   0x130b..0x16db  (976 bytes)
DATA_con_que_registros_arranca_el_fm:
	defb 016h,020h,017h,050h,018h,0c0h,026h,005h,027h,005h,028h,001h,0a6h,080h,0a7h,060h	; 130b  . .P..&.'.(....`
	defb 0a8h,013h,0b6h,000h,0b7h,000h,0b8h,010h,002h,03fh,0f8h,046h,00eh,03fh,0f8h,046h	; 131b  .........?.F.?.F
	defb 00fh,03fh,0f8h,047h,008h,03fh,0f8h,046h,000h,03fh,0f8h,046h,000h,03fh,0f8h,045h	; 132b  .?.G.?.F.?.F.?.E
	defb 030h,030h,00bh,017h,0f0h,0e0h,002h,0ffh,000h,000h,005h,002h,0f0h,0e0h,002h,0ffh	; 133b  00..............
	defb 0a0h,028h,002h,005h,0ffh,0ffh,000h,00fh,021h,000h,000h,005h,0f6h,0f0h,060h,0f1h	; 134b  .(......!.....`.
	defb 0a0h,023h,000h,007h,0f8h,0f0h,040h,004h,000h,000h,006h,00ch,0f0h,0f0h,0f0h,0ffh	; 135b  .#....@.........
	defb 030h,020h,000h,003h,0f8h,0f9h,0f0h,0ffh,032h,020h,005h,004h,0c6h,0f6h,0f0h,0ffh	; 136b  0 ......2 ......
	defb 06fh,020h,00fh,015h,074h,0f0h,0f0h,0f4h,0a0h,000h,000h,006h,0f2h,0f1h,020h,0ffh	; 137b  o ..t......... .
	defb 0a0h,000h,000h,005h,0f2h,0f1h,010h,0ffh,041h,021h,000h,004h,070h,060h,000h,0ffh	; 138b  ........A!..p`..
	defb 060h,022h,006h,006h,020h,0f0h,000h,001h,060h,020h,000h,004h,0f3h,0f2h,070h,063h	; 139b  `".. ...` ....pc
	defb 021h,021h,00fh,003h,040h,0f0h,000h,00fh,06ch,020h,000h,004h,0f3h,0f2h,070h,063h	; 13ab  !!..@...l ....pc
	defb 020h,026h,00fh,007h,0f3h,0f2h,070h,063h,000h,000h,006h,00ch,0f0h,0f0h,0f0h,0ffh	; 13bb   &....pc........
	defb 06ch,028h,000h,006h,0f5h,0f9h,025h,03fh,0a1h,000h,008h,007h,0f6h,0f0h,020h,0f2h	; 13cb  l(....%?...... .
	defb 024h,001h,0c0h,003h,0f8h,0f6h,020h,0f0h,000h,002h,000h,005h,0f0h,0f0h,0f0h,0fdh	; 13db  $..... .........
	defb 041h,021h,000h,004h,070h,060h,000h,009h,02fh,020h,000h,005h,0ffh,0ffh,000h,00fh	; 13eb  A!..p`../ ......
	defb 000h,002h,000h,044h,019h,000h,000h,000h,000h,00eh,000h,04fh,000h,000h,000h,000h	; 13fb  ...D.......O....
	defb 000h,00eh,000h,044h,000h,000h,000h,000h,000h,00eh,000h,04fh,019h,000h,000h,000h	; 140b  ...D.......O....
	defb 000h,00eh,000h,044h,019h,000h,000h,000h,000h,00bh,000h,044h,019h,000h,000h,000h	; 141b  ...D.......D....
	defb 005h,000h,000h,041h,019h,000h,000h,000h,005h,000h,000h,040h,019h,000h,000h,000h	; 142b  ...A.......@....
	defb 005h,00bh,000h,042h,025h,000h,000h,000h,005h,003h,000h,043h,019h,000h,000h,000h	; 143b  ...B%......C....
	defb 005h,004h,000h,044h,019h,000h,000h,000h,005h,00bh,000h,042h,025h,000h,000h,000h	; 144b  ...D.......B%...
	defb 001h,002h,003h,004h,006h,008h,00ch,010h,018h,020h,030h,009h,012h,01eh,024h,02ah	; 145b  ......... 0...$*
	defb 08ah,014h,0a5h,014h,0b3h,014h,079h,014h,094h,014h,0d7h,014h,0ebh,014h,000h,000h	; 146b  ......y.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; 147b  ................
	defb 001h,000h,0ffh,0feh,0ffh,000h,001h,081h,008h,000h,000h,000h,000h,000h,000h,000h	; 148b  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 149b  ................
	defb 000h,000h,000h,0ffh,000h,000h,081h,00ch,020h,0f4h,0f8h,0fch,0feh,0feh,0feh,0ffh	; 14ab  ........ .......
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,002h,000h,000h,0ffh,0feh	; 14bb  ................
	defb 000h,000h,000h,003h,003h,000h,000h,0fdh,0fdh,000h,081h,00ah,000h,000h,000h,000h	; 14cb  ................
	defb 000h,000h,005h,003h,001h,000h,0ffh,0fdh,0fbh,0fdh,0ffh,000h,001h,003h,081h,00ch	; 14db  ................
	defb 000h,0ffh,000h,000h,001h,000h,002h,000h,003h,000h,004h,081h,00bh,01ch,015h,04ah	; 14eb  ...............J
	defb 015h,055h,015h,05eh,015h,086h,015h,095h,015h,0b9h,015h,0e4h,015h,0f1h,015h,02ch	; 14fb  .U.^...........,
	defb 016h,039h,016h,03ch,016h,087h,016h,092h,016h,0a9h,016h,0bah,016h,0c4h,016h,0cfh	; 150b  .9.<............
	defb 016h,000h,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 151b  ................
	defb 00fh,00fh,00fh,00fh,00fh,00eh,00eh,00dh,00dh,00ch,00ch,00bh,00bh,00bh,00ah,00ah	; 152b  ................
	defb 00ah,00ah,009h,009h,009h,009h,008h,008h,008h,007h,007h,005h,005h,000h,080h,00fh	; 153b  ................
	defb 00eh,00dh,00ch,00bh,00ah,008h,006h,004h,000h,080h,00fh,00dh,00bh,00ah,00ah,00ah	; 154b  ................
	defb 008h,000h,080h,00fh,00fh,00eh,00eh,00dh,00dh,00ch,00ch,00ch,00bh,00bh,00bh,00bh	; 155b  ................
	defb 00bh,00bh,00bh,00bh,00ah,00ah,00ah,009h,009h,009h,008h,008h,008h,007h,007h,007h	; 156b  ................
	defb 006h,006h,006h,005h,005h,004h,004h,003h,003h,000h,080h,00dh,00eh,00fh,00fh,00eh	; 157b  ................
	defb 00eh,00dh,00dh,00ch,00ch,00bh,00ah,009h,008h,080h,000h,00fh,083h,00fh,00eh,00eh	; 158b  ................
	defb 00eh,00dh,00dh,00dh,00ch,00ch,00bh,00bh,00ah,00ah,00ah,00ah,00ah,009h,009h,009h	; 159b  ................
	defb 009h,008h,008h,008h,007h,007h,007h,005h,004h,003h,002h,001h,000h,080h,008h,00ch	; 15ab  ................
	defb 00eh,00fh,083h,00eh,00eh,00dh,00dh,00ch,00ch,00bh,00bh,00bh,00ah,00ah,00ah,00ah	; 15bb  ................
	defb 00ah,009h,009h,009h,009h,009h,008h,008h,008h,008h,008h,007h,007h,007h,006h,006h	; 15cb  ................
	defb 005h,005h,004h,004h,003h,002h,001h,000h,080h,008h,00bh,00dh,00eh,00fh,00fh,00fh	; 15db  ................
	defb 00eh,00dh,00ch,00bh,00ah,080h,00fh,00fh,00fh,00fh,00eh,00eh,00eh,00eh,00dh,00dh	; 15eb  ................
	defb 00dh,00dh,00dh,00ch,00ch,00ch,00ch,00ch,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 15fb  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,009h,009h,009h,009h,009h,007h,007h	; 160b  ................
	defb 007h,007h,007h,005h,005h,005h,005h,005h,003h,003h,003h,002h,002h,002h,002h,000h	; 161b  ................
	defb 080h,00ah,00ch,00eh,00fh,00fh,00fh,00eh,00eh,00eh,00dh,00dh,00ch,080h,00fh,000h	; 162b  ................
	defb 080h,000h,00fh,00fh,00fh,00eh,00eh,00eh,00dh,00dh,00dh,00ch,00ch,00ch,00bh,00bh	; 163b  ................
	defb 00bh,00bh,00bh,00bh,00ah,00ah,00ah,000h,00ch,00ch,00bh,00bh,00ah,00ah,009h,009h	; 164b  ................
	defb 009h,008h,008h,008h,008h,008h,008h,008h,008h,007h,007h,007h,000h,009h,009h,009h	; 165b  ................
	defb 009h,009h,009h,009h,009h,008h,008h,008h,007h,007h,007h,006h,006h,006h,005h,005h	; 166b  ................
	defb 005h,004h,004h,004h,003h,003h,002h,002h,001h,001h,000h,080h,00fh,00fh,00fh,00eh	; 167b  ................
	defb 00eh,00dh,00ch,00bh,00ah,000h,080h,00fh,00fh,00eh,00eh,00dh,00dh,00ch,00ch,00ch	; 168b  ................
	defb 00bh,00bh,00bh,00ah,00ah,00ah,009h,008h,007h,006h,005h,004h,000h,080h,008h,00ah	; 169b  ................
	defb 00dh,00eh,00eh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,080h,00fh	; 16ab  ................
	defb 00fh,00fh,00fh,00eh,00eh,00eh,00eh,00dh,080h,00fh,00fh,00fh,00eh,00eh,00eh,00dh	; 16bb  ................
	defb 00dh,00dh,00ch,080h,00ah,00ah,00fh,00fh,00fh,00eh,00eh,00eh,00dh,00dh,00dh,080h	; 16cb  ................

; ----------------------------------------------------------------------
; DATOS donde_empieza_cada_uno_de_los_31: Donde empieza cada uno de los 31
;   sonidos
;   0x16db..0x1719  (62 bytes)
DATA_donde_empieza_cada_uno_de_los_31:
	defb 019h,017h,030h,017h,030h,017h,030h,017h,077h,01dh,069h,01fh,068h,022h,0f5h,023h	; 16db  ..0.0.0.w.i.h".#
	defb 08ch,024h,011h,025h,094h,027h,046h,028h,0c2h,029h,00ah,02bh,068h,02eh,0f5h,02fh	; 16eb  .$.%.'F(.).+h../
	defb 0c8h,030h,0edh,030h,005h,031h,013h,031h,02ch,031h,041h,031h,058h,031h,07fh,031h	; 16fb  .0.0.1.1,1A1X1.1
	defb 0d0h,031h,0f8h,031h,011h,032h,020h,032h,032h,032h,040h,032h,030h,017h	; 170b  .1.1.2 222@20.

; ----------------------------------------------------------------------
; DATOS la_musica_1e_que_apunta_aqui_y: La musica 1E, que apunta aqui, y las
;   partituras: por cada voz, su ficha de salida y sus notas
;   0x1719..0x3500  (7655 bytes)
DATA_la_musica_1e_que_apunta_aqui_y:
	defb 001h,00dh,001h,00dh,000h,000h,000h,000h,000h,024h,017h,0a6h,0a3h,00ch,094h,0c3h	; 1719  .........$......
	defb 038h,0e3h,030h,038h,030h,0e4h,082h,087h,087h,017h,000h,001h,00eh,000h,006h,003h	; 1729  8.080...........
	defb 069h,000h,0b0h,017h,007h,000h,001h,001h,00dh,000h,001h,00fh,069h,001h,0b0h,017h	; 1739  i...........i...
	defb 004h,000h,002h,001h,00ch,000h,001h,003h,069h,002h,0a3h,01ch,007h,000h,003h,001h	; 1749  ........i.......
	defb 00dh,000h,001h,003h,069h,003h,090h,018h,008h,000h,004h,001h,00ch,000h,001h,00fh	; 1759  ....i...........
	defb 069h,004h,090h,018h,004h,000h,005h,001h,00eh,000h,000h,003h,069h,005h,09bh,019h	; 1769  i...........i...
	defb 00dh,000h,006h,002h,00fh,004h,000h,000h,069h,006h,026h,01bh,001h,001h,004h,000h	; 1779  ........i.&.....
	defb 001h,00ch,000h,001h,004h,069h,000h,0b0h,017h,001h,001h,00bh,000h,002h,004h,069h	; 1789  .....i.........i
	defb 001h,090h,018h,002h,001h,00dh,004h,002h,004h,069h,002h,09bh,019h,003h,00eh,00dh	; 1799  .........i......
	defb 004h,000h,004h,069h,002h,026h,01bh,000h,0e5h,02eh,031h,0e7h,02ch,0ebh,033h,035h	; 17a9  ...i.&....1.,.35
	defb 0e7h,02eh,0e5h,031h,0e7h,033h,0ebh,031h,02ch,0e5h,000h,0e5h,02eh,031h,0e7h,02ch	; 17b9  ...1.3.1,....1.,
	defb 0ebh,033h,035h,0e7h,02eh,0e5h,031h,0e7h,033h,0ebh,031h,02ch,0e5h,000h,0e9h,000h	; 17c9  .35...1.3.1,....
	defb 0a7h,000h,0a3h,003h,0a7h,000h,083h,000h,0a5h,083h,002h,02ah,0ebh,027h,0e1h,029h	; 17d9  ...........*.'.)
	defb 02ah,0e3h,02eh,0e0h,031h,02eh,02ah,0e3h,029h,02ah,0ebh,027h,0e1h,029h,02ah,0e3h	; 17e9  *...1.*.)*.'.)*.
	defb 02eh,02ah,029h,02eh,0e1h,031h,033h,036h,033h,031h,033h,031h,02eh,031h,02eh,02ch	; 17f9  .*)..1363131.1.,
	defb 02eh,02ah,029h,025h,027h,0e0h,025h,027h,0deh,008h,029h,0e5h,02ah,02eh,02ah,0ebh	; 1809  .*)%'.%'..).*.*.
	defb 027h,0e1h,029h,02ah,0e3h,02eh,02ah,029h,02ah,0ebh,027h,0e1h,029h,02ah,0e3h,033h	; 1819  '.)*..*)*.'.)*.3
	defb 035h,036h,033h,0e1h,036h,03ah,036h,035h,036h,035h,031h,02eh,033h,03ah,033h,02eh	; 1829  563.6:65651.3:3.
	defb 033h,03ah,033h,027h,0e5h,029h,02ah,02eh,0a7h,000h,0a3h,005h,0a7h,000h,083h,006h	; 1839  3:3'.)*.........
	defb 0a5h,083h,001h,02fh,0ebh,031h,033h,0e5h,031h,0ebh,02fh,02eh,0e5h,02fh,0ebh,031h	; 1849  .../.13.1./../.1
	defb 033h,0e5h,036h,0ebh,033h,031h,0e5h,02fh,0ebh,031h,033h,0e5h,036h,0ebh,033h,036h	; 1859  3.6.31./.13.6.36
	defb 0e5h,02ah,0ebh,02ch,02eh,0e5h,02ah,0e1h,036h,033h,031h,033h,031h,02fh,02eh,02ch	; 1869  .*.,..*.63131/.,
	defb 02eh,02ch,02ah,027h,02ah,027h,025h,0a7h,000h,0a3h,007h,0a7h,000h,083h,006h,0a5h	; 1879  .,*'*'%.........
	defb 083h,002h,080h,0c3h,017h,000h,0e2h,000h,0e5h,029h,02ch,0e7h,027h,0ebh,02eh,031h	; 1889  .........),.'..1
	defb 0e7h,029h,0e5h,02ch,0e7h,02eh,0ebh,02ch,027h,0e5h,000h,0e5h,029h,02ch,0e7h,027h	; 1899  .).,...,'...),.'
	defb 0ebh,02eh,031h,0e7h,029h,0e5h,02ch,0e7h,02eh,0e1h,02ah,029h,02ah,029h,027h,02eh	; 18a9  ..1.).,...*)*)'.
	defb 02ah,029h,02ah,029h,027h,022h,020h,022h,025h,0a7h,003h,0a3h,007h,08ah,001h,089h	; 18b9  *)*)'" "%.......
	defb 007h,088h,002h,027h,027h,029h,02ah,02eh,02ah,029h,022h,027h,027h,029h,02ah,02eh	; 18c9  ...'')*.*)"'')*.
	defb 02ah,029h,022h,027h,027h,029h,02ah,02eh,02ah,029h,025h,027h,027h,029h,02ah,02ch	; 18d9  *)"'')*.*)%'')*,
	defb 02eh,02fh,031h,0a7h,003h,0a3h,002h,08ah,0ffh,089h,0f9h,088h,000h,027h,0ebh,023h	; 18e9  ./1..........'.#
	defb 0e1h,025h,027h,0e3h,02ah,027h,025h,027h,0ebh,023h,0e1h,025h,027h,0e3h,02ah,027h	; 18f9  .%'.*'%'.#.%'.*'
	defb 025h,08ah,0ffh,000h,0e2h,02eh,0e1h,031h,033h,036h,033h,031h,033h,031h,02eh,031h	; 1909  %......1363131.1
	defb 02eh,02ch,02eh,02ah,029h,0e0h,08ah,001h,022h,0e5h,023h,025h,02ah,033h,0ebh,02fh	; 1919  .,.*)...".#%*3./
	defb 0e1h,031h,033h,0e3h,036h,0e0h,03ah,036h,033h,0e3h,031h,033h,0ebh,02fh,0e1h,031h	; 1929  .13.6.:63.13./.1
	defb 033h,0e3h,036h,038h,03ah,08ah,0ffh,000h,0e2h,033h,0e1h,036h,03ah,036h,035h,036h	; 1939  3.68:....3.6:656
	defb 035h,031h,02eh,033h,03ah,033h,02eh,033h,03ah,0e0h,08ah,001h,02ah,0e5h,02ch,02eh	; 1949  51.3:3.3:...*.,.
	defb 031h,0a7h,003h,0a3h,005h,028h,0ebh,02ah,02ch,0e5h,02ah,0ebh,028h,027h,0e5h,028h	; 1959  1....(.*,.*.('.(
	defb 0ebh,02ah,02ch,0e5h,02fh,0ebh,02ch,02ah,0e5h,02ch,0ebh,02eh,02fh,0e5h,031h,0ebh	; 1969  .*,./.,*.,../.1.
	defb 02eh,031h,0e5h,025h,0ebh,029h,02ah,0e5h,000h,0e2h,02ah,0e1h,036h,033h,031h,033h	; 1979  .1.%.)*...*.6313
	defb 031h,02fh,02eh,02ch,02eh,02ch,02ah,027h,02ah,027h,0e0h,0a7h,003h,0a3h,008h,080h	; 1989  1/.,.,*'*'......
	defb 0a3h,018h,016h,0e3h,016h,0e1h,016h,016h,0e3h,016h,0e1h,016h,016h,0e3h,016h,0e1h	; 1999  ................
	defb 016h,016h,0e3h,016h,0e1h,016h,016h,0e3h,016h,0e1h,016h,016h,0e3h,016h,0e1h,016h	; 19a9  ................
	defb 016h,0e3h,016h,0e1h,016h,01bh,029h,018h,014h,016h,0e3h,016h,0e1h,016h,016h,0e3h	; 19b9  ......).........
	defb 016h,0e1h,016h,016h,0e3h,016h,0e1h,016h,016h,024h,025h,014h,016h,0e3h,016h,0e1h	; 19c9  .........$%.....
	defb 016h,019h,0e3h,019h,0e1h,019h,01bh,0e3h,01bh,0e1h,01bh,01dh,0e3h,01dh,0e1h,01dh	; 19d9  ................
	defb 016h,0e3h,022h,0e1h,022h,016h,0e3h,022h,0e1h,022h,016h,0e3h,022h,0e1h,022h,016h	; 19e9  ..".".."."..".".
	defb 016h,022h,022h,016h,0e3h,022h,0e1h,022h,016h,0e3h,022h,0e1h,022h,016h,0e3h,022h	; 19f9  ."".."."..".".."
	defb 0e1h,022h,016h,016h,022h,022h,016h,0e3h,022h,0e1h,022h,016h,0e3h,022h,0e1h,022h	; 1a09  ."..""..".".."."
	defb 016h,0e3h,022h,0e1h,022h,016h,016h,022h,022h,00fh,0e3h,01bh,0e1h,01bh,012h,0e3h	; 1a19  ..".".."".......
	defb 01eh,0e1h,01eh,014h,0e3h,020h,0e1h,020h,018h,0e3h,024h,0e1h,024h,016h,0e3h,016h	; 1a29  ..... . ..$.$...
	defb 0e1h,016h,016h,0e3h,020h,0e1h,02eh,016h,0e3h,016h,0e1h,016h,016h,019h,01dh,014h	; 1a39  .... ...........
	defb 016h,0e3h,016h,0e1h,016h,016h,0e3h,020h,0e1h,02eh,016h,029h,025h,022h,027h,024h	; 1a49  ....... ...)%"'$
	defb 020h,01bh,017h,0e3h,017h,000h,0e5h,000h,0e3h,016h,0e1h,022h,017h,0e3h,01bh,019h	; 1a59   .........."....
	defb 019h,000h,0e5h,000h,019h,01bh,0e3h,025h,0e1h,027h,000h,0e3h,01bh,0eah,01bh,0e1h	; 1a69  .......%.'......
	defb 01bh,0e3h,01eh,022h,00fh,01bh,0e1h,01bh,011h,0e3h,01dh,0e1h,01dh,012h,0e3h,01eh	; 1a79  ..."............
	defb 0e1h,01eh,016h,0e3h,022h,0e1h,022h,017h,0e3h,017h,000h,0e5h,000h,0e3h,016h,0e1h	; 1a89  ....".".........
	defb 022h,017h,0e3h,01bh,019h,019h,000h,0e5h,000h,019h,01bh,0e3h,025h,0e1h,027h,000h	; 1a99  "...........%.'.
	defb 0e3h,01bh,0eah,01bh,0e1h,01bh,0e3h,01eh,022h,00fh,01bh,0e1h,01bh,011h,0e3h,01dh	; 1aa9  ........".......
	defb 0e1h,01dh,012h,0e3h,01eh,0e1h,01eh,016h,0e3h,022h,0e1h,022h,010h,0e3h,01ch,010h	; 1ab9  ........."."....
	defb 01ch,010h,01ch,010h,01ch,0e1h,028h,010h,0e3h,01ch,010h,01ch,010h,01ch,010h,0e1h	; 1ac9  ......(.........
	defb 01ch,028h,010h,012h,0e3h,01eh,012h,01eh,012h,01eh,012h,0e1h,022h,025h,01eh,012h	; 1ad9  .(.........."%..
	defb 0e3h,01eh,012h,01eh,012h,0e1h,012h,01eh,02ah,012h,012h,01eh,02ah,010h,0e3h,01ch	; 1ae9  ........*...*...
	defb 010h,01ch,010h,01ch,010h,01ch,0e1h,028h,010h,0e3h,01ch,010h,01ch,010h,01ch,010h	; 1af9  .......(........
	defb 0e1h,010h,028h,010h,012h,0e3h,01eh,012h,01eh,012h,01eh,012h,01eh,012h,01eh,010h	; 1b09  ..(.............
	defb 01ch,00fh,0e1h,00fh,01bh,027h,00dh,019h,025h,031h,080h,0e9h,019h,0c1h,0e3h,0c2h	; 1b19  .....'..%1......
	defb 0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0c1h,0c2h,0c2h	; 1b29  ................
	defb 0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h	; 1b39  ................
	defb 0c1h,0c0h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h	; 1b49  ................
	defb 0e1h,0c2h,0c1h,0c1h,0c2h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c0h,0e1h,0c2h	; 1b59  ................
	defb 0c0h,0c0h,0c2h,0c0h,0c0h,0c1h,0c0h,0c0h,08dh,010h,002h,0c1h,0e3h,0c2h,0e1h,0c2h	; 1b69  ................
	defb 0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h	; 1b79  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h	; 1b89  ................
	defb 0c0h,0e1h,0c0h,081h,010h,074h,01bh,08dh,010h,006h,0c1h,0e3h,0c2h,0e1h,0c2h,081h	; 1b99  .....t..........
	defb 010h,0a3h,01bh,0c0h,0c0h,0c0h,0c1h,0c0h,0c0h,0c0h,0c0h,08dh,010h,003h,0c1h,0e3h	; 1ba9  ................
	defb 0c1h,0c3h,0c1h,0c1h,0c2h,0e1h,0c2h,0c0h,0e3h,0c3h,081h,010h,0b7h,01bh,0c1h,0c2h	; 1bb9  ................
	defb 0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c0h,0e1h	; 1bc9  ................
	defb 0c0h,08dh,010h,003h,0c1h,0e3h,0c1h,0c3h,0c1h,0c1h,0c2h,0e1h,0c2h,0c0h,0e3h,0c3h	; 1bd9  ................
	defb 081h,010h,0ddh,01bh,0c1h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h	; 1be9  ................
	defb 0e1h,0c0h,0c0h,0c0h,0e3h,0c0h,0e1h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h	; 1bf9  ................
	defb 0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h	; 1c09  ................
	defb 0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c0h,0c1h	; 1c19  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h	; 1c29  ................
	defb 0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c0h	; 1c39  ................
	defb 0e1h,0c0h,0c0h,0c0h,0e3h,0c0h,0e1h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h	; 1c49  ................
	defb 0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h	; 1c59  ................
	defb 0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c0h,0c1h	; 1c69  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h	; 1c79  ................
	defb 0c2h,0e1h,0c2h,0c1h,0e3h,0c0h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c0h,0c1h,0e3h,0c0h	; 1c89  ................
	defb 0e1h,0c0h,0c0h,0c0h,0e3h,0c0h,0e1h,080h,071h,01bh,000h,0deh,005h,000h,0e5h,02eh	; 1c99  ........q.......
	defb 031h,0e7h,02ch,0ebh,033h,035h,0e7h,02eh,0e5h,031h,0e7h,033h,0ebh,031h,02ch,0e5h	; 1ca9  1.,.35...1.3.1,.
	defb 000h,0e5h,02eh,031h,0e7h,02ch,0ebh,033h,035h,0e7h,02eh,0e5h,031h,0e7h,033h,0ebh	; 1cb9  ...1.,.35...1.3.
	defb 031h,02ch,0e5h,089h,007h,088h,002h,027h,0e1h,027h,029h,02ah,02eh,02ah,029h,022h	; 1cc9  1,.....'.')*.*)"
	defb 027h,027h,029h,02ah,02eh,02ah,029h,022h,027h,027h,029h,02ah,02eh,02ah,029h,025h	; 1cd9  '')*.*)"'')*.*)%
	defb 027h,027h,029h,02ah,02ch,02eh,02fh,031h,088h,000h,089h,0f9h,0a3h,003h,083h,000h	; 1ce9  '')*,./1........
	defb 02ah,0ebh,027h,0e1h,029h,02ah,0e3h,02eh,0e0h,031h,02eh,02ah,0e3h,029h,02ah,0ebh	; 1cf9  *.'.)*...1.*.)*.
	defb 027h,0e1h,029h,02ah,0e3h,02eh,02ah,029h,000h,0e9h,027h,0e0h,025h,027h,0deh,008h	; 1d09  '.)*..*)..'.%'..
	defb 029h,0e5h,02ah,02eh,02ah,0ebh,027h,0e1h,029h,02ah,0e3h,02eh,02ah,029h,02ah,0ebh	; 1d19  ).*.*.'.)*..*)*.
	defb 027h,0e1h,029h,02ah,0e3h,033h,035h,036h,000h,0e9h,027h,0e5h,029h,02ah,02eh,0a3h	; 1d29  '.)*.356..'.)*..
	defb 005h,083h,006h,02fh,0ebh,031h,033h,0e5h,031h,0ebh,02fh,02eh,0e5h,02fh,0ebh,031h	; 1d39  .../.13.1./../.1
	defb 033h,0e5h,036h,0ebh,033h,031h,0e5h,02fh,0ebh,031h,033h,0e5h,036h,0ebh,033h,036h	; 1d49  3.6.31./.13.6.36
	defb 0e5h,02ah,0ebh,02ch,02eh,0e5h,02ah,0e1h,036h,033h,031h,033h,031h,02fh,02eh,02ch	; 1d59  .*.,..*.63131/.,
	defb 02eh,02ch,02ah,027h,02ah,027h,025h,0a3h,007h,083h,006h,080h,0b9h,01ch,087h,0ceh	; 1d69  .,*'*'%.........
	defb 01dh,000h,001h,00eh,009h,001h,000h,088h,000h,0fah,01dh,007h,000h,001h,001h,00dh	; 1d79  ................
	defb 009h,001h,00ch,088h,001h,0fah,01dh,007h,000h,002h,001h,00ch,009h,001h,000h,088h	; 1d89  ................
	defb 002h,0f7h,01dh,007h,000h,003h,001h,00eh,002h,000h,000h,088h,003h,0aah,01eh,002h	; 1d99  ................
	defb 000h,004h,001h,00dh,009h,000h,000h,088h,004h,0eeh,01eh,00eh,000h,005h,001h,00ch	; 1da9  ................
	defb 009h,000h,000h,088h,005h,0eeh,01eh,00fh,000h,006h,002h,00dh,004h,000h,000h,088h	; 1db9  ................
	defb 006h,032h,01fh,001h,001h,004h,000h,001h,00dh,004h,002h,0feh,088h,000h,0fah,01dh	; 1dc9  .2..............
	defb 001h,001h,00ch,003h,001h,0feh,088h,001h,0aah,01eh,002h,001h,00ch,009h,000h,0feh	; 1dd9  ................
	defb 088h,002h,0eeh,01eh,003h,00eh,00dh,009h,000h,000h,088h,002h,063h,01fh,000h,0deh	; 1de9  ............c...
	defb 005h,000h,0e3h,02eh,02eh,02eh,02ch,0e1h,02dh,02eh,0e3h,02ch,0e1h,02dh,02eh,0e3h	; 1df9  ......,.-..,.-..
	defb 031h,0e1h,02eh,02ch,02eh,035h,0e3h,02eh,0e1h,030h,031h,0e3h,030h,02eh,030h,0e1h	; 1e09  1..,.5...01.0.0.
	defb 031h,000h,0e3h,02dh,02dh,02dh,02bh,0e1h,02ch,02dh,0e3h,02bh,0e1h,02ch,02dh,0e3h	; 1e19  1..---+.,-.+.,-.
	defb 030h,02dh,02bh,02dh,034h,028h,0e1h,029h,02ah,02bh,02ch,02dh,000h,0e3h,02eh,02eh	; 1e29  0-+-4(.)*+,-....
	defb 02eh,02ch,0e1h,02dh,02eh,0e3h,02ch,0e1h,02dh,02eh,0e3h,031h,0e1h,02eh,02ch,02eh	; 1e39  .,.-..,.-..1..,.
	defb 035h,0e3h,02eh,0e1h,030h,031h,0e3h,030h,02eh,030h,0e1h,031h,000h,0e3h,02dh,02dh	; 1e49  5...01.0.0.1..--
	defb 02dh,02bh,0e1h,02ch,02dh,0e3h,02bh,0e1h,02ch,02dh,0e3h,030h,02dh,02bh,02dh,034h	; 1e59  -+.,-.+.,-.0-+-4
	defb 028h,0e1h,029h,02ah,02bh,02ch,02dh,02eh,02ch,02eh,030h,0deh,009h,031h,0deh,015h	; 1e69  (.)*+,-.,.0..1..
	defb 02eh,0e1h,035h,02eh,031h,030h,031h,033h,031h,030h,031h,033h,031h,030h,031h,033h	; 1e79  ..5.101310131013
	defb 035h,033h,031h,030h,02dh,02eh,030h,028h,0deh,01eh,02dh,0e1h,02eh,030h,02dh,02eh	; 1e89  5310-.0(..-..0-.
	defb 030h,028h,02dh,02eh,030h,028h,02fh,028h,032h,028h,030h,028h,02fh,029h,080h,0fah	; 1e99  0(-.0(/(2(0(/)..
	defb 01dh,022h,0e1h,031h,027h,035h,022h,031h,027h,035h,022h,031h,027h,035h,022h,031h	; 1ea9  .".1'5"1'5"1'5"1
	defb 027h,035h,022h,031h,027h,035h,022h,031h,027h,035h,022h,031h,027h,035h,022h,031h	; 1eb9  '5"1'5"1'5"1'5"1
	defb 027h,035h,021h,030h,026h,034h,021h,030h,026h,034h,021h,030h,026h,034h,021h,030h	; 1ec9  '5!0&4!0&4!0&4!0
	defb 026h,034h,021h,030h,026h,034h,021h,030h,026h,034h,021h,030h,026h,034h,021h,030h	; 1ed9  &4!0&4!0&4!0&4!0
	defb 026h,034h,080h,0aah,01eh,016h,0e1h,016h,01bh,01dh,016h,016h,020h,022h,016h,016h	; 1ee9  &4.......... "..
	defb 01bh,01dh,016h,016h,024h,025h,016h,016h,01bh,01dh,016h,016h,020h,022h,016h,016h	; 1ef9  ....$%...... "..
	defb 01bh,01dh,016h,016h,022h,02eh,015h,015h,01ah,01ch,015h,015h,01fh,021h,015h,015h	; 1f09  ...."........!..
	defb 01ah,01ch,015h,015h,023h,024h,015h,015h,01ah,01ch,015h,015h,01fh,021h,015h,021h	; 1f19  ....#$.......!.!
	defb 020h,01fh,01eh,01dh,01ch,01bh,080h,0eeh,01eh,0c1h,0e3h,0c3h,0c0h,0c3h,0c1h,0c3h	; 1f29   ...............
	defb 0c0h,0c3h,0c1h,0c3h,0c0h,0c3h,0c1h,0e1h,0c0h,0c1h,0c1h,0c0h,0c0h,0c0h,0c0h,0c1h	; 1f39  ................
	defb 0e3h,0c3h,0c0h,0c3h,0c1h,0c3h,0c0h,0c3h,0c1h,0c3h,0c0h,0e1h,0c0h,0c0h,0c0h,0c1h	; 1f49  ................
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,032h,01fh,000h,0e5h,0c0h,080h,063h,01fh	; 1f59  ........2.....c.
	defb 087h,0c0h,01fh,000h,001h,00eh,009h,001h,001h,07bh,000h,0ech,01fh,007h,000h,001h	; 1f69  .........{......
	defb 001h,00dh,009h,001h,001h,07bh,001h,0e9h,01fh,007h,000h,002h,001h,00ch,009h,001h	; 1f79  .....{..........
	defb 00dh,07bh,002h,0ech,01fh,007h,000h,003h,001h,00dh,009h,000h,0fch,07bh,003h,0e8h	; 1f89  .{...........{..
	defb 020h,007h,000h,004h,001h,00ch,009h,000h,001h,07bh,004h,0e0h,021h,00eh,000h,005h	; 1f99   ........{..!...
	defb 001h,00ch,009h,000h,001h,07bh,005h,0e0h,021h,00dh,000h,006h,002h,00eh,004h,000h	; 1fa9  .....{..!.......
	defb 000h,07bh,006h,024h,022h,001h,001h,004h,000h,001h,00ch,004h,001h,0ffh,07bh,000h	; 1fb9  .{.$".........{.
	defb 0ech,01fh,001h,001h,00ch,004h,000h,0fah,07bh,001h,0e8h,020h,002h,001h,00dh,004h	; 1fc9  ........{.. ....
	defb 000h,0ffh,07bh,002h,0e0h,021h,003h,00eh,00dh,004h,000h,000h,07bh,002h,024h,022h	; 1fd9  ..{..!......{.$"
	defb 000h,0deh,005h,02ah,0e1h,02ah,025h,02ah,02ah,025h,02ah,02dh,02fh,02dh,02ch,02dh	; 1fe9  ...*.*%**%*-/-,-
	defb 02fh,02dh,02fh,031h,02ah,02ah,025h,02ah,02ah,025h,02ah,02dh,02fh,02dh,02ch,02dh	; 1ff9  /-/1**%**%*-/-,-
	defb 02fh,02dh,02fh,031h,026h,02ah,02dh,031h,02fh,02dh,02ch,028h,026h,02ah,02dh,031h	; 2009  /-/1&*-1/-,(&*-1
	defb 02fh,02dh,02ch,02ah,028h,034h,028h,032h,028h,031h,028h,02fh,01ch,01eh,020h,021h	; 2019  /-,*(4(2(1(/.. !
	defb 023h,021h,020h,01ch,02ah,02ah,025h,02ah,02ah,025h,02ah,02dh,02fh,02dh,02ch,02dh	; 2029  #! .**%**%*-/-,-
	defb 02fh,02dh,02fh,031h,02ah,02ah,025h,02ah,02ah,025h,02ah,02dh,02fh,02dh,02ch,02dh	; 2039  /-/1**%**%*-/-,-
	defb 02fh,02dh,02fh,031h,026h,02ah,02dh,031h,02fh,02dh,02ch,028h,026h,02ah,02dh,031h	; 2049  /-/1&*-1/-,(&*-1
	defb 02fh,02dh,02ch,02ah,028h,034h,028h,032h,028h,031h,028h,02fh,01ch,01eh,020h,021h	; 2059  /-,*(4(2(1(/.. !
	defb 023h,021h,020h,01ch,02ch,02ah,02dh,031h,034h,032h,031h,02dh,02ch,02ah,02dh,031h	; 2069  #! .,*-1421-,*-1
	defb 034h,032h,031h,02dh,02ch,02dh,02fh,028h,0deh,01bh,028h,0e1h,02ah,02ch,02dh,02fh	; 2079  421-,-/(..(.*,-/
	defb 0e5h,02dh,02ch,028h,034h,0e1h,032h,031h,02dh,02ch,02ah,028h,025h,01ch,0a3h,002h	; 2089  .-,(4.21-,*(%...
	defb 0a7h,002h,0a3h,007h,089h,00ch,01eh,020h,021h,023h,025h,028h,02ch,0a3h,007h,089h	; 2099  ....... !#%(,...
	defb 0f4h,031h,02fh,02dh,02ch,0e3h,028h,025h,025h,0e1h,031h,025h,02fh,025h,031h,025h	; 20a9  .1/-,.(%%.1%/%1%
	defb 031h,02fh,02dh,02ch,0e3h,028h,025h,025h,0e1h,031h,025h,02fh,025h,031h,025h,028h	; 20b9  1/-,.(%%.1%/%1%(
	defb 034h,032h,031h,0e3h,032h,034h,0e1h,028h,034h,032h,031h,0e3h,02fh,02dh,0e1h,02ch	; 20c9  421.24.(421./-.,
	defb 02ch,02dh,02fh,02ch,028h,034h,02fh,02dh,0e3h,02ch,02ah,028h,080h,0ech,01fh,02ah	; 20d9  ,-/,(4/-.,*(...*
	defb 0e1h,02ah,025h,02ah,02ah,025h,02ah,02dh,02fh,02dh,02ch,02dh,02fh,02dh,02fh,031h	; 20e9  .*%**%*-/-,-/-/1
	defb 02ah,02ah,025h,02ah,02ah,025h,02ah,02dh,02fh,02dh,02ch,02dh,02fh,02dh,02fh,031h	; 20f9  **%**%*-/-,-/-/1
	defb 026h,02ah,02dh,031h,02fh,02dh,02ch,028h,026h,02ah,02dh,031h,02fh,02dh,02ch,02ah	; 2109  &*-1/-,(&*-1/-,*
	defb 028h,034h,028h,032h,028h,031h,028h,02fh,01ch,01eh,020h,021h,023h,021h,020h,01ch	; 2119  (4(2(1(/.. !#! .
	defb 036h,036h,031h,036h,036h,031h,036h,039h,03bh,039h,038h,039h,03bh,039h,03bh,03dh	; 2129  66166169;989;9;=
	defb 036h,036h,031h,036h,036h,031h,036h,039h,03bh,039h,038h,039h,03bh,039h,03bh,03dh	; 2139  66166169;989;9;=
	defb 032h,036h,039h,03dh,03bh,039h,038h,034h,032h,036h,039h,03dh,03bh,039h,038h,036h	; 2149  269=;984269=;986
	defb 034h,040h,034h,03eh,034h,03dh,034h,03bh,028h,02ah,02ch,02dh,02fh,02dh,02ch,028h	; 2159  4@4>4=4;(*,-/-,(
	defb 02ch,02ah,02dh,031h,034h,032h,031h,02dh,02ch,02ah,02dh,031h,034h,032h,031h,02dh	; 2169  ,*-1421-,*-1421-
	defb 02ch,02dh,02fh,028h,0deh,01bh,028h,0e1h,02ah,02ch,02dh,02fh,0e5h,02dh,02ch,028h	; 2179  ,-/(..(.*,-/.-,(
	defb 034h,0e1h,032h,031h,02dh,02ch,02ah,028h,025h,01ch,0a3h,002h,089h,00ch,01eh,020h	; 2189  4.21-,*(%...... 
	defb 021h,023h,025h,028h,02ch,089h,0f4h,0a3h,007h,031h,02fh,02dh,02ch,0e3h,028h,025h	; 2199  !#%(,....1/-,.(%
	defb 025h,0e1h,031h,025h,02fh,025h,031h,025h,031h,02fh,02dh,02ch,0e3h,028h,025h,025h	; 21a9  %.1%/%1%1/-,.(%%
	defb 0e1h,031h,025h,02fh,025h,031h,025h,028h,034h,032h,031h,0e3h,032h,034h,0e1h,028h	; 21b9  .1%/%1%(421.24.(
	defb 034h,032h,031h,0e3h,02fh,02dh,0e1h,02ch,02ch,02dh,02fh,02ch,028h,034h,02fh,02dh	; 21c9  421./-.,,-/,(4/-
	defb 0e3h,02ch,02ah,028h,080h,0e8h,020h,01eh,0e1h,01eh,021h,01eh,023h,01eh,01eh,025h	; 21d9  .,*(.. ...!.#..%
	defb 01eh,01eh,021h,01eh,01eh,021h,01eh,020h,01ch,01ch,020h,01ch,023h,01ch,01ch,021h	; 21e9  ..!..!. .. .#..!
	defb 01ch,01ch,020h,01ch,01ch,01ch,01eh,020h,01ah,01ah,01eh,01ah,021h,01ah,01ah,023h	; 21f9  .. .... ....!..#
	defb 01ah,01ah,021h,01ah,01ah,01eh,020h,021h,01ch,01ch,020h,01ch,023h,01ch,01ch,026h	; 2209  ..!... !.. .#..&
	defb 01ch,025h,01ch,023h,01ch,020h,021h,023h,080h,0e0h,021h,0c1h,0e3h,0c0h,0c1h,0e1h	; 2219  .%.#. !#..!.....
	defb 0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0c1h,0e1h,0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0c1h,0e1h	; 2229  ................
	defb 0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0c1h,0e1h,0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0c1h,0e1h	; 2239  ................
	defb 0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0c1h,0e1h,0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0c1h,0e1h	; 2249  ................
	defb 0c1h,0c0h,0c1h,0c1h,0e3h,0c0h,0e1h,0c1h,0c0h,0c0h,0c0h,0c0h,080h,024h,022h,087h	; 2259  .............$".
	defb 0bfh,022h,000h,001h,00dh,000h,006h,003h,055h,000h,0ebh,022h,007h,000h,001h,001h	; 2269  ."......U.."....
	defb 00ch,000h,006h,003h,055h,001h,0e8h,022h,007h,000h,002h,001h,00eh,000h,006h,003h	; 2279  ....U.."........
	defb 055h,002h,029h,023h,007h,000h,003h,001h,00ch,000h,006h,003h,055h,003h,026h,023h	; 2289  U.)#........U.&#
	defb 007h,000h,004h,001h,00dh,000h,000h,003h,055h,004h,077h,023h,00eh,000h,005h,001h	; 2299  ........U.w#....
	defb 00eh,009h,000h,003h,055h,005h,077h,023h,00dh,000h,006h,002h,00eh,004h,000h,000h	; 22a9  ....U.w#........
	defb 055h,006h,0b4h,023h,001h,001h,004h,000h,001h,00dh,009h,002h,000h,055h,000h,0ebh	; 22b9  U..#.........U..
	defb 022h,001h,001h,00ch,009h,001h,000h,055h,001h,029h,023h,002h,001h,00ch,009h,000h	; 22c9  "......U.)#.....
	defb 000h,055h,002h,077h,023h,003h,00eh,00dh,004h,000h,000h,055h,002h,0e0h,023h,000h	; 22d9  .U.w#......U..#.
	defb 0deh,005h,000h,0e3h,02fh,0e3h,02fh,000h,02fh,02fh,022h,0e7h,025h,024h,023h,022h	; 22e9  ..../././/".%$#"
	defb 025h,024h,023h,022h,0e5h,029h,02ah,02ch,022h,025h,027h,029h,022h,029h,02ah,02ch	; 22f9  %$#".)*,"%')")*,
	defb 02eh,0e0h,02ah,022h,02eh,0e3h,02ch,02ah,029h,025h,0e1h,08ah,0feh,084h,002h,099h	; 2309  ..*"..,*)%......
	defb 05ah,0e1h,04eh,0deh,01eh,099h,084h,000h,08ah,002h,080h,0edh,022h,000h,0deh,005h	; 2319  Z.N........."...
	defb 000h,0e3h,02ch,02ch,000h,02ch,02ch,01eh,0e7h,022h,021h,020h,01eh,022h,021h,020h	; 2329  ..,,.,,.."! ."! 
	defb 088h,002h,03ah,0e1h,036h,033h,02eh,027h,02ah,02eh,035h,03ah,036h,033h,02eh,027h	; 2339  ..:.63.'*.5:63.'
	defb 02ah,02eh,035h,03ah,036h,033h,02eh,03ah,036h,033h,02eh,029h,02eh,033h,035h,036h	; 2349  *.5:63.:63.).356
	defb 03ah,03dh,041h,0a6h,088h,000h,0a5h,088h,009h,01eh,0e5h,025h,027h,029h,01eh,029h	; 2359  :=A........%').)
	defb 022h,0e1h,024h,025h,024h,022h,021h,020h,01fh,000h,0e5h,080h,029h,023h,00fh,0e3h	; 2369  ".$%$"! ....)#..
	defb 01ch,01ch,00fh,01ch,01ch,01bh,01bh,0e5h,01bh,01bh,01bh,01bh,01bh,01bh,01bh,0e3h	; 2379  ................
	defb 01bh,01bh,0e5h,01bh,01bh,01bh,01bh,01bh,01bh,01bh,0e3h,01bh,01bh,0e5h,01bh,01bh	; 2389  ................
	defb 01bh,01bh,01bh,01bh,01bh,0e3h,01bh,01bh,0e5h,01bh,01bh,01bh,01bh,01bh,01bh,01bh	; 2399  ................
	defb 0e3h,018h,0e0h,017h,016h,015h,014h,013h,080h,077h,023h,0c1h,0e3h,0c0h,0c0h,0c1h	; 23a9  .........w#.....
	defb 0c0h,0c0h,08ah,0feh,08dh,010h,008h,0c0h,0e0h,0c0h,0c0h,0c0h,0e3h,0c0h,0c0h,0e1h	; 23b9  ................
	defb 0c0h,000h,0c0h,0c0h,0c0h,0c0h,0e0h,0c0h,0c0h,0c0h,0e1h,0c0h,081h,010h,0c0h,023h	; 23c9  ...............#
	defb 000h,0e5h,08ah,002h,080h,0b4h,023h,000h,0e3h,0c0h,0c0h,000h,0c0h,0c0h,08dh,010h	; 23d9  ......#.........
	defb 010h,000h,0e5h,0c0h,081h,010h,0eah,023h,000h,080h,0e0h,023h,086h,040h,024h,007h	; 23e9  .......#...#.@$.
	defb 061h,00fh,009h,000h,00ch,064h,000h,062h,024h,007h,000h,008h,041h,00fh,009h,000h	; 23f9  a....d.b$...A...
	defb 00ch,064h,001h,062h,024h,004h,000h,009h,041h,00dh,009h,000h,00ch,064h,002h,05fh	; 2409  .d.b$...A....d._
	defb 024h,007h,000h,00ah,041h,00fh,009h,000h,00ch,064h,003h,072h,024h,007h,000h,00bh	; 2419  $...A....d.r$...
	defb 041h,00dh,009h,000h,00ch,064h,004h,06fh,024h,007h,000h,00ch,041h,00fh,009h,000h	; 2429  A....d.o$...A...
	defb 00ch,064h,005h,07fh,024h,005h,000h,003h,007h,001h,00dh,004h,000h,00ch,064h,000h	; 2439  .d..$.........d.
	defb 062h,024h,008h,001h,00dh,004h,000h,00ch,064h,001h,072h,024h,009h,001h,00dh,004h	; 2449  b$......d.r$....
	defb 000h,00ch,064h,002h,07fh,024h,000h,0deh,005h,02ch,0e2h,02ch,0e0h,02ch,02ch,0e2h	; 2459  ..d..$...,.,.,,.
	defb 02ah,02ah,02ch,035h,0e7h,082h,000h,0deh,005h,029h,0e2h,029h,0e0h,029h,029h,0e2h	; 2469  **,5.....).).)).
	defb 027h,027h,029h,031h,0e7h,082h,019h,0e2h,019h,0e0h,019h,019h,0e2h,022h,022h,024h	; 2479  '')1.........""$
	defb 02ch,0e7h,082h,086h,0d7h,024h,007h,061h,00fh,009h,006h,006h,066h,000h,0f6h,024h	; 2489  ,....$.a....f..$
	defb 005h,000h,008h,041h,00eh,009h,006h,006h,066h,001h,000h,025h,007h,000h,009h,041h	; 2499  ...A....f..%...A
	defb 00fh,009h,006h,006h,066h,002h,000h,025h,004h,000h,00ah,041h,00eh,009h,006h,006h	; 24a9  ....f..%...A....
	defb 066h,003h,0fdh,024h,004h,000h,00bh,041h,00fh,009h,006h,006h,066h,004h,00ah,025h	; 24b9  f..$...A....f..%
	defb 008h,000h,00ch,041h,00dh,009h,006h,006h,066h,005h,007h,025h,008h,000h,003h,007h	; 24c9  ...A....f..%....
	defb 001h,00dh,009h,001h,000h,066h,000h,0f6h,024h,008h,001h,00dh,009h,001h,000h,066h	; 24d9  .....f..$......f
	defb 001h,000h,025h,009h,001h,00dh,009h,001h,000h,066h,002h,00ah,025h,02ah,0e1h,029h	; 24e9  ..%......f..%*.)
	defb 028h,027h,0e7h,082h,000h,0deh,005h,027h,0e1h,025h,024h,023h,0e7h,082h,000h,0deh	; 24f9  ('.....'.%$#....
	defb 005h,024h,0e1h,023h,022h,021h,0e7h,082h,087h,068h,025h,000h,001h,00eh,009h,006h	; 2509  .$.#"!...h%.....
	defb 007h,05fh,000h,08ah,025h,007h,000h,001h,001h,00dh,000h,001h,013h,05fh,001h,08ah	; 2519  ._..%........_..
	defb 025h,004h,000h,002h,001h,00dh,000h,006h,013h,05fh,002h,08ah,025h,00ch,000h,003h	; 2529  %........_..%...
	defb 001h,00ch,009h,006h,007h,05fh,003h,087h,025h,007h,000h,004h,001h,00dh,009h,000h	; 2539  ....._..%.......
	defb 007h,05fh,004h,047h,026h,00eh,000h,005h,001h,00dh,004h,000h,007h,05fh,005h,047h	; 2549  ._.G&........_.G
	defb 026h,00dh,000h,006h,002h,00eh,004h,000h,000h,05fh,006h,0a4h,026h,001h,001h,003h	; 2559  &........_..&...
	defb 000h,001h,00ch,009h,002h,009h,05fh,000h,08ah,025h,001h,001h,00ch,009h,000h,009h	; 2569  ......_..%......
	defb 05fh,001h,047h,026h,002h,002h,00dh,004h,000h,009h,05fh,002h,0a4h,026h,000h,0deh	; 2579  _.G&......_..&..
	defb 005h,027h,0e3h,025h,0e1h,027h,02ah,02ch,02eh,031h,033h,0e3h,031h,02eh,02ah,02eh	; 2589  .'.%.'*,.13.1.*.
	defb 02eh,0e1h,02ch,02eh,031h,02eh,02ch,02ah,0e3h,027h,025h,0e5h,02ch,0e3h,02ch,0e1h	; 2599  ..,.1.,*.'%.,.,.
	defb 02ah,02ch,02eh,02ch,02ah,027h,0e5h,027h,084h,00ch,099h,025h,0e0h,027h,0e2h,099h	; 25a9  *,.,*'.'...%.'..
	defb 084h,000h,02ah,0e1h,02ch,029h,0e3h,027h,025h,0e7h,027h,0e3h,027h,0e1h,025h,084h	; 25b9  ..*.,).'%.'.'.%.
	defb 011h,099h,027h,0e0h,02ah,0e2h,099h,084h,000h,02ch,0e1h,02eh,02ch,02eh,02ch,02ah	; 25c9  ..'.*....,..,.,*
	defb 027h,0e3h,027h,025h,0e1h,027h,025h,022h,020h,022h,025h,029h,02ah,0e5h,027h,027h	; 25d9  '.'%.'%" "%)*.''
	defb 0e3h,027h,0e1h,025h,027h,02ah,02ch,02eh,031h,033h,031h,02ch,02eh,0e5h,02ch,0e1h	; 25e9  .'.%'*,.131,..,.
	defb 02eh,031h,02ch,02eh,02ah,025h,029h,027h,0e5h,027h,027h,0e3h,027h,0e1h,027h,02ah	; 25f9  .1,.*%)'.''.'.'*
	defb 0e3h,027h,027h,027h,0e1h,027h,02ah,0e3h,027h,025h,025h,0e1h,025h,02ah,0e3h,025h	; 2609  .'''.'*.'%%.%*.%
	defb 025h,025h,0e1h,025h,02ah,0e3h,025h,027h,027h,0e1h,027h,02ah,0e3h,027h,027h,027h	; 2619  %%.%*.%''.'*.'''
	defb 0e1h,027h,02ah,0e3h,027h,025h,025h,0e1h,025h,084h,009h,099h,02ah,0e0h,02ch,0e2h	; 2629  .'*.'%%.%...*.,.
	defb 02ah,0e1h,099h,084h,000h,025h,027h,0e3h,027h,025h,0e5h,080h,08ah,025h,00fh,0e3h	; 2639  *....%'.'%...%..
	defb 016h,012h,016h,00fh,016h,012h,016h,012h,019h,016h,019h,012h,019h,016h,019h,014h	; 2649  ................
	defb 01bh,018h,01bh,014h,01bh,018h,01bh,00dh,014h,011h,014h,00dh,014h,011h,014h,00fh	; 2659  ................
	defb 016h,012h,016h,017h,01eh,01bh,01eh,016h,01dh,019h,01dh,00fh,016h,012h,016h,017h	; 2669  ................
	defb 01eh,01bh,01eh,012h,019h,016h,019h,00dh,014h,011h,014h,01bh,022h,01eh,022h,014h	; 2679  ............".".
	defb 0e5h,014h,014h,014h,012h,0ebh,012h,0e3h,012h,0ebh,012h,0e3h,014h,0e5h,014h,014h	; 2689  ................
	defb 014h,012h,0ebh,012h,0e3h,00fh,0e5h,00dh,080h,047h,026h,0c1h,0e3h,0c2h,0e1h,0c2h	; 2699  .........G&.....
	defb 0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h	; 26a9  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h	; 26b9  ................
	defb 0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h	; 26c9  ................
	defb 0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h	; 26d9  ................
	defb 0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c0h,0e1h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h	; 26e9  ................
	defb 0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h	; 26f9  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h	; 2709  ................
	defb 0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h	; 2719  ................
	defb 0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c0h,0c0h,0c0h,0c1h,0c0h	; 2729  ................
	defb 0c1h,0c2h,0c0h,0c1h,0c0h,0c0h,0c0h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h	; 2739  ................
	defb 0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h	; 2749  ................
	defb 0c2h,0c2h,0e3h,0c0h,0c0h,0c2h,0e1h,0c2h,0c2h,0e3h,0c0h,0c1h,0c2h,0e1h,0c2h,0c1h	; 2759  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h	; 2769  ................
	defb 0c2h,0e1h,0c2h,0c2h,0e3h,0c0h,08ah,0feh,0c0h,0e0h,0c0h,08ah,000h,0c0h,0c0h,0e3h	; 2779  ................
	defb 08ah,003h,0c0h,08ah,0ffh,0c0h,0e1h,0c0h,080h,0a4h,026h,086h,0dfh,027h,000h,001h	; 2789  ..........&..'..
	defb 00eh,000h,001h,004h,04ch,000h,001h,028h,008h,000h,001h,001h,00eh,000h,006h,010h	; 2799  ....L..(........
	defb 04ch,001h,001h,028h,00bh,000h,002h,001h,00ch,000h,001h,004h,04ch,002h,0feh,027h	; 27a9  L..(........L..'
	defb 008h,000h,003h,001h,00dh,000h,001h,004h,04ch,003h,01ah,028h,008h,000h,004h,001h	; 27b9  ........L..(....
	defb 00bh,000h,001h,004h,04ch,004h,017h,028h,008h,000h,005h,001h,00dh,000h,000h,004h	; 27c9  ....L..(........
	defb 04ch,005h,03eh,028h,00eh,000h,083h,000h,001h,00dh,009h,001h,000h,04ch,000h,001h	; 27d9  L.>(.........L..
	defb 028h,001h,001h,00ch,009h,002h,000h,04ch,001h,01ah,028h,002h,001h,00ch,009h,000h	; 27e9  (......L..(.....
	defb 000h,04ch,002h,03eh,028h,000h,0deh,005h,029h,0e5h,027h,025h,022h,01dh,0ebh,019h	; 27f9  .L.>(...).'%"...
	defb 0e1h,01bh,01dh,0e3h,019h,0e1h,01bh,01dh,020h,022h,025h,024h,0e9h,082h,000h,0deh	; 2809  ........ "%$....
	defb 005h,020h,0e1h,022h,025h,027h,02ch,02eh,031h,033h,025h,027h,029h,02ch,02eh,031h	; 2819  . ."%',.13%'),.1
	defb 033h,035h,029h,02ch,02eh,031h,033h,035h,038h,03ah,02eh,031h,033h,035h,038h,03ah	; 2829  35),.1358:.1358:
	defb 03dh,03fh,020h,0e9h,082h,016h,0e7h,014h,012h,014h,016h,0e9h,082h,087h,09dh,028h	; 2839  =? ............(
	defb 000h,001h,00eh,000h,000h,006h,06eh,000h,0c6h,028h,00bh,000h,001h,001h,00dh,009h	; 2849  ......n..(......
	defb 006h,012h,06eh,001h,0c6h,028h,004h,000h,002h,001h,00eh,000h,000h,006h,06eh,002h	; 2859  ..n..(........n.
	defb 00bh,029h,00bh,000h,003h,001h,00dh,009h,000h,012h,06eh,003h,00bh,029h,00bh,000h	; 2869  .)........n..)..
	defb 004h,001h,00dh,009h,000h,006h,06eh,004h,046h,029h,00dh,000h,005h,001h,00dh,009h	; 2879  ......n.F)......
	defb 000h,006h,06eh,005h,046h,029h,00eh,000h,006h,002h,00eh,004h,000h,000h,06eh,006h	; 2889  ..n.F)........n.
	defb 077h,029h,001h,001h,004h,000h,001h,00dh,004h,000h,009h,06eh,000h,0c6h,028h,001h	; 2899  w).........n..(.
	defb 001h,00ch,004h,000h,009h,06eh,001h,00bh,029h,002h,001h,00dh,004h,000h,009h,06eh	; 28a9  .....n..)......n
	defb 002h,046h,029h,003h,00eh,00dh,004h,000h,000h,06eh,001h,077h,029h,000h,0edh,000h	; 28b9  .F)......n.w)...
	defb 0e3h,02ch,0e1h,02ah,029h,0e1h,000h,025h,0e3h,022h,0e1h,024h,025h,027h,029h,0ebh	; 28c9  .,.*)..%.".$%').
	defb 02ch,0e1h,02ah,029h,000h,025h,0e3h,022h,0e1h,024h,025h,027h,029h,0ebh,025h,0e1h	; 28d9  ,.*).%.".$%').%.
	defb 024h,022h,0e3h,024h,0e1h,025h,027h,025h,024h,022h,020h,0e3h,02ch,02ah,029h,022h	; 28e9  $".$.%'%$" .,*)"
	defb 024h,0e1h,025h,027h,025h,024h,022h,020h,024h,027h,024h,02ch,024h,02ch,02ah,080h	; 28f9  $.%'%$" $'$,$,*.
	defb 0cdh,028h,000h,0e9h,020h,0e1h,000h,01dh,0e3h,01eh,0e1h,020h,022h,024h,025h,0e7h	; 2909  .(.. ...... "$%.
	defb 020h,0e1h,000h,01dh,0e3h,01eh,0e1h,020h,022h,024h,025h,0e7h,025h,0e3h,027h,0e1h	; 2919   ...... "$%.%.'.
	defb 029h,02ah,029h,027h,025h,029h,0e3h,029h,027h,025h,025h,027h,0e1h,029h,02ah,029h	; 2929  )*)'%).)'%%'.)*)
	defb 027h,025h,018h,01bh,01eh,01bh,024h,01eh,024h,022h,080h,00dh,029h,019h,0e3h,020h	; 2939  '%....$.$"..).. 
	defb 014h,020h,019h,020h,014h,020h,019h,0e3h,020h,014h,020h,019h,020h,014h,020h,019h	; 2949  . . . .. . . . .
	defb 020h,014h,020h,016h,022h,01dh,022h,012h,01eh,014h,020h,019h,025h,00fh,0e1h,01bh	; 2959   . ."."... .%...
	defb 011h,01dh,012h,0e3h,01eh,00fh,01bh,014h,012h,011h,00fh,080h,04fh,029h,0c1h,0e3h	; 2969  ............O)..
	defb 0c0h,0c1h,0e1h,0c1h,0c0h,0e3h,0c1h,0c0h,0c1h,0c0h,0e1h,0c0h,0c1h,0e3h,0c0h,0c1h	; 2979  ................
	defb 0e1h,0c1h,0c0h,0e3h,0c1h,0c0h,0c1h,0c0h,0c1h,0c0h,0c1h,0e1h,0c1h,0c0h,0e3h,0c1h	; 2989  ................
	defb 0c0h,0c1h,0e1h,0c1h,0c0h,0c0h,0c1h,0e3h,0c0h,0c1h,0e1h,0c1h,0c0h,0e3h,0c1h,0c0h	; 2999  ................
	defb 0c1h,0c0h,0c1h,0c0h,0c1h,0e1h,0c1h,0c0h,0e3h,0c1h,0e1h,0c1h,0c0h,0c1h,0c0h,0dfh	; 29a9  ................
	defb 0c0h,0c0h,0c0h,0e1h,0c0h,0c0h,080h,085h,029h,087h,019h,02ah,000h,001h,00eh,000h	; 29b9  ........)..*....
	defb 001h,004h,040h,000h,045h,02ah,004h,000h,001h,001h,00bh,000h,000h,010h,040h,001h	; 29c9  ..@.E*........@.
	defb 045h,02ah,003h,000h,002h,001h,00ch,000h,001h,004h,040h,002h,042h,02ah,004h,000h	; 29d9  E*........@.B*..
	defb 003h,001h,00dh,000h,001h,004h,040h,003h,081h,02ah,004h,000h,004h,001h,00bh,000h	; 29e9  ......@..*......
	defb 001h,004h,040h,004h,07eh,02ah,004h,000h,005h,001h,00eh,000h,001h,004h,040h,005h	; 29f9  ..@.~*........@.
	defb 0b4h,02ah,00eh,000h,006h,002h,00eh,004h,000h,000h,040h,006h,0e8h,02ah,001h,001h	; 2a09  .*........@..*..
	defb 004h,000h,001h,00dh,009h,002h,001h,040h,000h,045h,02ah,001h,001h,00dh,009h,001h	; 2a19  .......@.E*.....
	defb 001h,040h,001h,081h,02ah,002h,001h,00ch,009h,000h,001h,040h,002h,0b4h,02ah,003h	; 2a29  .@..*......@..*.
	defb 00eh,00dh,004h,000h,000h,040h,002h,0e8h,02ah,000h,0deh,005h,02eh,0ebh,02eh,0e1h	; 2a39  .....@..*.......
	defb 031h,033h,0e3h,035h,033h,02eh,029h,0e1h,02ch,029h,0deh,00ch,027h,0e1h,025h,022h	; 2a49  13.53.).,)..'.%"
	defb 0e3h,025h,027h,029h,02eh,0ebh,02eh,0e1h,031h,033h,0e3h,035h,038h,035h,03ah,0e0h	; 2a59  .%')....13.585:.
	defb 03dh,03ah,0deh,00eh,038h,0e1h,035h,038h,0e0h,03ah,038h,035h,0e1h,033h,031h,02eh	; 2a69  =:..8.58.:85.31.
	defb 031h,033h,080h,045h,02ah,000h,0deh,005h,000h,0e3h,022h,0e1h,024h,025h,0e3h,022h	; 2a79  13.E*.....".$%."
	defb 01dh,0e5h,020h,022h,0e1h,025h,022h,0deh,012h,027h,0e3h,029h,02ch,02eh,000h,022h	; 2a89  .. ".%"..'.),.."
	defb 0e1h,024h,025h,0e3h,022h,020h,0e5h,029h,035h,0e0h,038h,035h,0deh,00eh,027h,0e1h	; 2a99  .$%." .)5.85..'.
	defb 025h,029h,0e5h,01dh,0e1h,020h,022h,025h,080h,081h,02ah,016h,0ebh,016h,0e3h,014h	; 2aa9  %)... "%..*.....
	defb 01bh,0e1h,018h,019h,0e3h,01bh,012h,0ebh,012h,0e1h,016h,014h,0e3h,018h,01bh,014h	; 2ab9  ................
	defb 0e1h,020h,016h,0ebh,016h,0e3h,014h,01bh,0e1h,018h,019h,0e3h,01bh,012h,0e0h,016h	; 2ac9  . ..............
	defb 01dh,0deh,00bh,012h,0e1h,01eh,019h,014h,0e3h,018h,01bh,020h,080h,0b4h,02ah,0c1h	; 2ad9  ........... ..*.
	defb 0eah,0c1h,0e1h,0c0h,08ah,0feh,0c0h,08ah,0feh,0c0h,08ah,0ffh,0c0h,08ah,005h,0c1h	; 2ae9  ................
	defb 0e5h,0c0h,0e1h,08ah,0feh,0c0h,08ah,0feh,0c0h,08ah,0ffh,0c0h,08ah,005h,080h,0e8h	; 2af9  ................
	defb 02ah,087h,061h,02bh,000h,001h,00dh,00fh,001h,004h,05ah,000h,08dh,02bh,007h,000h	; 2b09  *.a+......Z..+..
	defb 001h,001h,00ch,00fh,001h,004h,05ah,001h,08ah,02bh,007h,000h,002h,001h,00fh,000h	; 2b19  ......Z..+......
	defb 001h,010h,05ah,002h,08dh,02bh,004h,000h,003h,001h,00eh,000h,000h,004h,05ah,003h	; 2b29  ..Z..+........Z.
	defb 019h,02ch,002h,000h,004h,001h,00dh,000h,001h,004h,05ah,004h,0a9h,02ch,00eh,000h	; 2b39  .,........Z..,..
	defb 005h,001h,00eh,009h,000h,004h,05ah,005h,0a9h,02ch,00fh,000h,006h,002h,00eh,004h	; 2b49  ......Z..,......
	defb 000h,000h,05ah,006h,070h,02dh,001h,001h,004h,000h,001h,00ch,00fh,002h,006h,05ah	; 2b59  ..Z.p-.........Z
	defb 000h,08dh,02bh,001h,001h,00ch,009h,000h,006h,05ah,001h,019h,02ch,002h,001h,00dh	; 2b69  ..+......Z..,...
	defb 009h,000h,006h,05ah,002h,0a9h,02ch,003h,00eh,00dh,004h,000h,000h,05ah,002h,070h	; 2b79  ...Z..,......Z.p
	defb 02dh,000h,0deh,005h,02ch,0ebh,02ch,0e1h,02eh,031h,0e5h,033h,0deh,008h,031h,0e0h	; 2b89  -...,.,..1.3..1.
	defb 033h,035h,0ebh,035h,0e1h,038h,035h,0e3h,031h,02eh,02ch,031h,0e5h,031h,0e1h,02eh	; 2b99  35.5.85.1.,1.1..
	defb 031h,033h,033h,0e3h,031h,033h,035h,029h,0ebh,027h,0e1h,02ch,02eh,0e3h,02ch,029h	; 2ba9  133.135).'.,..,)
	defb 027h,02ch,0ebh,02ch,0e1h,02eh,031h,0e3h,02eh,031h,033h,035h,0e0h,038h,035h,0deh	; 2bb9  ',.,..1..135.85.
	defb 00eh,033h,0e1h,035h,035h,0e3h,038h,03ah,03dh,02eh,0ebh,031h,0e1h,033h,035h,033h	; 2bc9  .3.55.8:=..1.353
	defb 035h,038h,035h,0e3h,031h,02eh,0e5h,030h,031h,033h,034h,0ebh,033h,0e1h,034h,034h	; 2bd9  585.1..0134.3.44
	defb 0e5h,036h,036h,0e7h,038h,0e5h,031h,034h,0ebh,033h,0e1h,034h,034h,0e5h,036h,035h	; 2be9  .66.8.14.3.44.65
	defb 0e7h,031h,0e5h,02ch,034h,0ebh,033h,0e1h,034h,034h,0e5h,036h,036h,0e7h,038h,0e5h	; 2bf9  .1.,4.3.44.66.8.
	defb 031h,034h,0ebh,033h,0e1h,034h,034h,0e5h,036h,035h,0edh,031h,0e5h,080h,08dh,02bh	; 2c09  14.3.44.65.1...+
	defb 000h,0e3h,020h,0e1h,022h,025h,0e5h,024h,020h,022h,024h,025h,027h,02ch,02ch,0e1h	; 2c19  .. ."%.$ "$%',,.
	defb 029h,02ch,02eh,02eh,0e3h,02ch,02eh,031h,031h,0e5h,02eh,0e3h,033h,0e1h,035h,029h	; 2c29  ),...,.11...3.5)
	defb 0e3h,027h,025h,022h,029h,020h,0e1h,022h,025h,0e5h,024h,020h,022h,024h,025h,027h	; 2c39  .'%") ."%.$ "$%'
	defb 029h,0ebh,02ch,0e1h,02eh,031h,02eh,031h,033h,031h,0e3h,02ch,02ah,0e5h,029h,02ah	; 2c49  ).,..1.131.,*.)*
	defb 02ch,031h,0e7h,031h,033h,0e5h,031h,030h,029h,031h,02dh,0e1h,031h,034h,038h,039h	; 2c59  ,1.13.10)1-.1489
	defb 038h,034h,031h,02dh,02ch,028h,025h,020h,01dh,020h,025h,02ch,031h,02ch,025h,014h	; 2c69  841-,(% . %,1,%.
	defb 019h,01dh,014h,038h,035h,031h,03dh,031h,0e7h,031h,033h,0e5h,031h,030h,029h,031h	; 2c79  ...851=1.13.10)1
	defb 02dh,0e1h,031h,034h,038h,039h,038h,034h,031h,02dh,02ch,028h,025h,020h,01dh,020h	; 2c89  -.1489841-,(% . 
	defb 025h,02ch,031h,02ch,025h,014h,01dh,025h,029h,02ch,029h,02ah,029h,080h,019h,02ch	; 2c99  %,1,%..%),)*)..,
	defb 019h,0ebh,019h,0e3h,018h,0eah,018h,01bh,0e3h,016h,0ebh,016h,0e3h,014h,0ebh,014h	; 2ca9  ................
	defb 0e1h,029h,012h,0e7h,011h,0e5h,011h,0e1h,01bh,01dh,011h,00fh,0e5h,00fh,0e1h,012h	; 2cb9  .)..............
	defb 016h,012h,014h,0e3h,018h,01bh,020h,019h,0ebh,019h,0e3h,018h,0eah,018h,01bh,0e3h	; 2cc9  ...... .........
	defb 016h,0ebh,016h,0e3h,014h,0ebh,014h,0e1h,029h,012h,0e5h,012h,0e1h,01eh,019h,016h	; 2cd9  ........).......
	defb 011h,0ebh,011h,0e1h,029h,00fh,0e5h,00fh,0e1h,012h,016h,012h,014h,0e3h,018h,01bh	; 2ce9  ....)...........
	defb 020h,015h,0e1h,015h,015h,0e3h,021h,0e1h,015h,020h,02dh,017h,0e5h,017h,0e1h,01bh	; 2cf9   .....!.. -.....
	defb 01eh,023h,019h,0ebh,019h,0e3h,019h,0ebh,024h,0e1h,025h,015h,021h,02dh,015h,021h	; 2d09  .#......$.%.!-.!
	defb 015h,020h,02dh,017h,017h,02fh,01eh,017h,01bh,01eh,023h,019h,019h,019h,0e3h,01dh	; 2d19  . -../....#.....
	defb 0e1h,019h,01dh,025h,019h,0e5h,019h,0e1h,019h,031h,019h,015h,015h,015h,0e3h,021h	; 2d29  ...%.....1.....!
	defb 0e1h,015h,020h,02dh,017h,0e5h,017h,0e1h,01bh,01eh,023h,019h,0ebh,019h,0e3h,019h	; 2d39  .. -......#.....
	defb 0ebh,024h,0e1h,025h,015h,021h,02dh,015h,021h,015h,020h,02dh,017h,017h,02fh,01eh	; 2d49  .$.%.!-.!. -../.
	defb 017h,01bh,01eh,023h,019h,019h,019h,0e3h,01dh,0e1h,019h,01dh,025h,019h,0e5h,019h	; 2d59  ...#........%...
	defb 0e1h,019h,031h,019h,080h,0a9h,02ch,0c1h,0e3h,0c2h,0c0h,0c2h,0e1h,0c1h,0c1h,0e3h	; 2d69  ..1...,.........
	defb 0c2h,0c0h,0c3h,0c1h,0c2h,0c0h,0c2h,0e1h,0c1h,0c1h,0e3h,0c2h,0c0h,0c3h,0e1h,0c0h	; 2d79  ................
	defb 0c1h,0e3h,0c2h,0c0h,0c2h,0e1h,0c1h,0c1h,0e3h,0c2h,0c0h,0c3h,0c1h,0c2h,0c0h,0c2h	; 2d89  ................
	defb 0e1h,0c0h,0c0h,0e3h,0c0h,0c0h,0e1h,0c0h,0c2h,0c0h,0c1h,0e3h,0c2h,0c0h,0c2h,0e1h	; 2d99  ................
	defb 0c1h,0c1h,0e3h,0c2h,0c0h,0c3h,0c1h,0c2h,0c0h,0c2h,0e1h,0c1h,0c1h,0e3h,0c2h,0c0h	; 2da9  ................
	defb 0c3h,0e1h,0c0h,0c1h,0e3h,0c2h,0c0h,0c2h,0e1h,0c1h,0c1h,0e3h,0c2h,0c0h,0c3h,0c1h	; 2db9  ................
	defb 0c2h,0c0h,0c2h,0e1h,0c0h,0c0h,0e3h,0c0h,0c0h,0e1h,0c0h,0c2h,0c0h,0c1h,0c2h,0c2h	; 2dc9  ................
	defb 0e0h,0c2h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c3h,0c0h,0c2h,0e1h,0c0h,0c1h	; 2dd9  ................
	defb 0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0c0h	; 2de9  ................
	defb 0c1h,0c0h,0c1h,0c2h,0c2h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c3h,0c0h,0c2h	; 2df9  ................
	defb 0e1h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h,0c1h,0e3h,0c2h,0e1h	; 2e09  ................
	defb 0c0h,0c0h,0c1h,0c0h,0c0h,0c1h,0c2h,0c2h,0e0h,0c2h,0c2h,0c0h,0e3h,0c2h,0e1h,0c2h	; 2e19  ................
	defb 0c1h,0e3h,0c3h,0c0h,0c2h,0e1h,0c0h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0e3h,0c2h,0e1h	; 2e29  ................
	defb 0c2h,0c1h,0e3h,0c2h,0e1h,0c2h,0c0h,0c0h,0c1h,0c0h,0c1h,0c2h,0c2h,0c2h,0c0h,0e3h	; 2e39  ................
	defb 0c2h,0e1h,0c2h,0c1h,0e3h,0c3h,0c0h,0c2h,0e1h,0c0h,0c1h,0e3h,0c2h,0e1h,0c0h,0c0h	; 2e49  ................
	defb 0e3h,0c2h,0e1h,0c0h,0c1h,0c0h,0c0h,0c2h,0c0h,0c0h,0c0h,0c0h,080h,070h,02dh,087h	; 2e59  .............p-.
	defb 0bfh,02eh,000h,001h,00eh,000h,000h,005h,050h,000h,0ebh,02eh,003h,000h,001h,001h	; 2e69  ........P.......
	defb 00dh,009h,000h,005h,050h,001h,0e8h,02eh,003h,000h,002h,001h,00dh,002h,000h,005h	; 2e79  ....P...........
	defb 050h,002h,016h,02fh,00bh,000h,003h,001h,00bh,002h,000h,005h,050h,003h,013h,02fh	; 2e89  P../........P../
	defb 00bh,000h,004h,001h,00dh,000h,000h,005h,050h,004h,05ah,02fh,00eh,000h,005h,002h	; 2e99  ........P.Z/....
	defb 00fh,004h,000h,000h,050h,005h,07dh,02fh,001h,001h,006h,002h,00ch,004h,000h,000h	; 2ea9  ....P.}/........
	defb 050h,006h,0d8h,02fh,001h,001h,004h,000h,001h,00dh,004h,002h,001h,055h,000h,0ebh	; 2eb9  P../.........U..
	defb 02eh,001h,001h,00dh,003h,000h,001h,055h,001h,016h,02fh,002h,001h,00ch,009h,000h	; 2ec9  .......U../.....
	defb 001h,055h,002h,05ah,02fh,003h,00eh,00dh,004h,000h,000h,055h,002h,07dh,02fh,000h	; 2ed9  .U.Z/......U.}/.
	defb 0deh,006h,033h,0e0h,035h,033h,02eh,0deh,018h,02eh,0e3h,031h,033h,035h,0ebh,031h	; 2ee9  ..3.53.....135.1
	defb 0e1h,033h,035h,0e3h,038h,035h,033h,033h,0e0h,035h,033h,02eh,0deh,018h,02eh,0e3h	; 2ef9  .35.8533.53.....
	defb 031h,033h,029h,0e5h,02ch,02eh,031h,080h,0ebh,02eh,000h,0deh,005h,016h,0e1h,016h	; 2f09  13).,.1.........
	defb 019h,019h,01dh,01dh,022h,022h,016h,016h,019h,019h,01dh,01dh,022h,022h,018h,018h	; 2f19  ....""......""..
	defb 01bh,01bh,020h,020h,024h,024h,018h,018h,01bh,01bh,020h,020h,024h,024h,019h,019h	; 2f29  ..  $$....  $$..
	defb 01eh,01eh,022h,022h,025h,025h,019h,019h,01eh,01eh,022h,022h,025h,025h,018h,018h	; 2f39  ..""%%....""%%..
	defb 01bh,01bh,020h,020h,024h,024h,018h,018h,01bh,01bh,020h,020h,024h,024h,080h,016h	; 2f49  ..  $$....  $$..
	defb 02fh,016h,0ebh,016h,0e1h,018h,019h,0e5h,01dh,014h,0ebh,014h,0e1h,016h,018h,0e5h	; 2f59  /...............
	defb 01bh,012h,0ebh,012h,0e1h,014h,016h,0e5h,019h,014h,0ebh,014h,0e1h,016h,018h,0e5h	; 2f69  ................
	defb 01bh,080h,05ah,02fh,0c1h,0e2h,0c1h,0e0h,08ah,0feh,0c0h,0e3h,08ah,001h,0c0h,000h	; 2f79  ..Z/............
	defb 0e2h,08ah,001h,0c1h,0e0h,000h,0e2h,08ah,0feh,0c0h,0e0h,08ah,002h,0c1h,0e3h,08ah	; 2f89  ................
	defb 0feh,0c0h,0e2h,08ah,001h,0c0h,0e0h,08ah,001h,0c1h,0e2h,08ah,0ffh,0c0h,0e0h,08ah	; 2f99  ................
	defb 001h,0c1h,0e2h,0c1h,0e0h,08ah,0feh,0c0h,0e3h,08ah,001h,0c0h,000h,0e2h,08ah,001h	; 2fa9  ................
	defb 0c1h,0e0h,000h,0e2h,08ah,0feh,0c0h,0e0h,08ah,002h,0c1h,0e3h,08ah,0ffh,0c0h,0e2h	; 2fb9  ................
	defb 08ah,001h,0c1h,0e0h,08ah,0ffh,0c0h,0e2h,0c0h,0e0h,08ah,001h,080h,07dh,02fh,0c2h	; 2fc9  .............}/.
	defb 0e2h,0c2h,0e0h,0c3h,0e3h,0c2h,0e2h,0c2h,0e0h,0c2h,0e2h,0c2h,0e0h,0c2h,0e2h,0c2h	; 2fd9  ................
	defb 0e0h,0c3h,0e3h,0c2h,0e2h,0c2h,0e0h,0c3h,0e3h,080h,0d8h,02fh,087h,04ch,030h,000h	; 2fe9  .........../.L0.
	defb 001h,00fh,000h,001h,000h,0c3h,000h,06eh,030h,007h,000h,001h,001h,00dh,000h,001h	; 2ff9  .......n0.......
	defb 000h,0c3h,001h,06bh,030h,007h,000h,002h,001h,00dh,000h,001h,00ch,0c3h,002h,06eh	; 3009  ...k0..........n
	defb 030h,00bh,000h,003h,001h,00bh,000h,001h,00ch,0c3h,003h,06bh,030h,00bh,000h,004h	; 3019  0..........k0...
	defb 001h,00fh,000h,001h,000h,0c3h,004h,089h,030h,007h,000h,005h,001h,00eh,009h,000h	; 3029  ........0.......
	defb 000h,0c3h,005h,0a1h,030h,00fh,000h,006h,002h,00dh,004h,000h,000h,0c3h,006h,0b5h	; 3039  ....0...........
	defb 030h,001h,001h,003h,000h,001h,00dh,000h,002h,000h,0c3h,000h,06eh,030h,001h,001h	; 3049  0...........n0..
	defb 00dh,000h,002h,000h,0c3h,001h,089h,030h,002h,001h,00ch,009h,000h,000h,0c3h,002h	; 3059  .......0........
	defb 0a1h,030h,000h,0deh,008h,08ah,0ffh,084h,012h,099h,01dh,0e1h,041h,0deh,015h,099h	; 3069  .0..........A...
	defb 084h,000h,08ah,001h,088h,009h,031h,0e3h,038h,035h,03dh,0edh,082h,000h,0deh,005h	; 3079  ......1.85=.....
	defb 08ah,0ffh,084h,012h,099h,020h,0e1h,044h,0deh,015h,099h,084h,000h,08ah,001h,088h	; 3089  ..... .D........
	defb 009h,029h,0e3h,030h,02ch,035h,0edh,082h,08dh,010h,018h,035h,0dfh,089h,001h,081h	; 3099  .).0,5.....5....
	defb 010h,0a4h,030h,089h,0e8h,020h,0e3h,020h,01dh,025h,0edh,082h,000h,0e7h,0c0h,0e1h	; 30a9  ..0.. . .%......
	defb 0c0h,0c0h,0e3h,08ah,002h,0c3h,0deh,021h,08ah,0fdh,0c0h,0dfh,0c0h,0c0h,082h,001h	; 30b9  .......!........
	defb 007h,001h,00fh,000h,000h,000h,000h,000h,0d3h,030h,093h,087h,060h,084h,002h,099h	; 30c9  .........0..`...
	defb 08ah,0fch,055h,0e0h,08ah,002h,055h,08ah,002h,055h,0dfh,031h,0e7h,099h,084h,000h	; 30d9  ..U...U..U.1....
	defb 095h,0d6h,030h,082h,001h,007h,001h,00ch,003h,000h,000h,000h,001h,0f8h,030h,094h	; 30e9  ..0...........0.
	defb 081h,093h,084h,0b0h,049h,0dfh,04bh,04dh,095h,0fdh,030h,082h,001h,007h,001h,00dh	; 30f9  ....I.KM..0.....
	defb 002h,000h,000h,000h,001h,010h,031h,033h,0e0h,082h,001h,007h,001h,00dh,000h,000h	; 3109  ......13........
	defb 0f0h,000h,001h,01eh,031h,08dh,010h,005h,052h,0dfh,06ah,0e0h,08ah,0fbh,081h,010h	; 3119  ....1...R.j.....
	defb 021h,031h,082h,001h,007h,001h,00dh,000h,000h,000h,000h,001h,037h,031h,093h,084h	; 3129  !1..........71..
	defb 090h,046h,0e0h,05eh,095h,03ah,031h,082h,001h,007h,001h,00dh,000h,000h,000h,000h	; 3139  .F.^.:1.........
	defb 001h,04ch,031h,094h,084h,031h,0e1h,094h,082h,031h,094h,002h,031h,0e5h,082h,002h	; 3149  .L1..1...1..1...
	defb 007h,061h,00dh,000h,000h,000h,05ah,001h,06fh,031h,008h,041h,00ah,000h,001h,000h	; 3159  .a....Z.o1.A....
	defb 05ah,002h,06dh,031h,000h,0e1h,08dh,010h,004h,094h,084h,019h,0e5h,089h,001h,08ah	; 3169  Z.m1............
	defb 0fch,081h,010h,072h,031h,082h,082h,09ah,031h,007h,001h,00fh,000h,000h,000h,000h	; 3179  ...r1...1.......
	defb 001h,0b3h,031h,00ah,000h,008h,001h,00fh,000h,000h,000h,000h,002h,0afh,031h,00ah	; 3189  ..1...........1.
	defb 000h,002h,006h,001h,00dh,000h,000h,000h,000h,001h,0b3h,031h,007h,001h,00dh,000h	; 3199  ...........1....
	defb 000h,000h,000h,002h,0b1h,031h,097h,005h,097h,001h,099h,08dh,010h,009h,049h,0e0h	; 31a9  .....1........I.
	defb 04ch,081h,010h,0b7h,031h,08dh,010h,009h,049h,0e0h,04ch,0a6h,097h,009h,0a5h,097h	; 31b9  L...1...I.L.....
	defb 0ffh,081h,010h,0c1h,031h,099h,082h,002h,007h,061h,00fh,000h,000h,000h,000h,001h	; 31c9  ....1....a......
	defb 0e5h,031h,008h,042h,00fh,009h,000h,000h,03ch,002h,0f3h,031h,08dh,010h,005h,094h	; 31d9  .1.B....<..1....
	defb 003h,025h,0e7h,08ah,0feh,081h,010h,0e8h,031h,082h,08fh,010h,025h,0e7h,082h,001h	; 31e9  .%......1...%...
	defb 007h,001h,00eh,000h,000h,000h,000h,001h,003h,032h,094h,001h,061h,0e5h,093h,084h	; 31f9  .........2..a...
	defb 030h,019h,0dfh,001h,095h,00ah,032h,082h,001h,007h,001h,00dh,000h,000h,000h,000h	; 3209  0.....2.........
	defb 001h,01ch,032h,052h,0dfh,03dh,082h,001h,009h,003h,00fh,008h,000h,000h,000h,001h	; 3219  ..2R.=..........
	defb 02bh,032h,094h,004h,055h,0edh,091h,001h,082h,001h,008h,001h,00eh,003h,000h,000h	; 3229  +2..U...........
	defb 000h,001h,03dh,032h,049h,0dfh,082h,001h,008h,001h,00eh,003h,000h,006h,000h,001h	; 3239  ..=2I...........
	defb 04bh,032h,049h,0dfh,082h,001h,00dh,000h,002h,000h,0c3h,000h,06eh,030h,001h,001h	; 3249  K2I.........n0..
	defb 00dh,000h,002h,000h,0c3h,001h,089h,030h,002h,001h,00ch,009h,000h,000h,0c3h,002h	; 3259  .......0........
	defb 0a1h,030h,000h,0deh,008h,08ah,0ffh,084h,012h,099h,01dh,0e1h,041h,0deh,015h,099h	; 3269  .0..........A...
	defb 084h,000h,08ah,001h,088h,009h,031h,0e3h,038h,035h,03dh,0edh,082h,000h,0deh,005h	; 3279  ......1.85=.....
	defb 08ah,0ffh,084h,012h,099h,020h,0e1h,044h,0deh,015h,099h,084h,000h,08ah,001h,088h	; 3289  ..... .D........
	defb 009h,029h,0e3h,030h,02ch,035h,0edh,082h,08dh,010h,018h,035h,0dfh,089h,001h,081h	; 3299  .).0,5.....5....
	defb 010h,0a4h,030h,089h,0e8h,020h,0e3h,020h,01dh,025h,0edh,082h,000h,0e7h,0c0h,0e1h	; 32a9  ..0.. . .%......
	defb 0c0h,0c0h,0e3h,08ah,002h,0c3h,0deh,021h,08ah,0fdh,0c0h,0dfh,0c0h,0c0h,082h,001h	; 32b9  .......!........
	defb 007h,001h,00fh,000h,000h,000h,000h,000h,0d3h,030h,093h,087h,060h,084h,002h,099h	; 32c9  .........0..`...
	defb 08ah,0fch,055h,0e0h,08ah,002h,055h,08ah,002h,055h,0dfh,031h,0e7h,099h,084h,000h	; 32d9  ..U...U..U.1....
	defb 095h,0d6h,030h,082h,001h,007h,001h,00ch,003h,000h,000h,000h,001h,0f8h,030h,094h	; 32e9  ..0...........0.
	defb 081h,093h,084h,0b0h,049h,0dfh,04bh,002h,039h,033h,000h,0deh,008h,08ah,0ffh,084h	; 32f9  ....I.K.93......
	defb 012h,099h,01dh,0e1h,041h,0deh,015h,099h,084h,000h,08ah,001h,088h,009h,031h,0e3h	; 3309  ....A.........1.
	defb 038h,035h,03dh,0edh,082h,000h,0deh,005h,08ah,0ffh,084h,012h,099h,020h,0e1h,044h	; 3319  85=.......... .D
	defb 0deh,015h,099h,084h,000h,08ah,001h,088h,009h,029h,0e3h,030h,02ch,035h,0edh,082h	; 3329  .........).0,5..
	defb 08dh,010h,018h,035h,0dfh,089h,001h,081h,010h,03ch,033h,089h,0e8h,020h,0e3h,020h	; 3339  ...5.....<3.. . 
	defb 01dh,025h,0edh,082h,000h,0e7h,0c0h,0e1h,0c0h,0c0h,0e3h,08ah,002h,0c3h,0deh,021h	; 3349  .%.............!
	defb 08ah,0fdh,0c0h,0dfh,0c0h,0c0h,082h,001h,007h,001h,00fh,000h,000h,000h,000h,000h	; 3359  ................
	defb 06bh,033h,093h,087h,060h,084h,002h,099h,08ah,0fch,055h,0e0h,08ah,002h,055h,08ah	; 3369  k3..`.....U...U.
	defb 002h,055h,0dfh,031h,0e7h,099h,084h,000h,095h,06eh,033h,082h,001h,007h,001h,00ch	; 3379  .U.1.....n3.....
	defb 003h,000h,000h,000h,001h,090h,033h,094h,081h,093h,084h,0b0h,049h,0dfh,04bh,04dh	; 3389  ......3.....I.KM
	defb 095h,095h,033h,082h,001h,007h,001h,00dh,002h,000h,000h,000h,001h,0a8h,033h,033h	; 3399  ..3...........33
	defb 0e0h,082h,001h,007h,001h,00dh,000h,000h,0f0h,000h,001h,0b6h,033h,08dh,010h,005h	; 33a9  ............3...
	defb 052h,0dfh,06ah,0e0h,08ah,0fbh,081h,010h,0b9h,033h,082h,001h,007h,001h,00dh,000h	; 33b9  R.j......3......
	defb 000h,000h,000h,001h,0cfh,033h,093h,084h,090h,046h,0e0h,05eh,095h,0d2h,033h,082h	; 33c9  .....3...F.^..3.
	defb 001h,007h,001h,00dh,000h,000h,000h,000h,001h,0e4h,033h,094h,084h,031h,0e1h,094h	; 33d9  ..........3..1..
	defb 082h,031h,094h,002h,031h,0e5h,082h,002h,007h,061h,00dh,000h,000h,000h,05ah,001h	; 33e9  .1..1....a....Z.
	defb 007h,034h,008h,041h,00ah,000h,001h,000h,05ah,002h,005h,034h,000h,0e1h,08dh,010h	; 33f9  .4.A....Z..4....
	defb 004h,094h,084h,019h,0e5h,089h,001h,08ah,0fch,081h,010h,00ah,034h,082h,082h,032h	; 3409  ............4..2
	defb 034h,007h,001h,00fh,000h,000h,000h,000h,001h,04bh,034h,00ah,000h,008h,001h,00fh	; 3419  4........K4.....
	defb 000h,000h,000h,000h,002h,047h,034h,00ah,000h,002h,006h,001h,00dh,000h,000h,000h	; 3429  .....G4.........
	defb 000h,001h,04bh,034h,007h,001h,00dh,000h,000h,000h,000h,002h,049h,034h,097h,005h	; 3439  ..K4........I4..
	defb 097h,001h,099h,08dh,010h,009h,049h,0e0h,04ch,081h,010h,04fh,034h,08dh,010h,009h	; 3449  ......I.L..O4...
	defb 049h,0e0h,04ch,0a6h,097h,009h,0a5h,097h,0ffh,081h,010h,059h,034h,099h,082h,002h	; 3459  I.L........Y4...
	defb 007h,061h,00fh,000h,000h,000h,000h,001h,07dh,034h,008h,042h,00fh,009h,000h,000h	; 3469  .a......}4.B....
	defb 03ch,002h,08bh,034h,08dh,010h,005h,094h,003h,025h,0e7h,08ah,0feh,081h,010h,080h	; 3479  <..4.....%......
	defb 034h,082h,08fh,010h,025h,0e7h,082h,001h,007h,001h,00eh,000h,000h,000h,000h,001h	; 3489  4...%...........
	defb 09bh,034h,094h,001h,061h,0e5h,093h,084h,030h,019h,0dfh,001h,095h,0a2h,034h,082h	; 3499  .4..a...0.....4.
	defb 001h,007h,001h,00dh,000h,000h,000h,000h,001h,0b4h,034h,052h,0dfh,03dh,082h,001h	; 34a9  ..........4R.=..
	defb 009h,003h,00fh,008h,000h,000h,000h,001h,0c3h,034h,094h,004h,055h,0edh,091h,001h	; 34b9  .........4..U...
	defb 082h,001h,008h,001h,00eh,003h,000h,000h,000h,001h,0d5h,034h,049h,0dfh,082h,001h	; 34c9  ...........4I...
	defb 008h,001h,00eh,003h,000h,006h,000h,001h,0e3h,034h,049h,0dfh,082h,001h,00dh,000h	; 34d9  .........4I.....
	defb 002h,000h,0c3h,000h,006h,033h,001h,001h,00dh,000h,002h,000h,0c3h,001h,021h,033h	; 34e9  .....3........!3
	defb 002h,001h,00ch,009h,000h,000h,0c3h	; 34f9
