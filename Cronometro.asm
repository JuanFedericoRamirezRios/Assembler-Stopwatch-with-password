;************************************* Cronometro.asm ***********************************
; Reloj cronometro con el teclado matricial para digitar clave de acceso y tiempo inicial
; con el PIC16F877A.

; TECLADO HEXADECIMAL QUE UTILIZA LA SUBRUTINA Teclado_LeeHex 
; DE LA LIBRERIA TECLADO.INC:
;			  RB4  RB5  RB6  RB7
;		 	   ^    ^    ^    ^
;			|----|----|----|----|
;	RB0 -->	|  1 |  2 |  3 |  F |
;			|----|----|----|----|
;	RB1 -->	|  4 |  5 |  6 |  E |
;			|----|----|----|----|
;	RB2 -->	|  7 |  8 |  9 |  D |
;			|----|----|----|----|
;	RB3 -->	|  A |  0 |  B |  C |
;			|----|----|----|----|

; TECLADO UTILIZADO (nueva serigrafia):
;			  RB4  RB5  RB6  RB7
;		 	   ^    ^    ^    ^
;			|----|----|----|----|
;	RB0 -->	|  1 |  2 |  3 |Nada|
;			|----|----|----|----|
;	RB1 -->	|  4 |  5 |  6 |Nada|
;			|----|----|----|----|
;	RB2 -->	|  7 |  8 |  9 |Nada|
;			|----|----|----|----|
;	RB3 -->	|Rein|  0 | <- |Nada|
;			|----|----|----|----|
; ZONA DE DATOS *************************************************************************

	LIST		P=16F877A
	INCLUDE		<P16F877A.INC>
	__CONFIG	_CP_OFF &  _WDT_OFF & _PWRTE_ON & _XT_OSC

	CBLOCK	0x21	
	digito1
	digito2
	digito3
	editandoDigitoTiempo
	editandoDigitoClave
	contadorSegundo
	contadorMinuto
	teclaPulsada
	reinicioValido
	registroDigito3
	ENDC

#DEFINE	puntoSegundero1	PORTC, 7
#DEFINE puntoSegundero2 PORTD, 7
#DEFINE	clave1			d'1'
#DEFINE	clave2			d'2'
#DEFINE	clave3			d'3'
#DEFINE	clave4			d'4'
; ZONA DE CÓDIGOS ********************************************************************

	ORG		0

	goto	Inicio
TablaTeclasNumero
	addwf	PCL, F
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	return
	goto	TeclaRetroceder
	return
	return
	return
	return
	INCLUDE  <TECLADO.INC>
	INCLUDE	 <DISPLAY_7S.INC>		
	INCLUDE	 <RETARDOS.INC>
Inicio
	bsf		STATUS, RP0				; Ir al banco 1.
	bcf		STATUS, RP1
	movlw	b'00000110'				; Puerto A trabajando como digital.
	movwf	ADCON1
	clrf	TRISA					; Puerto A como salida.
	clrf	TRISC					; Puerto C como salida.
	clrf	TRISD					; Puerto D como salida.
	clrf	TRISE					; Puerto E como salida.
	bcf		STATUS, RP0
	bcf		STATUS, RP1
	call	Teclado_Inicializa	
	call	Reinicio
	call	Digitos_a_displays
Principal
	call	VerificarClaveReinicio
	btfss	reinicioValido, 0		;ReinicioValido == 1?
	goto	Principal				;No
Direccion1							;Si
	call	Reinicio
Direccion2
	call	Teclado_LeeHex				
	btfss	STATUS, C				;Alguna tecla fue pulsada?
	goto	Direccion2				;No
	movwf	teclaPulsada			;Si
;
	movlw	h'A'
	subwf	teclaPulsada, W
	btfsc	STATUS, Z				;teclaPulsada == A?
	goto	Direccion3				;Si
;
	movf	teclaPulsada, W			;No
	call	TablaTeclasNumero				
	call	Teclado_EsperaDejePulsar
	goto	Direccion2
Direccion3
	movlw	d'6'
	subwf	digito2, W
	btfss	STATUS, C				;digito2 >= 6?
	goto	Direccion4				;No
;
	movlw	d'5'					;Si
	movwf	digito2
Direccion4
	call	Digitos_a_displays
Direccion5
;	call	Retardo_1ms				;Retardo para completar un segundo
;	call	Retardo_2ms
;
	call	VerificarClaveReinicio
	btfsc	reinicioValido, 0		;reinicioValido == 1?
	goto	Direccion1				;Si
	incf	contadorSegundo, F		;No
;
	movlw	d'1'					;CORREGIR CON: 	movlw	d'250'
	subwf	contadorSegundo, W
	btfss	STATUS, Z				;contadorSegundo == 250?
	goto	Direccion5				;No
;
	clrf	contadorSegundo			;Si
	incf	contadorMinuto, F
	btfsc	puntoSegundero1			;puntoSegundero esta en uno?		
	goto	Direccion6				;Si
	bsf		puntoSegundero1			;No
	bsf		puntoSegundero2
	goto	Direccion7
Direccion6
	bcf		puntoSegundero1
	bcf		puntoSegundero2
Direccion7
	movlw	d'60'
	subwf	contadorMinuto, W
	btfss	STATUS, Z				;contadorMinuto == 60?
	goto	Direccion5				;No
;
	clrf	contadorMinuto			;Si
;
	movlw	d'9'
	subwf	digito1, W
	btfss	STATUS, Z				;digito1 == 9?
	goto	Direccion8				;No
;
	movlw	d'5'					;Si
	subwf	digito2, W
	btfss	STATUS, Z				;digito2 == 5?
	goto	Direccion8				;No
;
	movlw	d'9'					;Si
	subwf	digito3, W
	btfss	STATUS, Z				;digito3 == 9?
	goto	Direccion8				;No
	goto	Direccion5				;Si
Direccion8
	movlw	d'9'
	subwf	digito1, W
	btfss	STATUS, Z				;digito1 == 9?
	goto	Direccion9				;No
;
	clrf	digito1					;Si
	incf	digito2, F
;
	movlw	d'6'
	subwf	digito2, W
	btfss	STATUS, Z				;digito2 == 6?
	goto	Direccion10				;No
;
	clrf	digito2					;Si
	incf	digito3, F
	goto	Direccion10
Direccion9
	incf	digito1, F
Direccion10
	call	Digitos_a_displays
	goto	Direccion5
;
Reinicio
	clrf	digito1
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
	movlw	b'11111111'
	movwf	PORTA
	movwf	PORTE
	movwf	PORTD
	bsf		puntoSegundero1
	bsf		puntoSegundero2
	movlw	b'00001'
	movwf	editandoDigitoTiempo
	movwf	editandoDigitoClave
	clrf	contadorSegundo
	clrf	contadorMinuto
	clrf	teclaPulsada
	clrf	reinicioValido
	call	Teclado_EsperaDejePulsar
	return
;
Digitos_a_displays
	movf	digito1, W
	call	Numero_a_7Segmentos
	xorlw	b'11111111'
	movwf	PORTC
;
	movf	digito2, W
	call	Numero_a_7Segmentos
	xorlw	b'11111111'
	movwf	PORTD
;
	movf	digito3, W
	call	Numero_a_7Segmentos
	xorlw	b'11111111'
	movwf	registroDigito3
	movwf	PORTA
	swapf	registroDigito3, W
	movwf	PORTE
;
	bsf		puntoSegundero1
	bsf		puntoSegundero2
	return
;
VerificarClaveReinicio
	call	Teclado_LeeHex
	btfss	STATUS, C				;Alguna tecla esta pulsada?
	goto	Direccion11				;No
	movwf	teclaPulsada			;Si
	btfss	editandoDigitoClave, 0	;editandoDigitoClave == 00001?
	goto	Direccion12				;No
;
	movlw	h'A'					;Si
	subwf	teclaPulsada, W
	btfsc	STATUS, Z				;teclaPulsada = A?
	goto	Direccion13				;Si
;
	movlw	clave1					;No
	subwf	teclaPulsada, W
	btfss	STATUS, Z				;teclaPulsada = clave1?
	goto	Direccion14				;No
;
	clrf	reinicioValido			;Si
	movlw	b'00010'
	movwf	editandoDigitoClave
	return
;
Direccion11
	return
;
Direccion13
	return
;
Direccion14
	clrf	reinicioValido
	return
;
Direccion12
	btfss	editandoDigitoClave, 1	;editandoDigitoClave == 00010?
	goto	Direccion15				;No
;
	movlw	clave1
	subwf	teclaPulsada, W
	btfsc	STATUS, Z				;teclaPulsada == clave1?
	goto	Direccion16				;Si
;
	movlw	clave2					;No
	subwf	teclaPulsada, W
	btfss	STATUS, Z				;teclaPulsada == clave2?
	goto	Direccion17				;No
;
	clrf	reinicioValido			;Si
	movlw	b'00100'
	movwf	editandoDigitoClave
	return
;
Direccion16
	return
;
Direccion17
	movlw	b'00001'
	movwf	editandoDigitoClave
	clrf	reinicioValido
	return
;
Direccion15
	btfss	editandoDigitoClave, 2	;editandoDigitoClave == 00100?
	goto	Direccion18				;No
;
	movlw	clave2					;Si
	subwf	teclaPulsada, W
	btfsc	STATUS, Z				;teclaPulsada == clave2?
	goto	Direccion19				;Si
;
	movlw	clave3					;No
	subwf	teclaPulsada, W
	btfss	STATUS, Z				;teclaPulsada == clave3?
	goto	Direccion20				;No
;
	clrf	reinicioValido			;Si
	movlw	b'01000'
	movwf	editandoDigitoClave
	return
;
Direccion19
	return
;
Direccion20
	movlw	b'00001'
	movwf	editandoDigitoClave
	clrf	reinicioValido
	return
;
Direccion18
	btfss	editandoDigitoClave, 3	;editandoDigitoClave == 01000?
	goto	Direccion21				;No
;
	movlw	clave3					;Si
	subwf	teclaPulsada, W
	btfsc	STATUS, Z				;teclaPulsada == clave3?
	goto	Direccion22				;Si
;
	movlw	clave4					;No
	subwf	teclaPulsada, W
	btfss	STATUS, Z				;teclaPulsada == clave4?
	goto	Direccion23				;No
;
	movlw	b'10000'				;Si
	movwf	editandoDigitoClave
	clrf	reinicioValido
	return
;
Direccion22
	return
;
Direccion23
	movlw	b'00001'
	movwf	editandoDigitoClave
	clrf	reinicioValido
	return
;
Direccion21
	btfss	editandoDigitoClave, 4	;editandoDigitoClave == 10000?
	goto	Direccion24				;No
;
	movlw	clave4					;Si
	subwf	teclaPulsada, W
	btfsc	STATUS, Z				;teclaPulsada == clave4?
	goto	Direccion25				;Si
;
	movlw	h'A'					;No
	subwf	teclaPulsada, W
	btfss	STATUS, Z				;teclaPulsada == A?
	goto	Direccion26				;No
;
	movlw	b'00001'				;Si
	movwf	editandoDigitoClave
	bsf		reinicioValido, 0
	return
;
Direccion24
	return
;
Direccion25
	return
;
Direccion26
	movlw	b'00001'
	movwf	editandoDigitoClave
	clrf	reinicioValido
	return
;
TeclaNumero
	movlw	b'001'
	subwf	editandoDigitoTiempo, W
	btfsc	STATUS, Z				;editandoDigitoTiempo == 001?	
	goto	Direccion27				;Si
;
	movlw	b'010'					;No
	subwf	editandoDigitoTiempo, W
	btfsc	STATUS, Z				;editandoDigitoTiempo == 010?
	goto	Direccion28				;Si
;	
	movlw	b'100'					;No
	subwf	editandoDigitoTiempo, W
	btfsc	STATUS, Z				;editandoDigitoTiempo == 100?
	goto	Direccion29				;Si
	return							;No
Direccion27
	movf	teclaPulsada, W
	movwf	digito1
;
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'11111111'
	movwf	PORTA
	movwf	PORTE
;
	movwf	PORTD
;
	bsf		puntoSegundero1
	bsf		puntoSegundero2
;
	movlw	b'010'
	movwf	editandoDigitoTiempo
;
	return
Direccion28
	movf	digito1, W
	movwf	digito2
;
	movf	teclaPulsada, W
	movwf	digito1
;
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'11111111'
	movwf	PORTA
	movwf	PORTE
;
	bsf		puntoSegundero1
	bsf		puntoSegundero2
;
	movlw	b'100'
	movwf	editandoDigitoTiempo
;
	return
Direccion29
	movf	digito2, W
	movwf	digito3
;
	movf	digito1, W
	movwf	digito2
;
	movf	teclaPulsada, W
	movwf	digito1
;
	call	Digitos_a_displays
	clrf	editandoDigitoTiempo
	return
;
TeclaRetroceder
	movf	digito1, F
	btfss	STATUS, Z				;digito1 == 0?
	goto	EditandoDigitos			;No
;
	movf	digito2, F				;Si
	btfss	STATUS, Z				;digito2 == 0?
	goto	EditandoDigitos			;No
;
	movf	digito3, F				;Si
	btfss	STATUS, Z				;digito3 == 0?
	goto	EditandoDigitos			;No
;
	return							;Si
EditandoDigitos
	movlw	b'010'
	subwf	editandoDigitoTiempo, W
	btfsc	STATUS, Z				;editandoDigitoTiempo == 010?
	goto	Direccion30				;Si
;	
	movlw	b'100'					;No
	subwf	editandoDigitoTiempo, W
	btfsc	STATUS, Z				;editandoDigitoTiempo == 100?
	goto	Direccion31				;Si
;
	movlw	b'000'					;No
	subwf	editandoDigitoTiempo, W
	btfsc	STATUS, Z				;editandoDigitoTiempo == 000?
	goto	Direccion32				;Si
;
	return							;No
Direccion30
	clrf	digito1
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'11111111'
	movwf	PORTA
	movwf	PORTE
;
	movwf	PORTD
;
	bsf		puntoSegundero1
	bsf		puntoSegundero2
;
	movlw	b'001'
	movwf	editandoDigitoTiempo
;
	return
Direccion31
	movf	digito2, W
	movwf	digito1
;
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'11111111'
	movwf	PORTA
	movwf	PORTE
;
	movwf	PORTD
;
	bsf		puntoSegundero1
	bsf		puntoSegundero2
;
	movlw 	b'010'
	movwf	editandoDigitoTiempo
;
	return
Direccion32
	movf	digito2, W
	movwf	digito1
;
	movf	digito3, W
	movwf	digito2
;
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'11111111'
	movwf	PORTA
	movwf	PORTE
;
	bsf		puntoSegundero1
	bsf		puntoSegundero2
;
	movlw	b'100'
	movwf	editandoDigitoTiempo
;
	return

	END