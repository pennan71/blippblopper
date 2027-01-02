;======================================================================
; THE BLIPP BLOPPER v0.101 (demo version) - chip tune tracker for ST/STE
; (C) 1991 TKT/Unit 17, written by Niclas Pennskog
;
; Disassembled from v0.89 (BLIPP89C.PRG) after unpacking (LArc's PFX, LZ5).
; Original file name: TRACKER.PRG
;
; Syntax: Devpac 3 / vasm "mot". Assemble WITHOUT optimisation, e.g.
;     vasmm68k_mot -m68000 -no-opt -Ftos -o tracker.prg blipp89c.s
; The number after each label is its offset in the original program.
;======================================================================


; --- System variables and vectors ---
RESET_PC	equ	4
VEC_BUS_ERROR	equ	8
VEC_ADDRESS_ERROR	equ	$c
VEC_ILLEGAL	equ	$10
VEC_ZERO_DIVIDE	equ	$14
VEC_CHK	equ	$18
VEC_TRAPV	equ	$1c
VEC_PRIVILEGE	equ	$20
VEC_TRACE	equ	$24
VEC_RESERVED	equ	$30
VEC_SPURIOUS	equ	$60
VEC_VBL	equ	$70
VEC_TIMER_C	equ	$114
VEC_ACIA	equ	$118
VEC_TIMER_B	equ	$120
etv_critic	equ	$404
memvalid	equ	$420
resvalid	equ	$426
resvector	equ	$42a
phystop	equ	$42e
memval2	equ	$43a
vblsem	equ	$452
hdv_mediach	equ	$47e
hz_200	equ	$4ba
sysbase	equ	$4f2
longframe	equ	$59e
p_cookies	equ	$5a0

; --- Hardware registers ---
FALCON_MONITOR	equ	$ffff8006
SHIFTER_BASE_HIGH	equ	$ffff8201
SHIFTER_BASE_MID	equ	$ffff8203
SHIFTER_SYNC	equ	$ffff820a
PALETTE_0	equ	$ffff8240
PALETTE_1	equ	$ffff8242
PALETTE_2	equ	$ffff8244
PALETTE_4	equ	$ffff8248
PALETTE_5	equ	$ffff824a
PALETTE_6	equ	$ffff824c
PALETTE_8	equ	$ffff8250
PALETTE_9	equ	$ffff8252
PALETTE_10	equ	$ffff8254
PALETTE_11	equ	$ffff8256
PALETTE_12	equ	$ffff8258
PALETTE_13	equ	$ffff825a
PALETTE_14	equ	$ffff825c
PSG_SELECT	equ	$ffff8800
PSG_WRITE	equ	$ffff8802
DMASND_CONTROL	equ	$ffff8901
DMASND_START_HIGH	equ	$ffff8903
DMASND_START_MID	equ	$ffff8905
DMASND_START_LOW	equ	$ffff8907
DMASND_END_HIGH	equ	$ffff890f
DMASND_END_MID	equ	$ffff8911
DMASND_END_LOW	equ	$ffff8913
DMASND_MODE	equ	$ffff8921
MICROWIRE_DATA	equ	$ffff8922
MICROWIRE_MASK	equ	$ffff8924
MFP_GPIP	equ	$fffffa01
MFP_AER	equ	$fffffa03
MFP_IERA	equ	$fffffa07
MFP_IERB	equ	$fffffa09
MFP_ISRA	equ	$fffffa0f
MFP_IMRA	equ	$fffffa13
MFP_VR	equ	$fffffa17
MFP_TBCR	equ	$fffffa1b
MFP_TCDCR	equ	$fffffa1d
MFP_TBDR	equ	$fffffa21
IKBD_CONTROL	equ	$fffffc00
IKBD_DATA	equ	$fffffc02
MIDI_CONTROL	equ	$fffffc04
MIDI_DATA	equ	$fffffc06

; --- Offsets in a song file ---
SONG_SOUNDS	equ	$a
SONG_PITCH_ENVS	equ	$e
SONG_SAMPLES	equ	$12
SONG_ORDER	equ	$16
SONG_PATTERNS	equ	$1e
SONG_STATE	equ	$22

; --- Song state ---
ST_POSITION	equ	0
ST_LENGTH	equ	1
ST_RESTART	equ	2
ST_SPEED	equ	3
ST_TICKS	equ	4
ST_ROW	equ	5

; --- Player voice structure ($2C bytes) ---
V_VOL_SPEED	equ	4
V_VOL_COUNT	equ	5
V_PERIOD	equ	6
V_VOLUME	equ	8
V_NOTE	equ	9
V_ARP_PTR	equ	$a
V_ARP_TABLE	equ	$e
V_ARP_NOTE_2	equ	$f
V_ARP_NOTE_3	equ	$10
V_ARP_DELAY	equ	$12
V_ARP_ON	equ	$14
V_CURRENT_NOTE	equ	$15
V_VELOCITY	equ	$16
V_DOUBLE_NOTE	equ	$17
V_PORTAMENTO	equ	$18
V_VIB_DEPTH	equ	$1a
V_VIB_COUNT	equ	$1b
V_VIB_DIR	equ	$1c
V_VIB_POS	equ	$1d
V_PITCH_PTR	equ	$1e
V_PITCH_ENV	equ	$22
V_PITCH_COUNT	equ	$23
V_PITCH_SPEED	equ	$24
V_MIXER	equ	$25
V_PITCH_OFFSET	equ	$26
V_VIB_SPEED	equ	$28
V_GLIDE_ON	equ	$29
V_GLIDE	equ	$2a

; --- Windows (active_window) ---
WIN_MAIN	equ	0
WIN_QUIT	equ	1
WIN_TITLE	equ	2
WIN_DISK_ERROR	equ	3
WIN_SYSTEM_INFO	equ	4
WIN_BUY_MESSAGE	equ	5
WIN_GREETINGS	equ	6
WIN_MUZAK_GREETINGS	equ	7
WIN_HELP	equ	8
WIN_SOUND_EDITOR	equ	9
WIN_EXCEPTION	equ	$a
WIN_NOT_IMPLEMENTED	equ	$b
WIN_SAVE_NOTE	equ	$c

; --- Error numbers for show_disk_error ---
ERR_DRIVE_NOT_READY	equ	-2	; the BIOS numbers, down to ERR_READ_FAULT
ERR_CRC		equ	-4
ERR_SEEK	equ	-6
ERR_UNKNOWN_MEDIA	equ	-7
ERR_SECTOR_NOT_FOUND	equ	-8
ERR_WRITE_FAULT	equ	-10
ERR_READ_FAULT	equ	-11
ERR_FILE_NOT_FOUND	equ	-33	; the GEMDOS number
ERR_DISK_FULL	equ	-91	; GEMDOS on TOS has no number for this, MiNT uses -91

; --- play_mode ---
PLAY_STOPPED	equ	0
PLAY_SONG	equ	1
PLAY_SONG_START	equ	2
PLAY_PATTERN	equ	3

; --- machine_type ---
MACHINE_ST	equ	0
MACHINE_STE	equ	1
MACHINE_TT	equ	2
MACHINE_FALCON	equ	3

; --- Screen modes ---
TT_HIGH_RES	equ	6	; Getrez: 1280x960, TT mono monitor
FALCON_MODE	equ	3	; Setscreen: use the Falcon mode in the extra parameter

; --- Sizes ---
TUNE_FILE_SIZE	equ	$a8e0
PATTERN_SIZE	equ	$340
ROW_SIZE	equ	13
NAME_SIZE	equ	18
HARDWARE_NAME_SIZE	equ	15
SCREEN_LINE	equ	160

	TEXT

;======================================================================
; START-UP
;======================================================================

; Program entry. Jumps over a hidden message to whoever disassembles this. :-)
start:			; $00000
	bra.s	startup

hidden_message:			; $00002
	dc.b	$ff,$ff,"You won't find anything useful here...",0,0

; Shrink memory (Mshrink), go to supervisor mode, then find out which machine we run on.
startup:			; $0002c
	move.l	sp,a5
	move.l	4(a5),a5
	move.l	$c(a5),d0
	add.l	$14(a5),d0
	add.l	$1c(a5),d0
	add.l	#$100,d0
	move.l	d0,d4
	move.l	d0,-(sp)
	move.l	a5,-(sp)
	clr.w	-(sp)
	move.w	#$4a,-(sp)
	trap	#1		; GEMDOS Mshrink
	adda.l	#$c,sp
	clr.l	-(sp)
	move.w	#$20,-(sp)
	trap	#1		; GEMDOS Super
	addq.l	#6,sp
	move.l	d0,saved_supervisor_stack
	move.l	#screen_line_offsets,sp
	cmpi.l	#0,p_cookies.w
	beq.w	detect_machine_by_rom
	move.l	p_cookies.l,a0
	move.w	#$31,d0

; Look for the _MCH cookie. The list ends with an entry whose name is 0.
find_mch_cookie:			; $00082
	move.l	(a0)+,d1
	beq.w	detect_machine_by_rom
	cmpi.l	#$5f4d4348,d1	; "_MCH"
	beq.s	check_mch_value
	addq.l	#4,a0
	dbra	d0,find_mch_cookie
	bra.s	detect_machine_by_rom

; The high word of the cookie is the machine: 0 = ST, 1 = STE and Mega STE, 2 = TT,
; 3 = Falcon. Higher values are clones, which may lack DMA sound: treat them as an ST.
; From the Falcon and up, the player must write the PSG registers one by one.
; The top two bits of FALCON_MONITOR: 0 = mono, 1 = RGB, 2 = VGA, 3 = TV.
check_mch_value:			; $00092
	move.w	(a0),d0
	beq.w	machine_is_st
	cmpi.w	#MACHINE_FALCON,d0
	blo.s	.set_type
	move.w	#1,player_psg_loop
	cmpi.w	#MACHINE_FALCON,d0
	bhi.s	machine_is_st
	move.b	FALCON_MONITOR.w,d1
	andi.b	#$c0,d1
	beq.w	show_no_high_res	; the colour modes need a colour monitor
	cmpi.b	#$80,d1
	bne.s	.set_type
	move.w	#1,player_always_60hz
.set_type:
	move.b	d0,machine_type
	move.l	#ste_raster_bars,first_raster_bar_handler
	cmpi.w	#MACHINE_TT,d0
	blo.s	check_resolution
	bhi.w	init_system		; Falcon with a colour monitor: any mode will do
	move.w	#1,player_always_60hz
	move.w	#4,-(sp)
	trap	#$e		; XBIOS Getrez
	addq.l	#2,sp
	cmpi.b	#TT_HIGH_RES,d0		; the only mode of the TT mono monitor
	beq.s	show_no_high_res
	bra.w	init_system

; No _MCH cookie: a ROM at $FCxxxx means a plain ST, otherwise assume an STE.
; TOS 2.06 always makes the cookie, so an ST with that ROM does not end up here.
detect_machine_by_rom:			; $000b0
	cmpi.w	#$fc,RESET_PC.w
	beq.s	machine_is_st
	move.b	#MACHINE_STE,machine_type
	move.l	#ste_raster_bars,first_raster_bar_handler
	bra.s	check_resolution

machine_is_st:			; $000cc
	move.b	#MACHINE_ST,machine_type
	move.l	#st_raster_bar_1,first_raster_bar_handler

; ST, STE and clones: high resolution means a mono monitor. A TT or Falcon with a
; colour monitor can be in any resolution, init_screen switches to ST low.
check_resolution:			; $000de
	move.w	#4,-(sp)
	trap	#$e		; XBIOS Getrez
	addq.l	#2,sp
	cmp.b	#2,d0
	bne.w	init_system

show_no_high_res:
	pea	txt_no_high_res
	move.w	#9,-(sp)
	trap	#1		; GEMDOS Cconws
	addq.l	#6,sp
	move.w	#7,-(sp)
	trap	#1		; GEMDOS Crawcin
	addq.l	#2,sp
	bra.w	leave_to_desktop

txt_no_high_res:			; $00108
	dc.b	$1b,"EWell... What do you think?!",$a,$d
	dc.b	"That's right, it doesn't work in High rez...",$a,$d,$a,$d
	dc.b	7,0,0

; Save the palette, black out the screen, force 50 Hz and set up the STE sound mixer.
init_system:			; $0015a
	bsr.w	save_extended_mode	; before the colours are changed
	movem.l	PALETTE_0.w,d0-d7
	movem.l	d0-d7,saved_palette
	movem.l	black_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w
	bset	#1,SHIFTER_SYNC.w
	tst.b	machine_type
	beq.s	init_program
	move.w	#$7ff,MICROWIRE_MASK.w
	move.w	#$4e8,d0
	bsr.w	write_microwire
	move.w	#$554,d0
	bsr.w	write_microwire
	move.w	#$514,d0
	bsr.w	write_microwire
	move.w	#$486,d0
	bsr.w	write_microwire
	move.w	#$446,d0
	bsr.w	write_microwire
	move.w	#$401,d0		; mix the PSG with the DMA sound
	bsr.w	write_microwire

init_program:			; $001b6
	move.l	#screen_backup_buffer,text_cursor_addr
	bsr.w	get_current_path
	bsr.w	get_current_drive
	bsr.w	init_song_and_settings
	moveq	#0,d0
	jsr	player_entry_init
	move.w	#0,vblsem.w
	bsr.w	init_screen
	bsr.w	draw_main_screen
	bsr.w	toggle_lower_border
	move.l	screen_address,a0
	adda.l	#$64b0,a0
	move.l	a0,note_cursor_addr
	move.l	screen_address,a0
	adda.l	#$64c0,a0
	move.l	a0,digit_cursor_addr
	bsr.w	preshift_mouse_pointers
	bsr.w	draw_pattern
	bsr.w	draw_edit_cursor
	move.b	#1,save_enabled
	bsr.w	wait_keys_released
	bsr.w	save_system_state
	bsr.w	install_reset_handler
	bsr.w	install_interrupts
	tst.b	reset_occurred
	bne.w	open_quit_window
	bsr.w	open_title_window

;======================================================================
; MAIN LOOP
;======================================================================

; Main loop: wait for a VBL, update the screen, then check mouse and keyboard.
main_loop:			; $00238
	tst.b	show_raster_time
	beq.s	wait_for_vbl
	move.w	#$70,PALETTE_0.w

wait_for_vbl:			; $00246
	cmpi.b	#1,vbl_flag
	nop
	bne.s	wait_for_vbl
	move.b	#0,vbl_flag
	bsr.w	update_screen
	tst.b	play_mode
	beq.s	check_mouse_buttons
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_SPEED(a0),d1
	cmp.b	ST_TICKS(a0),d1
	bne.s	check_mouse_buttons
	bsr.w	draw_pattern

check_mouse_buttons:			; $0027e
	subq.w	#1,mouse_repeat_timer
	beq.w	.skip
	tst.b	mouse_buttons
	beq.s	mouse_buttons_released
	bra.s	check_keyboard
.skip:
	btst	#1,mouse_buttons
	bne.w	handle_mouse_click
	btst	#0,mouse_buttons
	bne.w	handle_mouse_click

mouse_buttons_released:			; $002aa
	move.b	#0,last_mouse_buttons
	move.w	#1,mouse_repeat_timer

check_keyboard:			; $002ba
	tst.b	key_scancode
	bmi.w	handle_key
	subq.w	#1,key_repeat_timer
	beq.w	handle_key
	tst.b	key_scancode
	bpl.w	main_loop_end
	move.w	#1,key_repeat_timer

main_loop_end:			; $002e0
	bra.w	main_loop

; Zone in zones_quit: (106,53)-(138,63)
quit_program:			; $002e4
quit_program_again:			; $002f2
	bsr.w	restore_system_state
	move.l	#0,resvalid.w
	move.l	#$8080000,PSG_SELECT.w
	move.l	#$9090000,PSG_SELECT.w
	move.l	#$a0a0000,PSG_SELECT.w
	bsr.w	restore_screen
	dc.w	$a009		; Line-A: show mouse

leave_to_desktop:			; $00344
	move.l	saved_supervisor_stack,-(sp)
	move.w	#$20,-(sp)
	trap	#1		; GEMDOS Super
	addq.l	#6,sp
	move.w	#0,-(sp)
	move.w	#$4c,-(sp)
	trap	#1		; GEMDOS Pterm

; The key was released (or is unused).
no_key_pressed:			; $0035c
	move.b	#$ff,last_key_code
	bra.w	main_loop

; A key is held down and the repeat timer has expired.
handle_key:			; $00368
	move.w	#1,key_repeat_timer
	tst.w	active_window
	bne.s	.skip1
	move.l	screen_address,a0
	adda.l	#$37e0,a0
	move.b	shift_state,(a0)
.skip1:
	cmpi.b	#1,text_edit_active
	beq.w	handle_text_edit_key
	lea	key_code_table,a1
	moveq	#0,d0
	move.b	key_scancode,d0
	move.b	0(a1,d0.w),d0
	cmp.b	#$ff,d0
	beq.w	no_key_pressed
	cmp.b	last_key_code,d0
	bne.s	.skip2
	move.w	#3,key_repeat_timer
	bra.s	process_key_code
.skip2:
	move.w	#$10,key_repeat_timer

process_key_code:			; $003ca
	move.b	d0,last_key_code
	tst.w	active_window
	bne.s	dispatch_function_keys
	cmp.b	#$80,d0
	beq.w	btn_rewind
	cmp.b	#$81,d0
	beq.w	btn_fast_forward
	cmp.b	#$82,d0
	beq.w	key_cursor_left
	cmp.b	#$83,d0
	beq.w	key_cursor_right
	cmp.b	#$92,d0
	beq.w	btn_fast_forward
	cmp.b	#$93,d0
	beq.w	btn_rewind

; Function keys and other keys that always work.
dispatch_function_keys:			; $00408
	cmp.b	#$ff,d0
	beq.w	main_loop
	cmp.b	#$90,d0
	beq.w	key_enter
	cmp.b	#$91,d0
	beq.w	key_cancel
	cmp.b	#$f7,d0
	beq.w	btn_record
	cmp.b	#$c1,d0
	beq.w	btn_monitor
	cmp.b	#$fe,d0
	beq.w	key_escape
	cmp.b	#$fd,d0
	beq.w	btn_poly
	cmp.b	#$fb,d0
	beq.w	btn_help
	lea	key_history+1,a0
	lea	key_history,a1
	moveq	#8,d1
.loop1:
	move.b	(a0)+,(a1)+
	dbra	d1,.loop1
	move.b	d0,key_history_newest
	lea	cheat_key_sequence,a0
	lea	key_history,a1
	moveq	#0,d1
	move.b	(a0)+,d1
	subq.w	#1,d1
.loop2:
	cmpm.b	(a0)+,(a1)+
	bne.s	dispatch_edit_keys
	dbra	d1,.loop2
	bra.w	cheat_enable_save

; Keys that depend on which window is open. Notes are entered from here.
dispatch_edit_keys:			; $00480
	cmp.b	#$d1,d0
	beq.w	key_f1_cut
	cmp.b	#$d2,d0
	beq.w	key_f2_paste
	cmp.b	#$d3,d0
	beq.w	key_f3_clear
	cmp.b	#$d4,d0
	beq.w	toggle_50_60hz
	cmp.b	#$d7,d0
	beq.w	key_goto_row_00
	cmp.b	#$d8,d0
	beq.w	key_goto_row_10
	cmp.b	#$d9,d0
	beq.w	key_goto_row_20
	cmp.b	#$d0,d0
	beq.w	key_goto_row_30
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.w	check_note_key
	tst.w	active_window
	bne.w	key_not_handled
	cmp.b	#$fc,d0
	beq.w	key_space
	cmp.b	#$fa,d0
	beq.w	key_clear_note
	tst.b	cursor_column
	beq.w	check_note_key
	tst.b	record_on
	beq.w	key_not_handled
	lea	hex_key_table,a1
	moveq	#0,d0
	move.b	key_scancode,d0
	move.b	0(a1,d0.w),d0
	subq.b	#1,d0
	bmi.w	no_key_pressed
	move.b	d0,entered_hex_digit
	lea	song_state,a1
	lea	row_buffer,a0
	moveq	#0,d1
	lea	song_data,a2
	adda.l	SONG_STATE(a2),a2
	move.b	ST_ROW(a2),d1
	mulu.w	#ROW_SIZE,d1
	lea	song_data,a2
	adda.l	SONG_PATTERNS(a2),a2
	adda.l	d1,a2
	moveq	#0,d1
	lea	song_data,a3
	adda.l	SONG_STATE(a3),a3
	move.b	ST_POSITION(a3),d1
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d1.w),d1
	mulu.w	#PATTERN_SIZE,d1
	adda.l	d1,a2
	moveq	#0,d1
	move.b	cursor_channel,d1
	cmp.b	#3,d1
	beq.w	key_not_handled
	add.w	d1,d1
	add.w	d1,d1
	adda.l	d1,a0
	adda.l	d1,a2
	moveq	#0,d0
	moveq	#0,d1
	move.b	entered_hex_digit,d0
	move.b	cursor_column,d1
	addq.l	#1,a2
	lea	column_to_byte_offset,a1
	move.b	0(a1,d1.w),d1
	adda.l	d1,a2
	btst	#0,cursor_column
	bne.s	.skip
	move.b	(a2),d2
	and.b	#$f0,d2
	or.b	d0,d2
	move.b	d2,(a2)
	bra.s	.done
.skip:
	move.b	(a2),d2
	and.b	#$f,d2
	lsl.w	#4,d0
	or.b	d0,d2
	move.b	d2,(a2)
.done:
	bra.w	note_was_entered
; (never reached)
	bra.s	key_not_handled

; Cursor column (1-6) -> which pattern byte the hex digit belongs to.
column_to_byte_offset:			; $005c6
	dc.w	$0000,$0001,$0102,$0200

check_note_key:			; $005ce
	cmp.b	#$24,d0
	bls.s	enter_note

key_not_handled:			; $005d4
	tst.w	active_window
	bne.s	.skip1
	move.w	#1,key_repeat_timer
	bra.w	main_loop
.skip1:
	btst	#2,shift_state
	beq.s	.skip2
	cmp.b	#$80,d0
	beq.w	mouse_up_by_key
	cmp.b	#$81,d0
	beq.w	mouse_down_by_key
	cmp.b	#$82,d0
	beq.w	mouse_left_by_key
	cmp.b	#$83,d0
	beq.w	mouse_right_by_key
.skip2:
	move.w	#1,key_repeat_timer
	bra.w	main_loop

key_clear_note:			; $0061e
	move.b	#$ff,d0
	move.b	#0,entered_sound
	bra.s	store_note_in_pattern

; Enter a note from the keyboard. In: d0 = note number
enter_note:			; $0062c
	move.b	current_sound,entered_sound

store_note_in_pattern:			; $00636
	lea	song_state,a1
	lea	row_buffer,a0
	moveq	#0,d1
	lea	song_data,a2
	adda.l	SONG_STATE(a2),a2
	move.b	ST_ROW(a2),d1
	mulu.w	#ROW_SIZE,d1
	lea	song_data,a2
	adda.l	SONG_PATTERNS(a2),a2
	adda.l	d1,a2
	moveq	#0,d1
	lea	song_data,a3
	adda.l	SONG_STATE(a3),a3
	move.b	ST_POSITION(a3),d1
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d1.w),d1
	mulu.w	#PATTERN_SIZE,d1
	adda.l	d1,a2
	tst.b	poly_mode
	beq.s	.skip2
	cmpi.b	#3,cursor_channel
	beq.s	.skip2
	addq.b	#1,cursor_channel
	cmpi.b	#3,cursor_channel
	bne.s	.skip1
	move.b	#0,cursor_channel
.skip1:
	movem.l	d0/a0/a2,-(sp)
	bsr.w	draw_edit_cursor
	movem.l	(sp)+,d0/a0/a2
.skip2:
	moveq	#0,d1
	move.b	cursor_channel,d1
	add.w	d1,d1
	add.w	d1,d1
	adda.l	d1,a0
	adda.l	d1,a2
	tst.b	record_on
	bne.s	.skip3
	move.l	a0,a2
.skip3:
	cmpi.b	#3,cursor_channel
	beq.w	store_sample_in_pattern
	move.l	a2,edit_cell_ptr
	tst.b	d0
	bmi.s	.skip4
	add.b	octave_note_offset,d0
.skip4:
	move.b	d0,(a0)
	move.b	d0,(a2)
	move.b	entered_sound,1(a0)
	move.b	entered_sound,1(a2)
	move.b	shift_state,d1
	and.b	#3,d1
	bne.w	note_was_entered
	move.b	current_fx,d1
	move.b	current_velocity,d2
	lsl.w	#4,d2
	or.w	d2,d1
	move.b	d1,2(a0)
	move.b	d1,2(a2)
	moveq	#0,d1
	move.b	current_fx,d1
	cmp.b	#7,d1
	beq.s	.skip5
	cmp.b	#8,d1
	bne.s	.skip6
	cmpi.b	#0,fx_data_values+8
	bne.s	.skip6
	move.b	#$f8,2(a0)
	move.b	#$f8,2(a2)
	lea	buzz_2_period_table,a1
	move.b	0(a1,d0.w),3(a0)
	move.b	0(a1,d0.w),3(a2)
	bra.s	note_was_entered
.skip5:
	cmpi.b	#0,fx_data_values+7
	bne.s	.skip6
	move.b	#$f7,2(a0)
	move.b	#$f7,2(a2)
	lea	buzz_1_period_table,a1
	move.b	0(a1,d0.w),3(a0)
	move.b	0(a1,d0.w),3(a2)
	bra.s	note_was_entered
.skip6:
	lea	fx_data_values,a1
	move.b	0(a1,d1.w),3(a0)
	move.b	0(a1,d1.w),3(a2)

; Common end of note entry: move to the next row, or just redraw if the song plays.
note_was_entered:			; $007a6
	tst.b	record_on
	beq.w	main_loop
	tst.b	play_mode
	bne.s	.skip
	bra.w	advance_row
.skip:
	lea	pattern_edit_line_text,a0
	bsr.w	print_pattern_line
	bra.w	main_loop

store_sample_in_pattern:			; $007ca
	move.w	d0,d1
	divu.w	#$c,d1
	mulu.w	#$c,d1
	sub.w	d1,d0
	move.b	d0,(a0)
	move.b	d0,(a2)
	bra.s	note_was_entered

unused_select_sound_by_key:			; $007dc
	and.b	#$f,d0
	move.b	d0,current_sound
	bra.w	main_loop

unused_toggle_poly:			; $007ea
	bchg	#0,poly_mode
	bra.w	main_loop

; SPACE: stop if playing, otherwise clear the event under the cursor.
key_space:			; $007f6
	tst.b	play_mode
	bne.w	btn_stop
	tst.b	record_on
	beq.w	main_loop
	lea	song_state,a0
	lea	row_buffer,a1
	moveq	#0,d1
	lea	song_data,a3
	adda.l	SONG_STATE(a3),a3
	move.b	ST_ROW(a3),d1
	mulu.w	#ROW_SIZE,d1
	lea	song_data,a2
	adda.l	SONG_PATTERNS(a2),a2
	adda.l	d1,a2
	moveq	#0,d1
	move.b	ST_POSITION(a3),d1
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d1.w),d1
	mulu.w	#PATTERN_SIZE,d1
	adda.l	d1,a2
	cmpi.b	#0,cursor_channel
	bne.s	.skip1
	move.l	#$ff000000,(a1)
	move.b	#$ff,(a2)+
	move.b	#0,(a2)+
	move.b	#0,(a2)+
	move.b	#0,(a2)+
.skip1:
	cmpi.b	#1,cursor_channel
	bne.s	.skip2
	move.l	#$ff000000,4(a1)
	move.b	#$ff,4(a2)
	move.b	#0,5(a2)
	move.b	#0,6(a2)
	move.b	#0,7(a2)
.skip2:
	cmpi.b	#2,cursor_channel
	bne.s	.skip3
	move.l	#$ff000000,8(a1)
	move.b	#$ff,8(a2)
	move.b	#0,9(a2)
	move.b	#0,$a(a2)
	move.b	#0,$b(a2)
.skip3:
	cmpi.b	#3,cursor_channel
	bne.s	.done
	move.b	#0,$c(a1)
	move.b	#0,$c(a2)
.done:
	bra.w	advance_row

edit_cell_ptr:			; $008de
	dc.l	0

octave_note_offset:			; $008e2
	dc.b	0

poly_mode:			; $008e3
	dc.b	0

entered_sound:			; $008e4
	dc.w	0

; Channel the cursor is in: 0-2 = chip channels, 3 = sample channel
cursor_channel:			; $008e6
	dc.w	0

back_to_main_loop:			; $008e8
	bra.w	main_loop

;======================================================================
; ENTER, CANCEL AND ESCAPE
;======================================================================

; ENTER/RETURN: OK in the current window, or PLAY on the main screen.
key_enter:			; $008ec
	tst.w	active_window
	beq.w	btn_play
	cmpi.w	#WIN_QUIT,active_window
	beq.w	quit_program
	cmpi.w	#WIN_GREETINGS,active_window
	beq.w	show_muzak_greetings
	cmpi.w	#WIN_HELP,active_window
	beq.w	next_help_page
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.w	zone_ignore
	cmpi.w	#WIN_EXCEPTION,active_window
	beq.w	close_exception_window
	cmpi.w	#WIN_NOT_IMPLEMENTED,active_window
	beq.w	close_window_to_sound_editor
	cmpi.w	#WIN_SAVE_NOTE,active_window
	beq.w	save_tune
	bra.w	close_window

; KEYPAD 0: Cancel in the current window, or STOP on the main screen.
key_cancel:			; $00942
	tst.w	active_window
	beq.w	btn_stop
	cmpi.w	#WIN_QUIT,active_window
	beq.w	close_quit_window
	cmpi.b	#WIN_SOUND_EDITOR,active_window
	beq.w	zone_ignore
	bra.w	flash_screen

; ESC: ask to quit, or leave the sound editor.
key_escape:			; $00968
	tst.w	active_window
	beq.w	ask_quit
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.w	close_sound_editor
	bra.w	ask_quit

toggle_50_60hz:			; $00982
	bchg	#1,SHIFTER_SYNC.w
	bra.w	main_loop

text_key_released:			; $0098c
	move.b	#$ff,last_key_code
	bra.w	main_loop

;======================================================================
; TEXT EDITING KEYS AND MOUSE CLICKS
;======================================================================

handle_text_edit_key:			; $00998
	move.w	#1,key_repeat_timer
	btst	#0,shift_state
	beq.s	.skip1
	lea	ascii_table_shift,a1
	bra.s	.skip3
.skip1:
	btst	#1,shift_state
	beq.s	.skip2
	lea	ascii_table_shift,a1
	bra.s	.skip3
.skip2:
	lea	ascii_table,a1
.skip3:
	moveq	#0,d0
	move.b	key_scancode,d0
	tst.b	d0
	bmi.s	text_key_released
	move.b	0(a1,d0.w),d0
	tst.b	d0
	beq.s	text_key_released
	cmp.b	last_key_code,d0
	bne.s	.skip4
	move.w	#3,key_repeat_timer
	bra.s	.skip5
.skip4:
	move.w	#$10,key_repeat_timer
.skip5:
	move.b	d0,last_key_code
	cmp.b	#$d,d0
	beq.w	finish_text_edit
	bsr.w	edit_text_key
	bsr.w	draw_text_cursor
	bra.w	main_loop

handle_mouse_click:			; $00a12
	cmpi.b	#0,last_mouse_buttons
	beq.s	.skip1
	move.w	#3,mouse_repeat_timer
	bra.s	.skip2
.skip1:
	move.w	#$10,mouse_repeat_timer
.skip2:
	move.b	mouse_buttons,last_mouse_buttons
	tst.b	text_edit_active
	beq.s	find_clicked_zone
	bra.w	finish_text_edit

; Find what was clicked: walk through the zones of the active window.
find_clicked_zone:			; $00a44
	lea	window_zone_table,a0
	move.w	active_window,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),a0

test_zone:			; $00a56
	move.w	0(a0),d0
	move.w	4(a0),d1
	cmp.w	mouse_x,d0
	bhi.s	next_zone
	cmp.w	mouse_x,d1
	bls.s	next_zone
	move.w	2(a0),d0
	move.w	6(a0),d1
	cmp.w	mouse_y,d0
	bhi.s	next_zone
	cmp.w	mouse_y,d1
	bls.s	next_zone
	move.l	8(a0),a0
	jmp	(a0)

next_zone:			; $00a8c
	adda.l	#$c,a0
	cmpi.w	#$ffff,(a0)
	bne.s	test_zone
	bra.w	mouse_buttons_released

;======================================================================
; INTERRUPTS, SYSTEM STATE AND RESET
;======================================================================

; Install all vectors: VBL, Timer B rasters, keyboard/MIDI and the crash handlers.
install_interrupts:			; $00a9c
	move.w	#$2700,sr
	move.w	#0,vblsem.w
	move.b	#1,MFP_IERA.w
	move.b	#$e0,MFP_IERB.w
	move.l	#mediach_handler,hdv_mediach.w
	move.l	#critical_error_handler,etv_critic.w
	move.l	#ikbd_handler,VEC_ACIA.w
	bclr	#3,MFP_VR.w
	move.l	#timer_c_handler,VEC_TIMER_C.w
	move.l	#vbl_handler,VEC_VBL.w
	move.l	#raster_panel_1,VEC_TIMER_B.w
	bset	#6,MFP_IERB.w
	ori.b	#1,MFP_IERA.w
	ori.b	#1,MFP_IMRA.w
	move.l	#exc_bus_error,VEC_BUS_ERROR.w
	move.l	#exc_address_error,VEC_ADDRESS_ERROR.w
	move.l	#exc_illegal,VEC_ILLEGAL.w
	move.l	#exc_zero_divide,VEC_ZERO_DIVIDE.w
	move.l	#exc_chk,VEC_CHK.w
	move.l	#exc_trapv,VEC_TRAPV.w
	move.l	#exc_privilege,VEC_PRIVILEGE.w
	move.l	#exc_trace,VEC_TRACE.w
	lea	VEC_RESERVED.w,a0
	move.w	#$b,d0
.loop:
	move.l	#exc_unknown,(a0)+
	dbra	d0,.loop
	move.l	#exc_spurious,VEC_SPURIOUS.w
	bsr.w	ikbd_mouse_on
	move.w	#$2300,sr
	rts

save_system_state:			; $00b5a
	move.b	MFP_IERA.w,saved_mfp_iera
	move.b	MFP_IERB.w,saved_mfp_ierb
	move.b	MFP_IMRA.w,saved_mfp_imra
	move.b	MFP_VR.w,saved_mfp_vr
	move.l	hdv_mediach.w,saved_mediach_vector
	move.l	etv_critic.w,saved_critical_vector
	move.l	VEC_VBL.w,saved_vbl_vector
	move.l	VEC_TIMER_C.w,saved_timer_c_vector
	move.l	VEC_ACIA.w,saved_ikbd_vector
	move.l	VEC_TIMER_B.w,saved_timer_b_vector
	lea	VEC_BUS_ERROR.w,a0
	lea	saved_exception_vectors,a1
	move.w	#$17,d0
.loop:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop
	rts

restore_system_state:			; $00bc0
	move.w	#$2700,sr
	bsr.w	ikbd_quiet
	move.b	saved_mfp_iera,MFP_IERA.w
	move.b	saved_mfp_ierb,MFP_IERB.w
	move.b	saved_mfp_imra,MFP_IMRA.w
	move.b	saved_mfp_vr,MFP_VR.w
	move.l	saved_mediach_vector,hdv_mediach.w
	move.l	saved_critical_vector,etv_critic.w
	move.l	saved_ikbd_vector,VEC_ACIA.w
	move.l	saved_timer_c_vector,VEC_TIMER_C.w
	move.l	saved_vbl_vector,VEC_VBL.w
	move.l	saved_timer_b_vector,VEC_TIMER_B.w
	lea	saved_exception_vectors,a0
	lea	VEC_BUS_ERROR.w,a1
	move.w	#$17,d0
.loop:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop
	move.w	#1,vblsem.w
	bsr.w	ikbd_mouse_on
	move.w	#$2300,sr
	rts

; Send one command byte to the keyboard processor. In: d0.b = command
ikbd_send:
	btst	#1,IKBD_CONTROL.w
	beq.s	ikbd_send
	move.b	d0,IKBD_DATA.w
	rts

; Turn relative mouse reports on again. The next mouse byte is a packet header.
ikbd_mouse_on:
	moveq	#$08,d0
	bra.s	ikbd_send

; Turn mouse reports off and throw away bytes until the line has been silent for
; about 20 ms, so that no half mouse packet is left. Call with interrupts off.
ikbd_quiet:
	moveq	#$12,d0
	bsr.s	ikbd_send
	moveq	#63,d1			; give up after 64 bytes
.next_byte:
	move.w	#4000,d0
.wait:
	btst	#0,IKBD_CONTROL.w
	bne.s	.got_byte
	dbra	d0,.wait
	rts
.got_byte:
	move.b	IKBD_DATA.w,d0
	dbra	d1,.next_byte
	rts

; Call while TOS still owns the keyboard. Turns mouse reports off and waits until
; no key is held down, so that TOS sees the release and stops its key repeat.
; A held key gives a new character within the repeat delay.
wait_keys_released:
	movem.l	d0-d4/a0-a2,-(sp)
	moveq	#$12,d0
	bsr.s	ikbd_send
	move.w	#-1,-(sp)
	move.w	#-1,-(sp)
	move.w	#$23,-(sp)
	trap	#$e		; XBIOS Kbrate (read only)
	addq.l	#6,sp
	moveq	#0,d4
	move.w	d0,d4
	lsr.w	#8,d4			; delay before the first repeat, 50 Hz ticks
	addq.w	#3,d4
	lsl.w	#2,d4			; as 200 Hz ticks
.restart:
	move.l	hz_200.w,d3
.wait:
	move.w	#2,-(sp)
	move.w	#1,-(sp)
	trap	#$d		; BIOS Bconstat
	addq.l	#4,sp
	tst.w	d0
	beq.s	.no_key
	move.w	#2,-(sp)
	move.w	#2,-(sp)
	trap	#$d		; BIOS Bconin
	addq.l	#4,sp
	bra.s	.restart
.no_key:
	move.l	hz_200.w,d0
	sub.l	d3,d0
	cmp.l	d4,d0
	bcs.s	.wait
	movem.l	(sp)+,d0-d4/a0-a2
	rts

; Make the program survive a reset (resvector/resvalid).
install_reset_handler:			; $00c34
	move.l	#$31415926,resvalid.w
	move.l	#reset_handler,resvector.w
	rts

; Entered on reset. Reinitialises the hardware by hand, then restarts the tracker.
reset_handler:			; $00c46
	lea	screen_line_offsets,sp
	move.l	#reset_vbl_handler,VEC_VBL.w
	move.l	#reset_dummy_handler,VEC_TIMER_B.w
	move.w	#$2300,sr
	move.b	#$ff,reset_vbl_wait_flag

wait_for_reset_vbl:			; $00c68
	tst.b	reset_vbl_wait_flag
	bne.w	wait_for_reset_vbl
	move.b	saved_physbase+1,SHIFTER_BASE_HIGH.w
	move.b	saved_physbase+2,SHIFTER_BASE_MID.w
	lea	PSG_SELECT.w,a0
	move.b	#7,(a0)
	move.b	#$c0,2(a0)
	move.b	#$e,(a0)
	move.b	#7,2(a0)
	bset	#1,SHIFTER_SYNC.w
	move.l	#$752019f3,memvalid.w
	move.l	#$237698aa,memval2.w
	move.b	#3,IKBD_CONTROL.w
	move.b	#$96,IKBD_CONTROL.w
	move.b	#3,MIDI_CONTROL.w
	move.b	#$95,MIDI_CONTROL.w
	lea	MFP_GPIP.w,a0
	moveq	#0,d0
	movep.l	d0,0(a0)
	movep.l	d0,8(a0)
	movep.l	d0,$10(a0)
	move.b	#$48,$16(a0)
	lea	MFP_AER.w,a0
	move.b	#0,(a0)
	move.b	#0,2(a0)
	move.b	#$1e,4(a0)
	move.b	#$64,6(a0)
	move.b	#0,8(a0)
	move.b	#0,$a(a0)
	move.b	#0,$c(a0)
	move.b	#0,$e(a0)
	move.b	#$1e,$10(a0)
	move.b	#$64,$12(a0)
	move.b	#$48,$14(a0)
	move.b	#0,$16(a0)
	move.b	#0,$18(a0)
	move.b	#$51,$1a(a0)
	move.b	#0,$1c(a0)
	move.b	#$50,$1e(a0)
	move.b	#0,$24(a0)
	move.b	#$98,$26(a0)
	move.b	#1,$28(a0)
	move.b	#$81,$2a(a0)
	move.b	#$ff,$2c(a0)
	tst.b	reset_occurred
	bne.w	quit_program_again
	move.b	#$ff,reset_occurred
	bra.w	restart_after_reset

reset_vbl_handler:			; $00d76
	move.b	#0,reset_vbl_wait_flag
	rte

reset_dummy_handler:			; $00d80
	rte

reset_vbl_wait_flag:			; $00d82
	dc.b	0

reset_occurred:			; $00d83
	dc.b	0

restart_after_reset:			; $00d84
	movem.l	black_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w
	tst.b	machine_type
	beq.s	.no_microwire		; a plain ST has no Microwire
	move.w	#$7ff,MICROWIRE_MASK.w
	move.w	#$4e8,d0
	bsr.w	write_microwire
	move.w	#$554,d0
	bsr.w	write_microwire
	move.w	#$514,d0
	bsr.w	write_microwire
	move.w	#$486,d0
	bsr.w	write_microwire
	move.w	#$446,d0
	bsr.w	write_microwire
	move.w	#$401,d0		; mix the PSG with the DMA sound
	bsr.w	write_microwire
.no_microwire:
	bsr.w	init_screen
	bsr.w	install_interrupts
	bra.w	open_quit_window

; Send one command to the STE Microwire (volume/tone). In: d0 = command
write_microwire:			; $00dd0
	cmpi.w	#$7ff,MICROWIRE_MASK.w
	bne.s	write_microwire
	move.w	d0,MICROWIRE_DATA.w
	rts

; Timer C: only keeps the 200 Hz system counter running.
timer_c_handler:			; $00dde
	addq.l	#1,hz_200.w
	rte

;======================================================================
; WINDOWS
;======================================================================

; Zone in zones_main_screen: (128,76)-(159,86)
btn_info:			; $00de4
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	bsr.w	open_system_info_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

open_system_info_window:			; $00e0e
	move.b	#1,window_open
	tst.w	player_always_60hz
	bne.s	.skip1
	btst	#1,SHIFTER_SYNC.w
	beq.s	.skip1
	move.b	#$35,txt_sync_rate
	bra.s	.skip2
.skip1:
	move.b	#$36,txt_sync_rate
.skip2:
	moveq	#0,d0
	move.b	machine_type,d0
	mulu.w	#HARDWARE_NAME_SIZE,d0
	lea	hardware_names,a0
	adda.l	d0,a0
	lea	txt_hardware,a1
	moveq	#HARDWARE_NAME_SIZE-1,d0
.copy_name:
	move.b	(a0)+,(a1)+
	dbra	d0,.copy_name
	move.l	#2,d0
	move.l	#5,d1
	move.l	#$e,d2
	move.l	#$d,d3
	move.l	#1,d4
	lea	txt_system_config,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	active_window,previous_window
	move.w	#WIN_SYSTEM_INFO,active_window
	rts

; Zone in zones_main_screen: (0,76)-(63,86)
show_buy_message:			; $00e6e
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.b	#1,window_open
	move.l	#4,d0
	move.l	#$1d,d1
	move.l	#$a,d2
	move.l	#7,d3
	move.l	#1,d4
	lea	txt_buy_real_version,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	#WIN_BUY_MESSAGE,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

unused_show_buy_message:			; $00ece
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.b	#1,window_open
	move.l	#4,d0
	move.l	#$1d,d1
	move.l	#$a,d2
	move.l	#7,d3
	move.l	#1,d4
	lea	txt_buy_real_version,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	active_window,previous_window
	move.w	#WIN_BUY_MESSAGE,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

unused_show_title_window:			; $00f38
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	bsr.w	open_title_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

open_title_window:			; $00f62
	move.b	#1,window_open
	move.l	#4,d0
	move.l	#4,d1
	move.l	#$a,d2
	move.l	#$d,d3
	move.l	#1,d4
	lea	txt_title_window,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	active_window,previous_window
	move.w	#WIN_TITLE,active_window
	rts

ask_quit:			; $00fa8
	tst.b	quit_window_open
	bne.w	main_loop

; Zone in zones_main_screen: (0,0)-(10,10)
open_quit_window:			; $00fb2
	move.b	#$ff,quit_window_open
	move.b	#PLAY_STOPPED,play_mode
	tst.w	active_window
	bne.s	.skip
	bsr.w	stop_playback
.skip:
	bsr.w	hide_mouse
	lea	gfx_quit_box_pressed,a0
	move.l	screen_address,a1
	move.w	#9,d0
.loop1:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop1
	lea	gfx_quit_window,a0
	move.l	screen_address,a1
	adda.l	#$11b0,a1
	lea	quit_window_background,a2
	moveq	#$27,d0
.loop2:
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	move.l	(a1),(a2)+
	move.l	(a0)+,(a1)+
	adda.l	#$68,a0
	adda.l	#$68,a1
	dbra	d0,.loop2
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.w	active_window,window_before_quit
	move.w	#WIN_QUIT,active_window
	bra.w	main_loop

; Zone in zones_quit: (149,53)-(194,63)
close_quit_window:			; $0107a
	move.b	#0,reset_occurred
	bsr.w	hide_mouse
	lea	gfx_quit_box_normal,a0
	move.l	screen_address,a1
	move.w	#9,d0
.loop1:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop1
	lea	quit_window_background,a0
	move.l	screen_address,a1
	adda.l	#$11b0,a1
	moveq	#$27,d0
.loop2:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	adda.l	#$68,a1
	dbra	d0,.loop2
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.b	#0,quit_window_open
	move.w	window_before_quit,active_window
	bra.w	main_loop

unused_close_quit_window:			; $01106
	bsr.w	hide_mouse
	move.l	screen_address,a0
	move.w	#9,d0
.loop1:
	move.w	#0,(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop1
	lea	quit_window_background,a0
	move.l	screen_address,a1
	adda.l	#$11b0,a1
	moveq	#$27,d0
.loop2:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	adda.l	#$68,a1
	dbra	d0,.loop2
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.b	#0,quit_window_open
	cmpi.w	#WIN_SOUND_EDITOR,previous_window
	bne.s	.skip
	move.w	previous_window,active_window
.skip:
	move.w	#WIN_MAIN,active_window
	bra.w	main_loop

flash_screen:			; $0118c
	move.w	#$777,flash_colour
	bra.w	main_loop

flash_colour:			; $01198
	dc.w	0

zone_ignore:			; $0119a
	bra.w	main_loop

close_window_sub:			; $0119e
	move.b	#0,window_open
	bsr.w	hide_mouse
	bsr.w	restore_window_background
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.w	previous_window,active_window
	rts

close_window:			; $011c2
	move.b	#0,window_open
	bsr.w	hide_mouse
	bsr.w	restore_window_background
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.w	previous_window,active_window
	bra.w	main_loop

close_window_to_sound_editor:			; $011e8
	move.b	#0,window_open
	bsr.w	hide_mouse
	bsr.w	restore_window_background
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.w	previous_window,active_window
	move.w	#WIN_SOUND_EDITOR,active_window
	bra.w	main_loop

; Zone in zones_main_screen: (199,10)-(215,42)
btn_save:			; $01216
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.l	#4,d0
	move.l	#4,d1
	move.l	#$a,d2
	move.l	#$d,d3
	move.l	#1,d4
	lea	txt_demo_save_note,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	active_window,previous_window
	move.w	#WIN_SAVE_NOTE,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

;======================================================================
; DISK ERRORS AND CRASH HANDLERS
;======================================================================

; Show a GEMDOS error in a window. In: d0 = negative error code
show_disk_error:			; $01278
	move.b	#PLAY_STOPPED,play_mode
	move.b	#0,disk_busy
	move.b	saved_border_on,border_on
	move.w	d0,error_number
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.l	#0,d0
	move.l	#$25,d1
	move.l	#$13,d2
	move.l	#6,d3
	move.l	#1,d4
	lea	txt_error_header,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	lea	txt_err_unknown,a0
	move.w	error_number,d0
	cmp.w	#$ffef,d0
	bne.s	.skip1
	lea	txt_err_drive_not_ready,a0
.skip1:
	cmp.w	#$fff3,d0
	bne.s	.skip2
	lea	txt_err_write_protected,a0
.skip2:
	cmp.w	#$fff2,d0
	bne.s	.skip3
	lea	txt_err_disk_changed,a0
.skip3:
	cmp.w	#$ffdf,d0
	bne.s	.skip4
	lea	txt_err_file_not_found,a0
.skip4:
	cmp.w	#$fff5,d0
	bne.s	.skip5
	lea	txt_err_read,a0
.skip5:
	cmp.w	#$ffb0,d0
	bne.s	.skip6
	lea	txt_err_not_a_tune,a0
.skip6:
	cmp.w	#ERR_DISK_FULL,d0
	bne.s	.skip7
	lea	txt_err_disk_full,a0
.skip7:
	cmp.w	#ERR_DRIVE_NOT_READY,d0
	bne.s	.skip8
	lea	txt_err_drive_not_ready,a0
.skip8:
	cmp.w	#ERR_WRITE_FAULT,d0
	bne.s	.skip9
	lea	txt_err_write,a0
.skip9:
	cmp.w	#ERR_CRC,d0
	beq.s	.bad_disk
	cmp.w	#ERR_SEEK,d0
	beq.s	.bad_disk
	cmp.w	#ERR_UNKNOWN_MEDIA,d0
	beq.s	.bad_disk
	cmp.w	#ERR_SECTOR_NOT_FOUND,d0
	bne.s	.skip10
.bad_disk:
	lea	txt_err_bad_disk,a0
.skip10:
	addi.w	#$10,text_row
	bsr.w	print_window_text
	move.w	error_number,d0
	neg.w	d0
	lea	txt_error_no_value,a0
	move.w	#1,d1
	bsr.w	to_decimal
	lea	txt_error_no,a0
	bsr.w	print_window_text
	lea	txt_newline,a0
	bsr.w	print_window_text
	lea	file_path,a0
	bsr.w	print_window_text
	lea	txt_newline,a0
	bsr.w	print_window_text
	lea	file_name,a0
	bsr.w	print_window_text
	move.w	active_window,previous_window
	move.w	#WIN_DISK_ERROR,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

error_number:			; $01390
	dc.w	0

txt_newline:			; $01392
	dc.w	$100

unused_exception_1:			; $01394
	move.w	#1,error_number
	bra.w	show_exception

exc_bus_error:			; $013a0
	move.w	#2,error_number
	st	crash_is_bus_error
	bra.w	show_exception

exc_address_error:			; $013b2
	move.w	#3,error_number
	st	crash_is_bus_error
	bra.w	show_exception

exc_illegal:			; $013c4
	move.w	#4,error_number
	bra.w	show_exception

exc_zero_divide:			; $013d0
	move.w	#5,error_number
	bra.w	show_exception

exc_chk:			; $013dc
	move.w	#6,error_number
	bra.w	show_exception

exc_trapv:			; $013e8
	move.w	#7,error_number
	bra.w	show_exception

exc_privilege:			; $013f2
	move.w	#8,error_number
	bra.s	show_exception

exc_trace:			; $013fc
	move.w	#9,error_number
	bra.s	show_exception

; Vectors $30-$5C. One of them ($3C) is an interrupt, so let the VBL and the
; keyboard through again. Otherwise the crash window could not be closed.
exc_unknown:			; $01406
	move.w	#$2300,sr
	move.w	#0,error_number
	bra.s	show_exception

exc_spurious:			; $01410
	move.w	#$2300,sr		; see exc_unknown
	move.w	#$13,error_number	; the last text in exception_text_table
	bra.s	show_exception

crash_registers:			; $0141a
	dcb.b	64,0

crash_sr:			; $0145a
	dc.w	0

crash_pc:			; $0145c
	dc.l	0

crash_access_info:			; $01460
	dc.w	0

crash_access_address:			; $01462
	dc.l	0

crash_instruction:			; $01466
	dc.w	0

crash_usp:			; $01468
	dc.l	0

crash_is_bus_error:			; $0146c
	dc.w	0

; Common crash handler: shows the exception and all registers in a window.
;
; A 68000 puts SR and PC on the stack, and four more words before them on a bus or
; address error. Later processors (longframe is set) always begin with SR and PC,
; then a format word, and put the details of a bus or address error after that.
show_exception:			; $0146e
	movem.l	d0-d7/a0-a7,crash_registers
	move.w	#$777,PALETTE_0.w
	tst.w	longframe.w
	bne.s	.long_frame
	tst.b	crash_is_bus_error
	beq.s	.skip2
	move.w	(sp)+,crash_access_info
	move.l	(sp)+,crash_access_address
	move.w	(sp)+,crash_instruction
.skip2:
	move.w	(sp)+,crash_sr
	move.l	(sp)+,crash_pc
	bra.w	.skip3
.long_frame:
	move.w	(sp),crash_sr
	move.l	2(sp),crash_pc
	tst.b	crash_is_bus_error
	beq.w	.skip3
	move.w	#$10,crash_access_info	; bit 4 = reading, as on a 68000
	move.b	6(sp),d0		; the frame format is in the top four bits
	andi.b	#$f0,d0
	cmpi.b	#$80,d0
	beq.s	.frame_68010
	cmpi.b	#$a0,d0
	beq.s	.frame_68030
	cmpi.b	#$b0,d0
	beq.s	.frame_68030
	sf	crash_is_bus_error	; unknown frame (68040, 68060): show no address
	bra.s	.skip3
.frame_68010:
	move.l	$a(sp),crash_access_address
	btst	#0,8(sp)		; set = reading
	bne.s	.skip3
	clr.w	crash_access_info
	bra.s	.skip3
.frame_68030:				; the 68020 has the same frames
	move.l	$10(sp),crash_access_address
	move.w	$a(sp),d1		; special status word
	btst	#8,d1			; set = the fault was on data
	beq.s	.instruction_fetch
	btst	#6,d1			; set = reading
	bne.s	.skip3
	clr.w	crash_access_info
	bra.s	.skip3
.instruction_fetch:			; the address depends on the pipe stage, B or C
	move.w	d1,d2
	andi.w	#$f000,d2
	beq.s	.skip3			; no stage given
	move.l	2(sp),d2
	addq.l	#4,d2			; short frame: stage B is at PC+4
	cmpi.b	#$a0,d0
	beq.s	.stage_b
	move.l	$24(sp),d2
.stage_b:
	andi.w	#$a000,d1
	beq.s	.store_address
	subq.l	#2,d2			; stage C is the word before
.store_address:
	move.l	d2,crash_access_address
.skip3:
	lea	screen_line_offsets,sp	; drop the frame, whatever its size
	move.l	usp,a0
	move.l	a0,crash_usp
	move.b	#PLAY_STOPPED,play_mode
	move.b	#0,disk_busy
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.l	#0,d0
	move.l	#$19,d1
	move.l	#$13,d2
	move.l	#$11,d3
	move.l	#1,d4
	lea	txt_exception_header,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	error_number,d0
	lsl.w	#2,d0
	lea	exception_text_table,a0
	move.l	0(a0,d0.w),a0
	addi.w	#$10,text_row
	bsr.w	print_window_text
	tst.b	crash_is_bus_error
	beq.s	.skip6
	btst	#4,crash_access_info+1
	beq.s	.skip4
	move.l	crash_access_address,d0
	move.w	#7,d1
	lea	txt_exc_reading_value,a0
	bsr.w	to_hex
	lea	txt_exc_reading,a0
	bra.s	.skip5
.skip4:
	move.l	crash_access_address,d0
	move.w	#7,d1
	lea	txt_exc_writing_value,a0
	bsr.w	to_hex
	lea	txt_exc_writing,a0
.skip5:
	bsr.w	print_window_text
	sf	crash_is_bus_error
.skip6:
	lea	crash_registers,a2
	lea	register_text_table,a3
	move.w	#$f,d3
.loop:
	moveq	#7,d1
	move.l	(a2)+,d0
	move.l	(a3)+,a0
	bsr.w	to_hex
	dbra	d3,.loop
	move.w	(a2)+,d0
	moveq	#3,d1
	lea	txt_reg_sr,a0
	bsr.w	to_hex
	move.l	(a2)+,d0
	moveq	#7,d1
	lea	txt_reg_pc,a0
	bsr.w	to_hex
	move.l	crash_usp,d0
	moveq	#7,d1
	lea	txt_reg_usp,a0
	bsr.w	to_hex
	lea	txt_registers,a0
	bsr.w	print_window_text
	move.w	active_window,previous_window
	move.w	#WIN_EXCEPTION,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_exception: (136,161)-(168,168)
close_exception_window:			; $015e6
	move.b	#0,window_open
	bsr.w	hide_mouse
	bsr.w	restore_window_background
	move.w	#WIN_MAIN,active_window
	bsr.w	draw_main_screen
	bsr.w	draw_pattern
	bra.w	main_loop

;======================================================================
; SOUND EDITOR
;======================================================================

; Zone in zones_main_screen: (160,87)-(215,108)
open_sound_editor:			; $0160a
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	move.b	record_on,saved_record_on
	move.b	#0,record_on
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	lea	main_screen_pixels,a1
	move.l	screen_address,a0
	move.w	#$1f3f,d0
.loop:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop
	move.w	#WIN_SOUND_EDITOR,active_window
	bsr.w	draw_sound_editor_screen
	bsr.w	draw_volume_envelope
	bsr.w	draw_pitch_envelope
	move.b	current_sound,d0
	lea	sed_txt_sound_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_sound,a0
	bsr.w	print_at
	move.b	current_sound,current_sound_copy
	lea	sed_txt_name_position,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	addq.l	#2,a0
	bsr.w	print_chars
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	(a0),d0
	lea	sed_txt_volume_speed_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_volume_speed,a0
	bsr.w	print_at
	move.b	current_pitch_env,d0
	lea	sed_txt_pitch_env_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_pitch_env,a0
	bsr.w	print_at
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	2(a0),d0
	lea	sed_txt_pitch_speed_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_pitch_speed,a0
	bsr.w	print_at
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

draw_sound_editor_screen:			; $01748
	lea	sound_editor_pixels,a0
	move.l	screen_address,a1
	move.w	#$1f3f,d0
.loop1:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop1
	lea	pitch_plot_addresses,a0
	move.l	screen_address,a1
	adda.l	#$4678,a1
	move.w	#$47,d0
.loop2:
	move.l	a1,(a0)+
	dbra	d0,.loop2
	rts

; Zone in zones_sound_editor: (0,0)-(10,10)
close_sound_editor:			; $0177c
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.w	#WIN_MAIN,active_window
	lea	main_screen_pixels,a0
	move.l	screen_address,a1
	move.w	#$1f3f,d0
.loop:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop
	move.b	current_sound,d0
	lea	txt_sound_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_sound,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at
	move.b	saved_record_on,record_on
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bsr.w	draw_edit_cursor
	bra.w	main_loop

unused_rts:			; $01804
	rts

draw_volume_envelope:			; $01806
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.l	screen_address,a3
	adda.l	#$788,a3
	move.w	#$23,d1
	moveq	#0,d2
	move.b	(a0)+,d0
	move.b	(a0)+,current_pitch_env
	move.b	(a0)+,d3
.loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.exit
	add.w	d0,d0
	lea	volume_line_offsets,a2
	move.w	0(a2,d0.w),d0
	move.l	a3,a1
	adda.w	d0,a1
	ori.b	#$f0,2(a1)
	ori.b	#$f0,$a2(a1)
	ori.b	#$f0,$142(a1)
	ori.b	#$f0,$1e2(a1)
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.exit
	add.w	d0,d0
	lea	volume_line_offsets,a2
	move.w	0(a2,d0.w),d0
	move.l	a3,a1
	adda.w	d0,a1
	ori.b	#$f,2(a1)
	ori.b	#$f,$a2(a1)
	ori.b	#$f,$142(a1)
	ori.b	#$f,$1e2(a1)
	addq.l	#1,a3
	bchg	#0,d2
	beq.s	.skip
	addq.l	#6,a3
.skip:
	dbra	d1,.loop
.exit:
	rts

unused_pitch_scroll_up:			; $018ac
	addq.w	#1,pitch_scroll_pos
	bsr.w	draw_pitch_envelope
	bra.w	main_loop

unused_pitch_scroll_down:			; $018ba
	subq.w	#1,pitch_scroll_pos
	bsr.w	draw_pitch_envelope
	bra.w	main_loop

; Not referenced
unused_word_2100:			; $018c8
	dc.w	$2100,$0000

; NOTE: returns at once, so the pitch envelope is never drawn (unfinished feature).
draw_pitch_envelope:			; $018cc
	rts

; The code that the RTS above disables. Never reached.
draw_pitch_envelope_disabled:			; $018ce
	bsr.w	erase_pitch_envelope
	lea	song_data,a1
	move.l	SONG_PITCH_ENVS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_pitch_env,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.l	screen_address,a1
	adda.l	#$4e28,a1
	move.w	#$23,d1
	moveq	#0,d2
	lea	pitch_plot_addresses,a2
.loop:
	moveq	#0,d0
	moveq	#0,d3
	move.b	(a0)+,d0
	bmi.w	.exit
	move.b	d0,d3
	lsl.b	#4,d3
	move.b	d0,d3
	lsl.w	#8,d0
	move.b	(a0)+,d0
	and.w	#$fff,d0
	btst	#7,d3
	bne.s	.skip1
	neg.l	d0
.skip1:
	cmp.w	#$21,d0
	bge.s	.skip2
	cmp.w	#$ffdf,d0
	ble.s	.skip2
	mulu.w	#SCREEN_LINE,d0
	adda.l	d0,a1
	move.l	a1,(a2)+
	ori.b	#$f0,2(a1)
	ori.b	#$f0,$a2(a1)
	ori.b	#$f0,$142(a1)
	ori.b	#$f0,$1e2(a1)
	suba.l	d0,a1
.skip2:
	moveq	#0,d0
	moveq	#0,d3
	move.b	(a0)+,d0
	bmi.s	.exit
	move.b	d0,d3
	lsl.b	#4,d3
	move.b	d0,d3
	lsl.w	#8,d0
	move.b	(a0)+,d0
	and.w	#$fff,d0
	btst	#7,d3
	bne.s	.skip3
	neg.l	d0
.skip3:
	cmp.w	#$21,d0
	bge.s	.skip4
	cmp.w	#$ffdf,d0
	ble.s	.skip4
	mulu.w	#SCREEN_LINE,d0
	adda.l	d0,a1
	move.l	a1,(a2)+
	ori.b	#$f,2(a1)
	ori.b	#$f,$a2(a1)
	ori.b	#$f,$142(a1)
	ori.b	#$f,$1e2(a1)
	suba.l	d0,a1
.skip4:
	addq.l	#1,a1
	bchg	#0,d2
	beq.s	.skip5
	addq.l	#6,a1
.skip5:
	dbra	d1,.loop
.exit:
	rts

pitch_scroll_pos:			; $019b2
	dc.w	0

pitch_plot_addresses:			; $019b4
	dcb.b	288,0

erase_pitch_envelope:			; $01ad4
	lea	pitch_plot_addresses,a0
	move.w	#$47,d0
.loop:
	move.l	(a0)+,a1
	move.b	#0,2(a1)
	move.b	#0,$a2(a1)
	move.b	#0,$142(a1)
	move.b	#0,$1e2(a1)
	dbra	d0,.loop
	rts

erase_previous_volume_envelope:			; $01afe
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	previous_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.l	d0,a0

erase_volume_envelope:			; $01b1c
	move.l	screen_address,a3
	adda.l	#$788,a3
	move.w	#$23,d1
	moveq	#0,d2
	move.b	(a0)+,d0
	addq.l	#2,a0
.loop:
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.exit
	add.w	d0,d0
	lea	volume_line_offsets,a2
	move.w	0(a2,d0.w),d0
	move.l	a3,a1
	adda.w	d0,a1
	move.b	#0,2(a1)
	move.b	#0,$a2(a1)
	move.b	#0,$142(a1)
	move.b	#0,$1e2(a1)
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	.exit
	add.w	d0,d0
	lea	volume_line_offsets,a2
	move.w	0(a2,d0.w),d0
	move.l	a3,a1
	adda.w	d0,a1
	move.b	#0,2(a1)
	move.b	#0,$a2(a1)
	move.b	#0,$142(a1)
	move.b	#0,$1e2(a1)
	addq.l	#1,a3
	bchg	#0,d2
	beq.s	.skip
	addq.l	#6,a3
.skip:
	dbra	d1,.loop
.exit:
	rts

; Draw the volume envelope with the mouse.
; Zone in zones_sound_editor: (16,16)-(303,84)
draw_envelope_with_mouse:			; $01b9e
	bsr.w	hide_mouse
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d2
	move.b	current_sound,d2
	lsl.w	#2,d2
	move.l	0(a0,d2.w),d2
	move.l	a1,a0
	adda.l	d2,a0
	bsr.w	erase_volume_envelope
	moveq	#0,d0
	move.w	mouse_x,d0
	sub.w	#$10,d0
	lsr.w	#2,d0
	moveq	#0,d1
	move.w	mouse_y,d1
	sub.w	#$10,d1
	lsr.w	#2,d1
	tst.w	d1
	bne.s	.skip1
	move.b	#$10,d1
	bra.s	.skip2
.skip1:
	neg.w	d1
	and.w	#$f,d1
.skip2:
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d2
	move.b	current_sound,d2
	lsl.w	#2,d2
	move.l	0(a0,d2.w),d2
	move.l	a1,a0
	adda.l	d2,a0
	tst.b	2(a0,d0.w)
	bmi.s	.skip3
	move.b	d1,3(a0,d0.w)
.skip3:
	bsr.w	draw_volume_envelope
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

volume_line_offsets:			; $01c28
	dc.w	$2a80,$2800,$2580,$2300,$2080,$1e00,$1b80,$1900
	dc.w	$1680,$1400,$1180,$0f00,$0c80,$0a00,$0780,$0500
	dc.w	$0280,$0000,$0000,$0000,$0000

; Zone in zones_sound_editor: (298,178)-(308,188)
sed_sound_up:			; $01c52
	move.b	current_sound,previous_sound
	addq.b	#1,current_sound
	cmpi.b	#$1f,current_sound
	ble.s	.skip
	move.b	#$1f,current_sound
.skip:
	move.b	current_sound,current_sound_copy
	move.b	#5,value_click_delay
	bra.w	sed_show_sound

; Zone in zones_sound_editor: (309,178)-(319,188)
sed_sound_down:			; $01c8a
	move.b	current_sound,previous_sound
	subq.b	#1,current_sound
	cmpi.b	#1,current_sound
	bge.s	.skip
	move.b	#1,current_sound
.skip:
	move.b	current_sound,current_sound_copy
	move.b	#5,value_click_delay

sed_show_sound:			; $01cbe
	move.b	current_sound,d0
	lea	sed_txt_sound_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_sound,a0
	bsr.w	print_at_hiding_mouse
	lea	sed_txt_name_position,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	addq.l	#2,a0
	bsr.w	print_chars
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	(a0),d0
	lea	sed_txt_volume_speed_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_volume_speed,a0
	bsr.w	print_at_hiding_mouse
	bsr.w	erase_previous_volume_envelope
	bsr.w	draw_volume_envelope
	bsr.w	draw_pitch_envelope
	bra.w	sed_show_pitch_env
; (never reached)
	bra.w	main_loop

; Zone in zones_sound_editor: (298,189)-(308,199)
sed_pitch_env_up:			; $01d4c
	move.b	current_pitch_env,previous_pitch_env
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	1(a0),current_pitch_env
	addq.b	#1,current_pitch_env
	cmpi.b	#$20,current_pitch_env
	ble.s	.skip
	move.b	#$20,current_pitch_env
.skip:
	move.b	#5,value_click_delay
	bra.w	sed_store_pitch_env

; Zone in zones_sound_editor: (309,189)-(319,199)
sed_pitch_env_down:			; $01da0
	move.b	current_pitch_env,previous_pitch_env
	subq.b	#1,current_pitch_env
	cmpi.b	#0,current_pitch_env
	bge.s	.skip
	move.b	#0,current_pitch_env
.skip:
	move.b	#5,value_click_delay

sed_store_pitch_env:			; $01dca
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	current_pitch_env,1(a0)

sed_show_pitch_env:			; $01df0
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	2(a0),d0
	lea	sed_txt_pitch_speed_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_pitch_speed,a0
	bsr.w	print_at_hiding_mouse
	move.b	current_pitch_env,d0
	lea	sed_txt_pitch_env_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_pitch_env,a0
	bsr.w	print_at_hiding_mouse
	bsr.w	draw_pitch_envelope
	bra.w	main_loop

; Zone in zones_sound_editor: (194,178)-(204,188)
sed_volume_speed_up:			; $01e50
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	addq.b	#1,(a0)
	move.b	#5,value_click_delay
	bra.w	sed_show_volume_speed

; Zone in zones_sound_editor: (205,178)-(215,188)
sed_volume_speed_down:			; $01e7c
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	subq.b	#1,(a0)
	tst.b	(a0)
	bpl.s	.skip
	move.b	#0,(a0)
.skip:
	move.b	#5,value_click_delay

sed_show_volume_speed:			; $01eac
	move.b	(a0),d0
	lea	sed_txt_volume_speed_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_volume_speed,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_sound_editor: (194,189)-(204,199)
sed_pitch_speed_up:			; $01eca
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	addq.b	#1,2(a0)
	move.b	#5,value_click_delay
	bra.w	sed_show_pitch_speed

; Zone in zones_sound_editor: (205,189)-(215,199)
sed_pitch_speed_down:			; $01ef8
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	subq.b	#1,2(a0)
	tst.b	2(a0)
	bpl.s	.skip
	move.b	#0,2(a0)
.skip:
	move.b	#5,value_click_delay

sed_show_pitch_speed:			; $01f2e
	move.b	2(a0),d0
	lea	sed_txt_pitch_speed_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_pitch_speed,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_sound_editor: (216,178)-(277,188)
sed_reset_sound:			; $01f4e
	move.b	current_sound,previous_sound
	move.b	#1,current_sound
	move.b	current_sound,current_sound_copy
	bra.w	sed_show_sound

; Zone in zones_sound_editor: (216,189)-(277,199)
sed_reset_pitch_env:			; $01f6e
	move.b	current_pitch_env,previous_pitch_env
	move.b	#0,current_pitch_env
	lea	song_data,a1
	move.l	SONG_SOUNDS(a1),a0
	adda.l	a1,a0
	moveq	#0,d0
	move.b	current_sound,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	move.l	a1,a0
	adda.w	d0,a0
	move.b	current_pitch_env,1(a0)
	bra.w	sed_show_pitch_env

;======================================================================
; CURSOR MOVEMENT AND PATTERN DISPLAY
;======================================================================

key_cursor_left:			; $01faa
	btst	#3,shift_state
	bne.w	btn_pattern_down
	btst	#2,shift_state
	bne.s	mouse_left_by_key
	btst	#0,shift_state
	bne.s	cursor_prev_channel
	btst	#1,shift_state
	bne.s	cursor_prev_channel
	subq.b	#1,cursor_column
	bpl.s	.skip2
	move.b	#6,cursor_column
	subq.b	#1,cursor_channel
	bpl.s	.skip1
	move.b	#3,cursor_channel
	move.b	#3,cursor_column
.skip1:
	bsr.w	draw_edit_cursor
	bra.w	back_to_main_loop
.skip2:
	bsr.w	draw_edit_cursor
	bra.w	back_to_main_loop

cursor_prev_channel:			; $0200c
	tst.b	cursor_column
	bne.s	.skip
	subq.b	#1,cursor_channel
	bpl.s	.skip
	move.b	#3,cursor_channel
.skip:
	move.b	#0,cursor_column
	bsr.w	draw_edit_cursor
	bra.w	back_to_main_loop

mouse_left_by_key:			; $02034
	subq.w	#1,mouse_x
	move.w	#1,key_repeat_timer
	bra.w	main_loop

key_cursor_right:			; $02046
	btst	#3,shift_state
	bne.w	btn_pattern_up
	btst	#2,shift_state
	bne.s	mouse_right_by_key
	btst	#0,shift_state
	bne.s	cursor_next_channel
	btst	#1,shift_state
	bne.s	cursor_next_channel
	addq.b	#1,cursor_column
	cmpi.b	#6,cursor_column
	bls.s	.skip
	move.b	#0,cursor_column
	bra.s	cursor_next_channel
.skip:
	bsr.w	draw_edit_cursor
	bra.w	back_to_main_loop

cursor_next_channel:			; $02092
	addq.b	#1,cursor_channel
	cmpi.b	#4,cursor_channel
	blt.s	.skip
	move.b	#0,cursor_channel
.skip:
	move.b	#0,cursor_column
	bsr.w	draw_edit_cursor
	bra.w	back_to_main_loop

mouse_right_by_key:			; $020ba
	addq.w	#1,mouse_x
	move.w	#1,key_repeat_timer
	bra.w	main_loop

; Zone in zones_main_screen: (64,10)-(95,42)
btn_rewind:			; $020cc
	btst	#3,shift_state
	bne.w	btn_position_up
	btst	#2,shift_state
	bne.s	mouse_up_by_key
	btst	#0,shift_state
	bne.s	.skip
	btst	#1,shift_state
	bne.s	.skip
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	current_step,d0
	sub.b	d0,ST_ROW(a0)
	bpl.s	.repeat
	subi.b	#$c0,ST_ROW(a0)
.repeat:
	tst.b	play_mode
	bne.s	.done1
	bsr.w	play_row_if_monitor_on
	bsr.w	draw_pattern
.done1:
	bra.w	back_to_main_loop
.skip:
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	subq.b	#4,ST_ROW(a0)
	bpl.s	.done2
	subi.b	#$c0,ST_ROW(a0)
.done2:
	bra.s	.repeat

mouse_up_by_key:			; $0213e
	subq.w	#1,mouse_y
	move.w	#1,key_repeat_timer
	bra.w	main_loop

; Zone in zones_main_screen: (96,10)-(127,42)
btn_fast_forward:			; $02150
	btst	#3,shift_state
	bne.w	btn_position_down
	btst	#2,shift_state
	bne.s	mouse_down_by_key
	btst	#0,shift_state
	bne.s	.skip
	btst	#1,shift_state
	bne.s	.skip
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	current_step,d0
	add.b	d0,ST_ROW(a0)
	cmpi.b	#$3f,ST_ROW(a0)
	ble.s	.repeat
	subi.b	#$40,ST_ROW(a0)
.repeat:
	tst.b	play_mode
	bne.s	.done1
	bsr.w	play_row_if_monitor_on
	bsr.w	draw_pattern
.done1:
	bra.w	back_to_main_loop
.skip:
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	addq.b	#4,ST_ROW(a0)
	cmpi.b	#$3f,ST_ROW(a0)
	ble.s	.done2
	subi.b	#$40,ST_ROW(a0)
.done2:
	bra.s	.repeat

mouse_down_by_key:			; $021ce
	addq.w	#1,mouse_y
	move.w	#1,key_repeat_timer
	bra.w	main_loop

; Move the edit position down by the current step, and play the row if MONITOR is on.
advance_row:			; $021e0
	tst.b	monitor_on
	beq.s	.skip1
	bsr.w	play_current_row
.skip1:
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	current_step,d0
	add.b	d0,ST_ROW(a0)
	cmpi.b	#$3f,ST_ROW(a0)
	ble.s	.skip2
	subi.b	#$40,ST_ROW(a0)
.skip2:
	tst.b	play_mode
	bne.s	.done
	bsr.w	draw_pattern
.done:
	bra.w	back_to_main_loop

play_row_if_monitor_on:			; $0221e
	tst.b	monitor_on
	beq.s	play_current_row_exit

; Copy the current row to row_buffer, so that the VBL handler plays it.
play_current_row:			; $02226
	moveq	#0,d0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_ROW(a0),d0
	mulu.w	#ROW_SIZE,d0
	lea	song_data,a2
	adda.l	SONG_PATTERNS(a2),a2
	adda.l	d0,a2
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a2
	lea	row_buffer,a1
	moveq	#$c,d0
.loop:
	move.b	(a2)+,(a1)+
	dbra	d0,.loop

play_current_row_exit:			; $0226e
	rts

redraw_pattern_if_stopped:			; $02270
	tst.b	play_mode
	bne.w	draw_pattern_exit

; Draw the nine visible pattern rows.
draw_pattern:			; $0227a
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_ROW(a0),draw_row_number
	lea	pattern_line_texts,a1
	moveq	#8,d5
	subq.b	#4,draw_row_number
.loop1:
	addq.l	#2,a1
	move.b	draw_row_number,d0
	bpl.s	.skip1
	subi.b	#$c0,draw_row_number
.skip1:
	cmpi.b	#$40,draw_row_number
	blt.s	.skip2
	move.b	#0,draw_row_number
.skip2:
	moveq	#0,d0
	move.b	draw_row_number,d0
	mulu.w	#ROW_SIZE,d0
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	adda.l	d0,a0
	moveq	#0,d0
	lea	song_data,a3
	adda.l	SONG_STATE(a3),a3
	move.b	ST_POSITION(a3),d0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	move.b	draw_row_number,d0
	moveq	#1,d1
	bsr.w	write_hex_digits
	addq.b	#1,draw_row_number
	moveq	#2,d6
	addq.l	#3,a1
.loop2:
	moveq	#0,d0
	move.b	(a0)+,d0
	bpl.s	.skip3
	move.b	#$2d,(a1)+
	move.b	#$2d,(a1)+
	move.b	#$2d,(a1)+
	bra.s	.skip4
.skip3:
	lea	note_names,a2
	add.w	d0,d0
	add.w	d0,d0
	adda.w	d0,a2
	move.b	(a2),(a1)+
	move.b	1(a2),(a1)+
	move.b	2(a2),(a1)+
.skip4:
	move.b	(a0)+,d0
	lsl.l	#8,d0
	move.b	(a0)+,d0
	lsl.l	#8,d0
	move.b	(a0)+,d0
	moveq	#5,d1
	bsr.w	write_hex_digits
	addq.l	#7,a1
	dbra	d6,.loop2
	move.b	(a0)+,d0
	beq.s	.skip5
	moveq	#1,d1
	bsr.w	write_hex_digits
	addq.l	#2,a1
	bra.s	.skip6
.skip5:
	move.b	#$2d,(a1)+
	move.b	#$2d,(a1)+
.skip6:
	move.b	#$30,(a1)+
	move.b	#$30,(a1)+
	move.b	#$30,(a1)+
	addq.l	#1,a1
	dbra	d5,.loop1
	lea	pattern_line_texts(pc),a0
	moveq	#8,d5
.loop3:
	bsr.w	print_pattern_line
	dbra	d5,.loop3

draw_pattern_exit:			; $02386
	rts

; Write d0 as hex digits. In: a1 = text, d1 = digits - 1
write_hex_digits:			; $02388
	lea	hex_digits,a6
.loop:
	move.b	d0,d2
	and.w	#$f,d2
	move.b	0(a6,d2.w),d2
	move.b	d2,0(a1,d1.w)
	lsr.l	#4,d0
	dbra	d1,.loop
	rts

draw_row_number:			; $023a4
	dc.w	0

draw_edit_cursor:			; $023a6
	tst.w	active_window
	beq.w	.skip1
	rts
.skip1:
	bsr.w	hide_mouse
	cmpi.b	#1,cursor_shape
	bne.s	.skip2
	bsr.w	erase_digit_cursor
	bra.s	.skip4
.skip2:
	cmpi.b	#2,cursor_shape
	bne.s	.skip3
	bsr.w	erase_note_cursor
	bra.s	.skip4
.skip3:
	cmpi.b	#3,cursor_shape
	bne.s	.skip4
	bsr.w	erase_sample_cursor
.skip4:
	tst.b	cursor_column
	beq.w	draw_note_cursor
	move.l	screen_address,a0
	adda.l	#$64b8,a0
	moveq	#0,d0
	move.b	cursor_channel,d0
	cmp.b	#3,d0
	beq.s	.skip5
	mulu.w	#$28,d0
	adda.l	d0,a0
	moveq	#0,d0
	move.b	cursor_column,d0
	bclr	#0,d0
	add.w	d0,d0
	add.w	d0,d0
	adda.l	d0,a0
	btst	#0,cursor_column
	beq.s	draw_digit_cursor
	addq.l	#1,a0
	bra.s	draw_digit_cursor
.skip5:
	cmpi.b	#3,cursor_column
	bls.s	.skip6
	move.b	#0,cursor_channel
	move.b	#0,cursor_column
	bra.w	draw_edit_cursor
.skip6:
	move.l	screen_address,a0
	adda.l	#$6530,a0
	moveq	#0,d0
	move.b	cursor_column,d0
	subq.b	#1,d0
	bclr	#0,d0
	add.w	d0,d0
	add.w	d0,d0
	adda.l	d0,a0
	move.b	cursor_column,d0
	subq.b	#1,d0
	btst	#0,d0
	beq.s	draw_digit_cursor
	addq.l	#1,a0

draw_digit_cursor:			; $0247c
	move.l	a0,digit_cursor_addr
	move.b	#1,cursor_shape
	move.b	#$ff,2(a0)
	move.b	#$ff,$a2(a0)
	move.b	#$ff,$142(a0)
	move.b	#$ff,$1e2(a0)
	move.b	#$ff,$282(a0)
	move.b	#$ff,$322(a0)
	move.b	#$ff,$3c2(a0)
	move.b	#$ff,6(a0)
	move.b	#$ff,$a6(a0)
	move.b	#$ff,$146(a0)
	move.b	#$ff,$1e6(a0)
	move.b	#$ff,$286(a0)
	move.b	#$ff,$326(a0)
	move.b	#$ff,$3c6(a0)
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	rts

erase_digit_cursor:			; $024e8
	move.l	digit_cursor_addr,a1
	move.b	#0,2(a1)
	move.b	#0,$a2(a1)
	move.b	#0,$142(a1)
	move.b	#0,$1e2(a1)
	move.b	#0,$282(a1)
	move.b	#0,$322(a1)
	move.b	#0,$3c2(a1)
	move.b	#0,6(a1)
	move.b	#0,$a6(a1)
	move.b	#0,$146(a1)
	move.b	#0,$1e6(a1)
	move.b	#0,$286(a1)
	move.b	#0,$326(a1)
	move.b	#0,$3c6(a1)
	rts

draw_note_cursor:			; $02544
	move.l	screen_address,a0
	adda.l	#$64b0,a0
	moveq	#0,d0
	move.b	cursor_channel,d0
	cmp.b	#3,d0
	beq.s	.skip1
	mulu.w	#$28,d0
	adda.l	d0,a0
	move.b	#2,cursor_shape
	bra.s	.skip2
.skip1:
	move.l	screen_address,a0
	adda.l	#$6528,a0
	move.b	#3,cursor_shape
.skip2:
	move.l	a0,note_cursor_addr
	move.l	#$ffffffff,2(a0)
	move.l	#$ffffffff,$a2(a0)
	move.l	#$ffffffff,$142(a0)
	move.l	#$ffffffff,$1e2(a0)
	move.l	#$ffffffff,$282(a0)
	move.l	#$ffffffff,$322(a0)
	move.l	#$ffffffff,$3c2(a0)
	move.w	#$ffff,6(a0)
	move.w	#$ffff,$a6(a0)
	move.w	#$ffff,$146(a0)
	move.w	#$ffff,$1e6(a0)
	move.w	#$ffff,$286(a0)
	move.w	#$ffff,$326(a0)
	move.w	#$ffff,$3c6(a0)
	cmp.b	#3,d0
	beq.s	.skip3
	move.l	#$ff80ffff,$a(a0)
	move.l	#$ff80ffff,$aa(a0)
	move.l	#$ff80ffff,$14a(a0)
	move.l	#$ff80ffff,$1ea(a0)
	move.l	#$ff80ffff,$28a(a0)
	move.l	#$ff80ffff,$32a(a0)
	move.l	#$ff80ffff,$3ca(a0)
	move.w	#$ff80,$e(a0)
	move.w	#$ff80,$ae(a0)
	move.w	#$ff80,$14e(a0)
	move.w	#$ff80,$1ee(a0)
	move.w	#$ff80,$28e(a0)
	move.w	#$ff80,$32e(a0)
	move.w	#$ff80,$3ce(a0)
.skip3:
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	rts

erase_note_cursor:			; $0265c
	move.l	note_cursor_addr,a0
	move.l	#0,2(a0)
	move.l	#0,$a2(a0)
	move.l	#0,$142(a0)
	move.l	#0,$1e2(a0)
	move.l	#0,$282(a0)
	move.l	#0,$322(a0)
	move.l	#0,$3c2(a0)
	move.w	#0,6(a0)
	move.w	#0,$a6(a0)
	move.w	#0,$146(a0)
	move.w	#0,$1e6(a0)
	move.w	#0,$286(a0)
	move.w	#0,$326(a0)
	move.w	#0,$3c6(a0)
	move.l	#$ff,$a(a0)
	move.l	#$ff,$aa(a0)
	move.l	#$ff,$14a(a0)
	move.l	#$ff,$1ea(a0)
	move.l	#$ff,$28a(a0)
	move.l	#$ff,$32a(a0)
	move.l	#$ff,$3ca(a0)
	move.w	#0,$e(a0)
	move.w	#0,$ae(a0)
	move.w	#0,$14e(a0)
	move.w	#0,$1ee(a0)
	move.w	#0,$28e(a0)
	move.w	#0,$32e(a0)
	move.w	#0,$3ce(a0)
	rts

erase_sample_cursor:			; $02728
	move.l	note_cursor_addr,a0
	move.l	#0,2(a0)
	move.l	#0,$a2(a0)
	move.l	#0,$142(a0)
	move.l	#0,$1e2(a0)
	move.l	#0,$282(a0)
	move.l	#0,$322(a0)
	move.l	#0,$3c2(a0)
	move.w	#0,6(a0)
	move.w	#0,$a6(a0)
	move.w	#0,$146(a0)
	move.w	#0,$1e6(a0)
	move.w	#0,$286(a0)
	move.w	#0,$326(a0)
	move.w	#0,$3c6(a0)
	rts

note_cursor_addr:			; $02792
	dc.l	0

cursor_shape:			; $02796
	dc.w	0

;======================================================================
; CHANNEL BUTTONS
;======================================================================

; Zone in zones_main_screen: (32,161)-(56,166)
btn_select_channel_1:			; $02798
	move.b	#0,cursor_channel
	move.b	#0,cursor_column
	bsr.w	draw_edit_cursor
	bra.w	main_loop

; Zone in zones_main_screen: (112,161)-(136,166)
btn_select_channel_2:			; $027b0
	move.b	#1,cursor_channel
	move.b	#0,cursor_column
	bsr.w	draw_edit_cursor
	bra.w	main_loop

; Zone in zones_main_screen: (192,161)-(216,166)
btn_select_channel_3:			; $027c8
	move.b	#2,cursor_channel
	move.b	#0,cursor_column
	bsr.w	draw_edit_cursor
	bra.w	main_loop

; Zone in zones_main_screen: (272,161)-(287,166)
btn_select_channel_4:			; $027e0
	move.b	#3,cursor_channel
	move.b	#0,cursor_column
	bsr.w	draw_edit_cursor
	bra.w	main_loop

; Zone in zones_main_screen: (57,120)-(77,131)
btn_mute_channel_1:			; $027f8
	bchg	#0,channel_enable_mask
	bsr.w	hide_mouse
	move.l	channel_1_icon_other,a0
	move.l	channel_1_icon_current,a1
	move.l	a0,channel_1_icon_current
	move.l	a1,channel_1_icon_other
	move.l	screen_address,a1
	adda.l	#$4b18,a1
	bra.w	draw_channel_icon

; Zone in zones_main_screen: (136,120)-(157,131)
btn_mute_channel_2:			; $0282c
	bchg	#1,channel_enable_mask
	bsr.w	hide_mouse
	move.l	channel_2_icon_other,a0
	move.l	channel_2_icon_current,a1
	move.l	a0,channel_2_icon_current
	move.l	a1,channel_2_icon_other
	move.l	screen_address,a1
	adda.l	#$4b40,a1
	bra.w	draw_channel_icon

; Zone in zones_main_screen: (217,120)-(237,131)
btn_mute_channel_3:			; $02860
	bchg	#2,channel_enable_mask
	bsr.w	hide_mouse
	move.l	channel_3_icon_other,a0
	move.l	channel_3_icon_current,a1
	move.l	a0,channel_3_icon_current
	move.l	a1,channel_3_icon_other
	move.l	screen_address,a1
	adda.l	#$4b68,a1
	bra.w	draw_channel_icon

; Zone in zones_main_screen: (281,120)-(301,131)
btn_mute_channel_4:			; $02894
	tst.b	machine_type
	beq.w	main_loop
	bchg	#3,channel_enable_mask
	bsr.w	hide_mouse
	move.l	channel_4_icon_other,a0
	move.l	channel_4_icon_current,a1
	move.l	a0,channel_4_icon_current
	move.l	a1,channel_4_icon_other
	move.l	screen_address,a1
	adda.l	#$4b88,a1
	bra.w	draw_channel_icon

unused_invert_channel_4_icon:			; $028d2
	bsr.w	hide_mouse
	move.l	screen_address,a1
	adda.l	#$4b88,a1
	move.w	#$b,d2
.loop:
	eori.w	#$ff,(a1)
	eori.w	#$ffff,(a1)
	adda.l	#SCREEN_LINE,a1
	dbra	d2,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

draw_channel_icon:			; $02904
	move.w	#$b,d2
.loop:
	movep.l	1(a0),d0
	movep.l	d0,1(a1)
	movem.l	8(a0),d0-d1
	movem.l	d0-d1,8(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d2,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Plain ST: channel 4 is always off. Called every time the main screen is drawn.
disable_channel_4:			; $02938
	bsr.w	hide_mouse
	bclr	#3,channel_enable_mask
	beq.s	.draw			; already off, only draw the icon
	move.l	channel_4_icon_other,a0
	move.l	channel_4_icon_current,a1
	move.l	a0,channel_4_icon_current
	move.l	a1,channel_4_icon_other
.draw:
	move.l	channel_4_icon_current,a0
	move.l	screen_address,a1
	adda.l	#$4b88,a1
	move.w	#$b,d2
.loop:
	movep.l	1(a0),d0
	movep.l	d0,1(a1)
	movem.l	8(a0),d0-d1
	movem.l	d0-d1,8(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d2,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	rts

channel_1_icon_other:			; $0299a
	dc.l	gfx_channel_1_off

channel_1_icon_current:			; $0299e
	dc.l	gfx_channel_1_on

channel_2_icon_other:			; $029a2
	dc.l	gfx_channel_2_off

channel_2_icon_current:			; $029a6
	dc.l	gfx_channel_2_on

channel_3_icon_other:			; $029aa
	dc.l	gfx_channel_3_off

channel_3_icon_current:			; $029ae
	dc.l	gfx_channel_3_on

channel_4_icon_other:			; $029b2
	dc.l	gfx_channel_4_off

channel_4_icon_current:			; $029b6
	dc.l	gfx_channel_4_on

channel_enable_mask:			; $029ba
	dc.w	$f00

key_goto_row_00:			; $029bc
	tst.w	active_window
	bne.w	main_loop
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#0,ST_ROW(a0)
	tst.b	play_mode
	bne.w	main_loop
	bsr.w	draw_pattern
	bra.w	main_loop

key_goto_row_10:			; $029e8
	tst.w	active_window
	bne.w	main_loop
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#$10,ST_ROW(a0)
	tst.b	play_mode
	bne.w	main_loop
	bsr.w	draw_pattern
	bra.w	main_loop

key_goto_row_20:			; $02a14
	tst.w	active_window
	bne.w	main_loop
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#$20,ST_ROW(a0)
	tst.b	play_mode
	bne.w	main_loop
	bsr.w	draw_pattern
	bra.w	main_loop

key_goto_row_30:			; $02a40
	tst.w	active_window
	bne.w	main_loop
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#$30,ST_ROW(a0)
	tst.b	play_mode
	bne.w	main_loop
	bsr.w	draw_pattern
	bra.w	main_loop

;======================================================================
; MAIN SCREEN
;======================================================================

draw_main_screen:			; $02a6c
	lea	main_screen_pixels,a0
	move.l	screen_address,a1
	move.w	#$1f3f,d0
.loop1:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop1
	lea	gfx_lower_border,a0
	move.l	screen_address,a1
	adda.l	#$7d00,a1
	move.w	#$3b,d0
.loop2:
	move.l	#0,(a1)+
	move.l	#0,(a1)+
	dbra	d0,.loop2
	move.w	#$1cb,d0
.loop3:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	dbra	d0,.loop3
	move.w	#$12b,d0
.loop4:
	move.l	#0,(a1)+
	move.l	#0,(a1)+
	dbra	d0,.loop4
	move.l	screen_address,a0
	lea	mouse_background,a1
	move.l	a0,mouse_screen_addr
	movem.l	0(a0),d0-d3
	movem.l	d0-d3,0(a1)
	movem.l	$a0(a0),d0-d3
	movem.l	d0-d3,$10(a1)
	movem.l	$140(a0),d0-d3
	movem.l	d0-d3,$20(a1)
	movem.l	$1e0(a0),d0-d3
	movem.l	d0-d3,$30(a1)
	movem.l	$280(a0),d0-d3
	movem.l	d0-d3,$40(a1)
	movem.l	$320(a0),d0-d3
	movem.l	d0-d3,$50(a1)
	movem.l	$3c0(a0),d0-d3
	movem.l	d0-d3,$60(a1)
	movem.l	$460(a0),d0-d3
	movem.l	d0-d3,$70(a1)
	movem.l	$500(a0),d0-d3
	movem.l	d0-d3,$80(a1)
	movem.l	$5a0(a0),d0-d3
	movem.l	d0-d3,$90(a1)
	movem.l	$640(a0),d0-d3
	movem.l	d0-d3,$a0(a1)
	movem.l	$6e0(a0),d0-d3
	movem.l	d0-d3,$b0(a1)
	movem.l	$780(a0),d0-d3
	movem.l	d0-d3,$c0(a1)
	movem.l	$820(a0),d0-d3
	movem.l	d0-d3,$d0(a1)
	movem.l	$8c0(a0),d0-d3
	movem.l	d0-d3,$e0(a1)
	movem.l	$960(a0),d0-d3
	movem.l	d0-d3,$f0(a1)
	bsr.w	stop_playback_unless_sound_editor
	move.l	sysbase.w,a0
	move.b	2(a0),d0
	lea	txt_tos_major,a0
	move.w	#0,d1
	bsr.w	to_hex
	move.l	sysbase.w,a0
	move.b	3(a0),d0
	lea	txt_tos_minor,a0
	move.w	#1,d1
	bsr.w	to_hex
	move.l	phystop.w,d0
	divu.w	#$400,d0
	divu.w	#$400,d0
	lea	txt_memory_mb,a0
	move.w	#1,d1
	bsr.w	to_decimal
	move.l	phystop.w,d0
	and.l	#$ffff0000,d0
	divs.w	#$400,d0
	divu.w	#$64,d0
	lea	txt_memory_fraction,a0
	move.w	#0,d1
	bsr.w	to_decimal
	lea	gfx_data_arrows_two_digits,a0
	move.l	screen_address,a1
	adda.l	#$44b0,a1
	moveq	#$a,d0
.loop5:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	move.l	8(a0),8(a1)
	move.l	$c(a0),$c(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop5
	bsr.w	draw_main_texts
	bsr.w	draw_all_values
	rts

draw_main_texts:			; $02c46
	lea	txt_version,a0
	bsr.w	print_at
	lea	txt_filename,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_sample,d0
	lea	sample_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at_hiding_mouse
	lea	fx_names,a0
	bsr.w	print_at
	cmpi.b	#MACHINE_TT,machine_type
	bne.s	.skip1
	lea	txt_machine_tt,a0
	bsr.w	print_at
	bra.s	.exit
.skip1:
	cmpi.b	#MACHINE_FALCON,machine_type
	bne.s	.skip3
	lea	txt_machine_falcon,a0
	bsr.w	print_at
	bra.s	.exit
.skip3:
	tst.b	machine_type
	beq.w	.skip2
	lea	txt_machine_ste,a0
	bsr.w	print_at
	bra.s	.exit
.skip2:
	lea	txt_machine_st,a0
	bsr.w	print_at
	bsr.w	disable_channel_4
.exit:
	rts

init_screen:			; $02cd0
	tst.b	reset_occurred
	bne.s	.skip
	move.w	#2,-(sp)
	trap	#$e		; XBIOS Physbase
	addq.l	#2,sp
	move.l	d0,saved_physbase
	move.w	#3,-(sp)
	trap	#$e		; XBIOS Logbase
	addq.l	#2,sp
	move.l	d0,saved_logbase
	move.w	#4,-(sp)
	trap	#$e		; XBIOS Getrez
	addq.l	#2,sp
	move.w	d0,saved_resolution
	dc.w	$a00a		; Line-A: hide mouse
	move.l	saved_physbase,a0
	suba.l	#$2000,a0
	move.l	phystop.w,d0		; a small Falcon mode has its screen too near the
	subi.l	#$a000,d0		; end of the memory for ours
	cmp.l	a0,d0
	bhs.s	.fits
	move.l	d0,a0
.fits:
	move.l	a0,screen_address
	move.w	#0,-(sp)
	move.l	a0,-(sp)
	move.l	a0,-(sp)
	move.w	#5,-(sp)
	trap	#$e		; XBIOS Setscreen
	adda.l	#$c,sp
	move.l	screen_address,a0
	adda.l	#$64b0,a0
	move.l	a0,note_cursor_addr
	rts
.skip:
	move.l	screen_address,a0
	move.w	#$ffff,-(sp)
	move.l	a0,-(sp)
	move.l	a0,-(sp)
	move.w	#5,-(sp)
	trap	#$e		; XBIOS Setscreen
	adda.l	#$c,sp
	rts

; Save what Getrez and the 16 ST colours do not tell: the shift mode and the 256
; colours on a TT, the video mode and its colours on a Falcon.
save_extended_mode:
	cmpi.b	#MACHINE_TT,machine_type
	blo.s	.exit
	bhi.s	.falcon
	move.w	#$51,-(sp)
	trap	#$e		; XBIOS EgetShift
	addq.l	#2,sp
	move.w	d0,saved_extended_mode
	move.w	#$55,d0		; XBIOS EgetPalette
	bra.s	tt_palette_call
.falcon:
	move.w	#-1,-(sp)
	move.w	#$58,-(sp)
	trap	#$e		; XBIOS VsetMode (read only)
	addq.l	#4,sp
	move.w	d0,saved_extended_mode
	move.w	#$5e,d0		; XBIOS VgetRGB
	bra.s	falcon_palette_call
.exit:
	rts

; Read or set all 256 TT colours. In: d0 = XBIOS function number
tt_palette_call:
	pea	saved_extended_palette
	move.w	#256,-(sp)
	move.w	#0,-(sp)
	move.w	d0,-(sp)
	trap	#$e
	lea	10(sp),sp
	rts

; Read or set the colours of the saved Falcon mode, which must be the current mode.
; The low three bits of the mode give the colours: 2, 4, 16, 256, and 4 = true
; colour, which has no palette. In: d0 = XBIOS function number
falcon_palette_call:
	move.w	saved_extended_mode,d1
	andi.w	#7,d1
	cmpi.w	#4,d1
	bhs.s	.exit
	add.w	d1,d1
	lea	.colours,a0
	pea	saved_extended_palette
	move.w	0(a0,d1.w),-(sp)
	move.w	#0,-(sp)
	move.w	d0,-(sp)
	trap	#$e
	lea	10(sp),sp
.exit:
	rts
.colours:
	dc.w	2,4,16,256

; Go back to the screen mode, screen addresses and colours from before the start.
; TOS must own the VBL interrupt. It sets the Falcon colours there.
restore_screen:
	cmpi.b	#MACHINE_FALCON,machine_type
	beq.s	.falcon
	move.w	saved_resolution,-(sp)
	move.l	saved_physbase,-(sp)
	move.l	saved_logbase,-(sp)
	move.w	#5,-(sp)
	trap	#$e		; XBIOS Setscreen
	adda.l	#$c,sp
	movem.l	saved_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w
	cmpi.b	#MACHINE_TT,machine_type
	bne.s	.exit
	move.w	saved_extended_mode,-(sp)
	move.w	#$50,-(sp)
	trap	#$e		; XBIOS EsetShift
	addq.l	#4,sp
	move.w	#$54,d0		; XBIOS EsetPalette
	bra.w	tt_palette_call
.falcon:
	move.w	saved_extended_mode,-(sp)
	move.w	#FALCON_MODE,-(sp)
	move.l	saved_physbase,-(sp)
	move.l	saved_logbase,-(sp)
	move.w	#5,-(sp)
	trap	#$e		; XBIOS Setscreen
	lea	14(sp),sp
	move.w	#$5d,d0		; XBIOS VsetRGB
	bsr.w	falcon_palette_call
	move.w	#$25,-(sp)
	trap	#$e		; XBIOS Vsync, the colours are set now
	addq.l	#2,sp
	movem.l	saved_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w
.exit:
	rts

draw_all_values:			; $02d5a
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	txt_position_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_position,a0
	bsr.w	print_at
	moveq	#0,d0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_ORDER(a0),a0
	move.b	0(a0,d0.w),d0
	lea	txt_pattern_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_pattern,a0
	bsr.w	print_at
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_LENGTH(a0),d0
	lea	txt_length_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_length,a0
	bsr.w	print_at
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_RESTART(a0),d0
	lea	txt_restart_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_restart,a0
	bsr.w	print_at
	move.b	current_sound,d0
	lea	txt_sound_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_sound,a0
	bsr.w	print_at
	move.b	current_velocity,d0
	lea	txt_velocity_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_velocity,a0
	bsr.w	print_at
	move.b	current_sample,d0
	lea	txt_sample_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_sample,a0
	bsr.w	print_at
	move.b	current_step,d0
	lea	txt_step_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_step,a0
	bsr.w	print_at
	move.b	current_fx,d0
	lea	txt_fx_value,a0
	move.w	#0,d1
	bsr.w	to_hex
	lea	txt_fx,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_data_values,a1
	move.b	0(a1,d0.w),d0
	lea	txt_fx_data_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_fx_data,a0
	bsr.w	print_at
	moveq	#0,d0
	move.b	current_octave,d0
	lea	txt_octaves,a0
	mulu.w	#6,d0
	adda.w	d0,a0
	bsr.w	print_at
	rts

draw_position_and_pattern:			; $02edc
	sf	position_needs_redraw
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	txt_position_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_position,a0
	bsr.w	print_at
	moveq	#0,d0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_ORDER(a0),a0
	move.b	0(a0,d0.w),d0
	lea	txt_pattern_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_pattern,a0
	bsr.w	print_at
	rts

;======================================================================
; RECORD, PLAY AND STOP
;======================================================================

; Zone in zones_main_screen: (8,15)-(24,31)
btn_record:			; $02f40
	cmpi.w	#WIN_MAIN,active_window
	bne.w	main_loop
	bsr.w	hide_mouse
	lea	gfx_record_button,a0
	bchg	#0,record_on
	beq.s	.skip
	adda.l	#$10,a0
.skip:
	move.l	screen_address,a1
	adda.l	#$8c0,a1
	move.w	#$10,d0
.loop:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	movep.l	8(a0),d1
	movep.l	d1,8(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (41,15)-(57,31)
btn_play:			; $02fa2
	cmpi.w	#WIN_MAIN,active_window
	bne.w	main_loop
	lea	song_state,a0
	btst	#0,shift_state
	bne.s	.skip1
	btst	#1,shift_state
	bne.s	.skip1
	btst	#0,mouse_buttons
	bne.s	.skip1
	bra.s	.skip2
.skip1:
	move.b	#PLAY_PATTERN,play_mode
	bra.s	.skip3
.skip2:
	move.b	#PLAY_SONG_START,play_mode
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#0,ST_ROW(a0)
.skip3:
	bsr.w	hide_mouse
	bsr.w	clear_transport_icons
	move.l	screen_address,a0
	adda.l	#$8d0,a0
	eori.w	#$c0,0(a0)
	eori.w	#0,8(a0)
	eori.w	#$f0,$a0(a0)
	eori.w	#0,$a8(a0)
	eori.w	#$fc,$140(a0)
	eori.w	#0,$148(a0)
	eori.w	#$ff,$1e0(a0)
	eori.w	#0,$1e8(a0)
	eori.w	#$ff,$280(a0)
	eori.w	#$c000,$288(a0)
	eori.w	#$ff,$320(a0)
	eori.w	#$f000,$328(a0)
	eori.w	#$ff,$3c0(a0)
	eori.w	#$fc00,$3c8(a0)
	eori.w	#$ff,$460(a0)
	eori.w	#$ff00,$468(a0)
	eori.w	#$ff,$500(a0)
	eori.w	#$ffc0,$508(a0)
	eori.w	#$ff,$5a0(a0)
	eori.w	#$ff00,$5a8(a0)
	eori.w	#$ff,$640(a0)
	eori.w	#$fc00,$648(a0)
	eori.w	#$ff,$6e0(a0)
	eori.w	#$f000,$6e8(a0)
	eori.w	#$ff,$780(a0)
	eori.w	#$c000,$788(a0)
	eori.w	#$ff,$820(a0)
	eori.w	#0,$828(a0)
	eori.w	#$fc,$8c0(a0)
	eori.w	#0,$8c8(a0)
	eori.w	#$f0,$960(a0)
	eori.w	#0,$968(a0)
	eori.w	#$c0,$a00(a0)
	eori.w	#0,$a08(a0)
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.b	#2,transport_state
	bra.w	main_loop

; Zone in zones_main_screen: (136,15)-(153,31)
btn_stop:			; $030ea
	cmpi.b	#5,transport_state
	beq.w	silence_all_channels
	cmpi.w	#WIN_MAIN,active_window
	bne.w	main_loop
	bsr.s	stop_playback
	bra.w	main_loop

; STOP when already stopped: silence the three voices and the sample channel.
silence_all_channels:			; $03108
	jsr	player_entry_silence
	tst.b	machine_type
	beq.w	main_loop		; a plain ST has no DMA sound registers
	move.b	#0,DMASND_CONTROL.w
	bra.w	main_loop

stop_playback_unless_sound_editor:			; $03146
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.s	.exit
	tst.b	play_mode
	beq.s	stop_playback
.exit:
	rts

stop_playback:			; $0315a
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	hide_mouse
	bsr.w	clear_transport_icons
	move.l	screen_address,a0
	adda.l	#$900,a0
	moveq	#$10,d0
.loop:
	eori.w	#$1ff,(a0)
	eori.w	#$ff80,8(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.b	#5,transport_state
	rts

clear_transport_icons:			; $0319e
	move.l	screen_address,a0
	adda.l	#$640,a0
	moveq	#3,d1
.loop1:
	adda.l	#$10,a0
	move.l	a0,a1
	moveq	#$20,d0
.loop2:
	move.w	#0,(a1)
	move.w	#0,8(a1)
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop2
	dbra	d1,.loop1
	rts

;======================================================================
; EDITING OF NAMES
;======================================================================

; Zone in zones_main_screen: (73,90)-(137,94)
edit_filename:			; $031d0
	move.b	#1,text_edit_active
	bsr.w	hide_mouse
	move.b	#0,mouse_visible
	move.b	#1,edit_filename_mode
	move.b	#9,edit_cursor_column
	move.b	edit_cursor_column,edit_first_column
	move.b	#$5a,edit_cursor_line
	move.l	#txt_filename_chars,edit_char_ptr
	move.l	#txt_filename,edit_field_ptr
	move.b	#7,edit_max_index
	move.b	#0,edit_cursor_index
	bsr.w	backup_edit_text
	bsr.w	draw_text_cursor
	bra.w	main_loop

; Zone in zones_main_screen: (33,97)-(158,102)
edit_sound_name:			; $03236
	move.b	#1,text_edit_active
	bsr.w	hide_mouse
	move.b	#0,mouse_visible
	move.b	#4,edit_cursor_column
	move.b	edit_cursor_column,edit_first_column
	move.b	#$61,edit_cursor_line
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	move.l	a0,edit_field_ptr
	addq.l	#2,a0
	move.l	a0,edit_char_ptr
	move.b	#$e,edit_max_index
	move.b	#0,edit_cursor_index
	bsr.w	backup_edit_text
	bsr.w	draw_text_cursor
	bra.w	main_loop

; Zone in zones_main_screen: (33,104)-(158,109)
edit_sample_name:			; $032a2
	move.b	#1,text_edit_active
	bsr.w	hide_mouse
	move.b	#0,mouse_visible
	move.b	#4,edit_cursor_column
	move.b	edit_cursor_column,edit_first_column
	move.b	#$68,edit_cursor_line
	moveq	#0,d0
	move.b	current_sample,d0
	lea	sample_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	move.l	a0,edit_field_ptr
	addq.l	#2,a0
	move.l	a0,edit_char_ptr
	move.b	#$e,edit_max_index
	move.b	#0,edit_cursor_index
	bsr.w	backup_edit_text
	bsr.w	draw_text_cursor
	bra.w	main_loop

; Zone in zones_sound_editor: (190,0)-(319,9)
sed_edit_sound_name:			; $0330e
	move.b	#1,text_edit_active
	bsr.w	hide_mouse
	move.b	#0,mouse_visible
	move.b	#$40,edit_cursor_column
	move.b	edit_cursor_column,edit_first_column
	move.b	#2,edit_cursor_line
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	move.l	a0,edit_field_ptr
	addq.l	#2,a0
	move.l	a0,edit_char_ptr
	move.b	#$e,edit_max_index
	move.b	#0,edit_cursor_index
	bsr.w	backup_edit_text
	bsr.w	draw_text_cursor
	bra.w	main_loop

finish_text_edit:			; $0337a
	move.b	#0,text_edit_active
	move.b	#0,edit_filename_mode
	bsr.w	erase_text_cursor
	bsr.w	save_mouse_background
	move.b	#1,mouse_visible
	lea	txt_filename_chars,a0
	lea	file_name,a1
	moveq	#7,d0
.loop:
	cmpi.b	#$20,(a0)
	beq.s	.skip
	move.b	(a0)+,(a1)+
	dbra	d0,.loop
.skip:
	move.b	#$2e,(a1)+
	move.b	#$54,(a1)+
	move.b	#$55,(a1)+
	move.b	#$4e,(a1)+
	move.b	#0,(a1)+
	bra.w	main_loop

backup_edit_text:			; $033cc
	move.l	edit_char_ptr,a0
	lea	edit_undo_buffer,a1
	moveq	#0,d0
	move.b	edit_max_index,d0
.loop:
	move.b	(a0)+,(a1)+
	dbra	d0,.loop
	rts

;======================================================================
; EDITOR VARIABLES
;======================================================================

text_cursor_addr:			; $033e8
	dc.l	0

edit_char_ptr:			; $033ec
	dc.l	0

edit_field_ptr:			; $033f0
	dc.w	$0000,$0000
	dc.b	$00

transport_state:			; $033f5
	dc.b	$00,$00

value_click_delay:			; $033f7
	dc.b	0

mouse_repeat_timer:			; $033f8
	dc.w	0

key_repeat_timer:			; $033fa
	dc.w	$0000
	dc.b	$00

current_sound:			; $033fd
	dc.b	0

previous_sound:			; $033fe
	dc.w	$100

current_sound_copy:			; $03400
	dc.b	0

current_pitch_env:			; $03401
	dc.b	1

previous_pitch_env:			; $03402
	dc.b	0

current_velocity:			; $03403
	dc.b	0

current_sample:			; $03404
	dc.b	0

current_step:			; $03405
	dc.b	0

current_fx:			; $03406
	dc.b	0

fx_data_values:			; $03407
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

current_octave:			; $03417
	dc.b	0

monitor_on:			; $03418
	dc.b	0

unused_invert_flag:			; $03419
	dc.b	$00,$00

values_on:			; $0341b
	dc.b	0

play_mode:			; $0341c
	dc.b	0

save_enabled:			; $0341d
	dc.b	0

quit_window_open:			; $0341e
	dc.b	0

window_open:			; $0341f
	dc.b	0

disk_busy:			; $03420
	dc.b	0

text_edit_active:			; $03421
	dc.b	0

edit_max_index:			; $03422
	dc.b	0

edit_cursor_index:			; $03423
	dc.b	0

edit_filename_mode:			; $03424
	dc.b	0

mouse_visible:			; $03425
	dc.b	1

record_on:			; $03426
	dc.b	0

saved_record_on:			; $03427
	dc.b	$00,$00,$00

;======================================================================
; HELP, GREETINGS AND TOGGLE BUTTONS
;======================================================================

; Zone in zones_main_screen: (96,76)-(127,86)
btn_help:			; $0342a
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.b	#1,window_open
	move.l	#0,d0
	move.l	#6,d1
	move.l	#$13,d2
	move.l	#$15,d3
	move.l	#1,d4
	lea	txt_about_page_1,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	active_window,previous_window
	move.w	#WIN_HELP,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

help_page:			; $03494
	dc.w	0

; Zone in zones_help: (136,174)-(168,184)
next_help_page:			; $03496
	bsr.w	hide_mouse
	lea	help_page_table,a0
	move.w	help_page,d0
	add.w	d0,d0
	add.w	d0,d0
	move.l	0(a0,d0.w),a0
	cmpa.l	#$ffffffff,a0
	beq.s	.skip
	move.l	a0,a1
	move.b	#1,window_redraw_only
	bsr.w	reprint_window_text
	move.b	#0,window_redraw_only
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.w	#WIN_HELP,active_window
	addq.w	#1,help_page
	bra.w	main_loop
.skip:
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.w	#0,help_page
	bra.w	close_window

unused_show_not_implemented:			; $034fa
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.b	#1,window_open
	move.l	#0,d0
	move.l	#$c,d1
	move.l	#$13,d2
	move.l	#$15,d3
	move.l	#1,d4
	lea	txt_not_implemented,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	#WIN_NOT_IMPLEMENTED,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (10,0)-(215,9)
btn_greetings:			; $0355a
	tst.b	window_open
	bne.w	main_loop
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	stop_playback_unless_sound_editor
	bsr.w	hide_mouse
	move.b	#1,window_open
	move.l	#0,d0
	move.l	#6,d1
	move.l	#$13,d2
	move.l	#$15,d3
	move.l	#1,d4
	lea	txt_greetings,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	#WIN_GREETINGS,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_greetings: (136,174)-(168,184)
show_muzak_greetings:			; $035ba
	bsr.w	hide_mouse
	bsr.w	restore_window_background
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	move.b	#PLAY_STOPPED,play_mode
	bsr.w	hide_mouse
	move.b	#1,window_open
	move.l	#0,d0
	move.l	#$2e,d1
	move.l	#$13,d2
	move.l	#$c,d3
	move.l	#1,d4
	lea	txt_muzak_greetings,a0
	move.l	a0,a1
	bsr.w	open_window_with_text
	move.w	#WIN_MUZAK_GREETINGS,active_window
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

unused_jump_1:			; $0361c
	bra.w	show_buy_message

unused_jump_2:			; $03620
	bra.w	show_buy_message

unused_jump_3:			; $03624
	bra.w	show_buy_message

unused_jump_4:			; $03628
	bra.w	show_buy_message

unused_invert_panel:			; $0362c
	bsr.w	hide_mouse
	bchg	#0,unused_invert_flag
	move.l	screen_address,a0
	adda.l	#$36b0,a0
	moveq	#$15,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ff00,$18(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (96,54)-(159,64)
btn_preferences:			; $03672
	bsr.w	hide_mouse
	move.l	screen_address,a0
	adda.l	#$21f0,a0
	moveq	#$a,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ffff,$18(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (160,53)-(215,64)
btn_values:			; $036b0
	bsr.w	hide_mouse
	bchg	#0,values_on
	move.l	screen_address,a0
	adda.l	#$2210,a0
	moveq	#$a,d0
.loop1:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ff00,$18(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop1
	tst.b	values_on
	bne.w	.skip
	move.l	screen_address,a0
	adda.l	#$4c6c,a0
	moveq	#5,d0
.loop2:
	move.w	#0,0(a0)
	move.w	#0,8(a0)
	move.w	#0,$10(a0)
	move.b	#0,$18(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop2
	move.l	screen_address,a0
	adda.l	#$4c94,a0
	moveq	#5,d0
.loop3:
	move.w	#0,0(a0)
	move.w	#0,8(a0)
	move.w	#0,$10(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop3
	move.l	screen_address,a0
	adda.l	#$4cbc,a0
	moveq	#5,d0
.loop4:
	move.w	#0,0(a0)
	move.w	#0,8(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop4
	move.l	screen_address,a0
	adda.l	#$4c54,a0
	moveq	#5,d0
.loop5:
	move.w	#0,0(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop5
.skip:
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

unused_invert_button:			; $0379c
	bsr.w	hide_mouse
	move.l	screen_address,a0
	adda.l	#$28c0,a0
	moveq	#$a,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (96,43)-(159,53)
btn_monitor:			; $037ce
	bsr.w	hide_mouse
	move.l	screen_address,a0
	adda.l	#$1b10,a0
	moveq	#$a,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ffff,$18(a0)
	adda.l	#SCREEN_LINE,a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bchg	#0,monitor_on
	bra.w	main_loop

;======================================================================
; LOAD AND SAVE
;======================================================================

; Zone in zones_main_screen: (160,10)-(176,42)
btn_load:			; $03814
	bsr.w	hide_mouse
	move.b	#1,disk_busy
	move.b	border_on,saved_border_on
	move.b	#0,border_on
	move.l	#1,mediach_result
	lea	txt_select_load,a0
	bsr.w	file_selector
	tst.w	aes_int_out+2
	beq.w	load_done
	move.b	#1,mediach_result
	bsr.w	file_open
	tst.l	d0
	bmi.w	show_disk_error
	move.l	#4,d0
	lea	load_buffer,a0
	bsr.w	file_read
	tst.l	d0
	bmi.w	close_and_show_error
	cmpi.l	#$456c6f66,load_buffer	; "Elof" = .TUN file
	beq.s	.skip1
	move.l	#$ffffffb0,d0
	bra.w	close_and_show_error
.skip1:
	move.l	#TUNE_FILE_SIZE-4,d0
	lea	load_buffer+4,a0
	bsr.w	file_read
	tst.l	d0
	bmi.w	close_and_show_error
	cmpi.l	#TUNE_FILE_SIZE-4,d0
	bne.w	load_too_short
	bsr.w	file_close
	tst.l	d0
	bmi.w	show_disk_error
	lea	load_buffer,a0		; all of it was read: now replace the tune
	lea	song_data,a1
	move.w	#TUNE_FILE_SIZE/4-1,d0
.copy:
	move.l	(a0)+,(a1)+
	dbra	d0,.copy
	move.b	#0,disk_busy
.repeat:
	tst.b	vbl_flag
	nop
	beq.s	.repeat
	bsr.w	hide_mouse
	lea	file_name,a0
	lea	txt_filename_chars,a1
	moveq	#7,d0
.loop1:
	cmpi.b	#$2e,(a0)
	beq.s	.loop2
	move.b	(a0)+,(a1)+
	dbra	d0,.loop1
	bra.s	.skip2
.loop2:
	move.b	#$20,(a1)+
	dbra	d0,.loop2
.skip2:
	lea	txt_filename,a0
	bsr.w	print_at
	bsr.w	draw_all_values
	bsr.w	save_mouse_background
	bsr.w	draw_mouse

load_done:			; $03908
	move.b	#0,disk_busy
	bsr.w	draw_pattern
	move.b	saved_border_on,border_on
	move.b	#0,vbl_flag
	bra.w	main_loop

; Fread gives fewer bytes than asked for, and no error, when the file ends too early.
load_too_short:
	move.l	#ERR_READ_FAULT,d0

; An error while a file is open: close it, or its handle is lost. In: d0 = negative error code
close_and_show_error:
	move.l	d0,-(sp)
	bsr.w	file_close
	move.l	(sp)+,d0
	bra.w	show_disk_error

; The cheat sequence was typed: allow saving. See cheat_key_sequence.
cheat_enable_save:			; $0392a
	move.b	#1,save_enabled
	bra.w	flash_screen

; Zone in zones_save_note: (137,109)-(168,118)
save_tune:			; $03936
	tst.b	save_enabled
	beq.w	show_buy_message
	bsr.w	close_window_sub
	bsr.w	hide_mouse
	move.b	#1,disk_busy
	move.b	border_on,saved_border_on
	move.b	#0,border_on
	move.l	#1,mediach_result
	lea	txt_select_save,a0
	bsr.w	file_selector
	tst.w	aes_int_out+2
	beq.w	save_done
	bsr.w	check_disk_space
	tst.l	d0
	bmi.w	show_disk_error
	bsr.w	file_create
	tst.l	d0
	bmi.w	show_disk_error
	move.l	#TUNE_FILE_SIZE,d0
	lea	song_data,a0
	bsr.w	file_write
	tst.l	d0
	bmi.w	close_and_show_error
	cmpi.l	#TUNE_FILE_SIZE,d0
	bne.w	save_disk_full
	bsr.w	file_close
	tst.l	d0
	bmi.w	show_disk_error
	move.b	#0,disk_busy
.repeat:
	tst.b	vbl_flag
	nop
	beq.s	.repeat
	bsr.w	hide_mouse
	lea	file_name,a0
	lea	txt_filename_chars,a1
	moveq	#7,d0
.loop1:
	cmpi.b	#$2e,(a0)
	beq.s	.loop2
	move.b	(a0)+,(a1)+
	dbra	d0,.loop1
	bra.s	.skip
.loop2:
	move.b	#$20,(a1)+
	dbra	d0,.loop2
.skip:
	lea	txt_filename,a0
	bsr.w	print_at
	bsr.w	save_mouse_background
	bsr.w	draw_mouse

save_done:			; $039f6
	move.b	#0,disk_busy
	move.b	saved_border_on,border_on
	move.b	#0,vbl_flag
	bra.w	main_loop

; Fwrite gives fewer bytes than asked for, and no error, when the disk is full.
save_disk_full:
	move.l	#ERR_DISK_FULL,d0
	bra.w	close_and_show_error

; Check that the tune fits before file_create empties the old file. An old file with the
; same name gives its clusters back, so they count as free.
; Out: d0 = 0 if it fits, else a negative error number. Changes d0-d5/a0-a2.
check_disk_space:
	moveq	#0,d3		; size of the old file
	bsr.w	file_open
	tst.l	d0
	bpl.s	.old_file
	cmpi.l	#ERR_FILE_NOT_FOUND,d0
	beq.s	.count
	rts
.old_file:
	bsr.w	get_file_size
	move.l	d0,d3
	bsr.w	file_close
	cmpi.l	#TUNE_FILE_SIZE,d3
	bge.s	.fits		; at least as big: no need for Dfree, which can be slow
	tst.l	d3
	bpl.s	.count
	moveq	#0,d3
.count:
	bsr.w	get_disk_free
	tst.l	d0
	bmi.s	.exit
	move.w	disk_free_buffer+10,d1	; bytes per sector
	mulu	disk_free_buffer+14,d1	; sectors per cluster
	beq.s	.fits		; no usable answer: let the check after the write decide
	move.l	#TUNE_FILE_SIZE,d4
	moveq	#0,d5		; clusters needed
.loop1:
	addq.l	#1,d5
	sub.l	d1,d4
	bgt.s	.loop1
.loop2:
	tst.l	d3
	ble.s	.compare
	subq.l	#1,d5
	sub.l	d1,d3
	bra.s	.loop2
.compare:
	move.l	#ERR_DISK_FULL,d0
	cmp.l	disk_free_buffer,d5
	bhi.s	.exit
.fits:
	moveq	#0,d0
.exit:
	rts

unused_path_buffer:			; $03a14
	dc.w	$413a
	dc.b	$5c
	dcb.b	201,0

;======================================================================
; GEMDOS FILE ROUTINES AND FILE SELECTOR
;======================================================================

file_create:			; $03ae0
	move.w	#0,-(sp)
	move.l	#file_name,-(sp)
	move.w	#$3c,-(sp)
	trap	#1		; GEMDOS Fcreate
	addq.l	#8,sp
	move.w	d0,file_handle
	rts

file_open:			; $03afa
	move.w	#0,-(sp)
	move.l	#file_name,-(sp)
	move.w	#$3d,-(sp)
	trap	#1		; GEMDOS Fopen
	addq.l	#8,sp
	move.w	d0,file_handle
	rts

file_close:			; $03b14
	move.w	file_handle,-(sp)
	move.w	#$3e,-(sp)
	trap	#1		; GEMDOS Fclose
	addq.l	#4,sp
	rts

file_read:			; $03b24
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	file_handle,-(sp)
	move.w	#$3f,-(sp)
	trap	#1		; GEMDOS Fread
	adda.l	#$c,sp
	rts

file_write:			; $03b3c
	move.l	a0,-(sp)
	move.l	d0,-(sp)
	move.w	file_handle,-(sp)
	move.w	#$40,-(sp)
	trap	#1		; GEMDOS Fwrite
	adda.l	#$c,sp
	rts

; Out: d0 = size of the open file, or a negative error number
get_file_size:
	move.w	#2,-(sp)	; from the end
	move.w	file_handle,-(sp)
	move.l	#0,-(sp)
	move.w	#$42,-(sp)
	trap	#1		; GEMDOS Fseek
	adda.l	#$a,sp
	rts

get_current_path:			; $03b54
	move.w	#0,-(sp)
	move.l	#file_path,-(sp)
	move.w	#$47,-(sp)
	trap	#1		; GEMDOS Dgetpath
	addq.l	#8,sp
	rts

set_current_path:			; $03b68
	move.l	a0,-(sp)
	move.w	#$3b,-(sp)
	trap	#1		; GEMDOS Dsetpath
	addq.l	#6,sp
	rts

get_current_drive:			; $03b74
	move.w	#$19,-(sp)
	trap	#1		; GEMDOS Dgetdrv
	addq.l	#2,sp
	move.b	d0,current_drive
	rts

set_current_drive:			; $03b84
	move.w	current_drive,-(sp)
	move.w	#$e,-(sp)
	trap	#1		; GEMDOS Dsetdrv
	addq.l	#4,sp
	rts

unused_get_drive_map:			; $03b94
	move.w	#$a,-(sp)
	trap	#$d		; BIOS Drvmap
	addq.l	#2,sp
	move.l	d0,drive_map
	rts

unused_set_dta:			; $03ba4
	move.l	#dta_buffer,-(sp)
	move.w	#$1a,-(sp)
	trap	#1		; GEMDOS Fsetdta
	addq.l	#6,sp
	rts

; Free space on the current drive, which the file selector has set to the chosen one.
get_disk_free:			; $03bb4
	move.w	#0,-(sp)
	move.l	#disk_free_buffer,-(sp)
	move.w	#$36,-(sp)
	trap	#1		; GEMDOS Dfree
	addq.l	#8,sp
	rts

file_handle:			; $03bc8
	dc.w	0

drive_map:			; $03bca
	dc.l	0

; Free clusters, total clusters, bytes per sector, sectors per cluster.
; Was at an odd address, $03ccf, where Dfree would crash a 68000.
disk_free_buffer:
	dc.l	0,0,0,0

current_drive:			; $03bce
	dcb.b	257,0

dta_buffer:			; $03cdf
	dcb.b	44,0

txt_default_filename:			; $03d0b
	dc.b	"TUNE_001.TUN",0

; Show the GEM file selector (fsel_input, or fsel_exinput from TOS 1.04).
file_selector:			; $03d18
	move.l	a0,file_selector_title_ptr
	bsr.w	restore_system_state
	move.l	#$8080000,PSG_SELECT.w
	move.l	#$9090000,PSG_SELECT.w
	move.l	#$a0a0000,PSG_SELECT.w
	move.b	#0,mouse_buttons
	move.l	screen_address,a0
	lea	screen_backup_buffer,a1
	move.w	#$1f3f,d0
.loop1:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop1
	bsr.w	restore_screen
	dc.w	$a009		; Line-A: show mouse
	bsr.w	get_current_path
	lea	file_path,a0
.repeat2:
	tst.b	(a0)+
	bne.s	.repeat2
	subq.l	#1,a0
	move.b	#$5c,(a0)+
	move.b	#$2a,(a0)+
	move.b	#$2e,(a0)+
	move.b	#$54,(a0)+
	move.b	#$55,(a0)+
	move.b	#$4e,(a0)+
	move.b	#0,(a0)+
	move.l	sysbase.w,a0
	cmpi.w	#$104,2(a0)
	bge.s	.skip2
	move.w	#$5a,aes_control
	move.w	#0,aes_control+2
	move.w	#2,aes_control+4
	move.w	#2,aes_control+6
	move.w	#0,aes_control+8
	move.l	#file_path,aes_addr_in
	move.l	#file_name,aes_addr_in+4
	bsr.w	call_aes
	bra.s	.skip3
.skip2:
	move.w	#$5b,aes_control
	move.w	#0,aes_control+2
	move.w	#2,aes_control+4
	move.w	#3,aes_control+6
	move.w	#0,aes_control+8
	move.l	#file_path,aes_addr_in
	move.l	#file_name,aes_addr_in+4
	move.l	file_selector_title_ptr,aes_addr_in+8
	bsr.w	call_aes
.skip3:
	lea	file_path,a0
.repeat3:
	tst.b	(a0)+
	bne.s	.repeat3
.repeat4:
	cmpi.b	#$5c,-(a0)
	bne.s	.repeat4
	move.b	#0,1(a0)
	lea	file_path,a0
	cmpi.b	#$3a,1(a0)
	bne.s	.skip4
	moveq	#0,d0
	move.b	(a0),d0
	sub.b	#$41,d0
	move.w	d0,current_drive
	bsr.w	set_current_drive
	lea	file_path+2,a0
	bsr.w	set_current_path
	tst.w	d0
	bpl.s	.skip5
	move.w	#$ffff,PALETTE_0.w
	bra.s	.skip5
.skip4:
	bsr.w	set_current_path
	tst.w	d0
	bpl.s	.skip5
	move.w	#$ffff,PALETTE_0.w
.skip5:
	dc.w	$a00a		; Line-A: hide mouse
	bsr.w	wait_keys_released
	bset	#7,key_scancode	; TOS got the release of the key that opened the selector
	move.w	#0,-(sp)
	move.l	screen_address,-(sp)
	move.l	screen_address,-(sp)
	move.w	#5,-(sp)
	trap	#$e		; XBIOS Setscreen
	adda.l	#$c,sp
	move.w	sr,-(sp)
	move.w	#$2700,sr
	movem.l	main_screen_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w
	lea	screen_backup_buffer,a0
	move.l	screen_address,a1
	move.w	#$1f3f,d0
.loop2:
	move.l	(a0)+,(a1)+
	dbra	d0,.loop2
	lea	gfx_lower_border,a0
	move.l	screen_address,a1
	adda.l	#$7d00,a1
	move.w	#$3b,d0
.loop3:
	move.l	#0,(a1)+
	move.l	#0,(a1)+
	dbra	d0,.loop3
	move.w	#$1cb,d0
.loop4:
	move.l	(a0)+,(a1)+
	move.l	(a0)+,(a1)+
	dbra	d0,.loop4
	move.w	#$12b,d0
.loop5:
	move.l	#0,(a1)+
	move.l	#0,(a1)+
	dbra	d0,.loop5
.repeat5:
	btst	#0,IKBD_CONTROL.w
	beq.s	.skip6
	move.b	IKBD_DATA.w,d0
	bra.s	.repeat5
.skip6:
	move.w	(sp)+,sr
	bsr.w	install_interrupts
	rts

call_aes:			; $03f5e
	move.l	#aes_parameter_block,d1
	move.w	#$c8,d0
	trap	#2		; AES
	rts

aes_parameter_block:			; $03f6c
	dc.l	aes_control
	dc.l	aes_global
	dc.l	aes_int_in
	dc.l	aes_int_out
	dc.l	aes_addr_in
	dc.l	aes_addr_out

aes_global:			; $03f84
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000

aes_control:			; $03fa2
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000

aes_int_in:			; $03fba
	dcb.b	60,0

aes_int_out:			; $03ff6
	dcb.b	90,0

aes_addr_in:			; $04050
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

aes_addr_out:			; $04060
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000

file_selector_title_ptr:			; $04072
	dc.l	0

file_path:			; $04076
	dcb.b	256,0

file_name:			; $04176
	dc.b	"TUNE_001.TUN",0

txt_select_load:			; $04183
	dc.b	"Select .TUN file to LOAD...",0

txt_select_save:			; $0419f
	dc.b	"Select .TUN file to SAVE...",0,0

;======================================================================
; VALUE BUTTONS (UP/DOWN) ON THE MAIN SCREEN
;======================================================================

; Zone in zones_main_screen: (299,11)-(309,21)
btn_position_up:			; $041bc
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	addq.b	#1,ST_POSITION(a0)
	move.b	ST_LENGTH(a0),d0
	cmp.b	ST_POSITION(a0),d0
	bgt.s	.skip
	subq.b	#1,ST_POSITION(a0)
.skip:
	move.b	#5,value_click_delay
	bsr.w	redraw_pattern_if_stopped
	bra.w	show_position

; Zone in zones_main_screen: (310,11)-(320,21)
btn_position_down:			; $041e8
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	subq.b	#1,(a0)
	bpl.s	.skip
	move.b	#0,ST_POSITION(a0)
.skip:
	move.b	#5,value_click_delay
	bsr.w	redraw_pattern_if_stopped

show_position:			; $04208
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	txt_position_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_position,a0
	bsr.w	print_at_hiding_mouse
	bra.s	show_pattern_number

unused_jump_main_1:			; $04230
	bra.w	main_loop

; Zone in zones_main_screen: (299,22)-(309,32)
btn_pattern_up:			; $04234
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	lea	song_data,a1
	adda.l	SONG_ORDER(a1),a1
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	adda.l	d0,a1
	addq.b	#1,(a1)
	cmpi.b	#$a,(a1)
	bls.s	.skip
	move.b	#$a,(a1)
.skip:
	move.b	#5,value_click_delay
	bsr.w	redraw_pattern_if_stopped
	bra.w	show_pattern_number

; Zone in zones_main_screen: (310,22)-(320,32)
btn_pattern_down:			; $0426c
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	lea	song_data,a1
	adda.l	SONG_ORDER(a1),a1
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	adda.l	d0,a1
	subq.b	#1,(a1)
	bpl.s	.skip
	move.b	#0,(a1)
.skip:
	move.b	#5,value_click_delay
	bsr.w	redraw_pattern_if_stopped

show_pattern_number:			; $0429c
	moveq	#0,d0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_ORDER(a0),a0
	move.b	0(a0,d0.w),d0
	lea	txt_pattern_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_pattern,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (299,33)-(309,43)
btn_length_up:			; $042d6
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	addq.b	#1,ST_LENGTH(a0)
	move.b	#5,value_click_delay
	bra.w	show_length

; Zone in zones_main_screen: (310,33)-(320,43)
btn_length_down:			; $042f0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	subq.b	#1,ST_LENGTH(a0)
	cmpi.b	#1,ST_LENGTH(a0)
	bge.s	.skip1
	move.b	#1,ST_LENGTH(a0)
	bra.s	.skip2
.skip1:
	move.b	2(a0),d0
	cmp.b	1(a0),d0
	bne.s	.skip2
	subq.b	#1,2(a0)
.skip2:
	move.b	#5,value_click_delay

show_length:			; $04324
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_LENGTH(a0),d0
	lea	txt_length_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_length,a0
	bsr.w	print_at_hiding_mouse
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_LENGTH(a0),d0
	cmp.b	ST_POSITION(a0),d0
	bgt.w	main_loop
	subq.b	#1,ST_POSITION(a0)
	bra.w	show_position

unused_jump_main_2:			; $04368
	bra.w	main_loop

; Zone in zones_main_screen: (299,44)-(309,54)
btn_restart_up:			; $0436c
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	addq.b	#1,ST_RESTART(a0)
	move.b	ST_LENGTH(a0),d0
	cmp.b	ST_RESTART(a0),d0
	bgt.s	.skip
	subq.b	#1,ST_RESTART(a0)
.skip:
	move.b	#5,value_click_delay
	bra.w	show_restart

; Zone in zones_main_screen: (310,44)-(320,54)
btn_restart_down:			; $04394
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	subq.b	#1,ST_RESTART(a0)
	bpl.s	.skip
	move.b	#0,ST_RESTART(a0)
.skip:
	move.b	#5,value_click_delay

show_restart:			; $043b2
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_RESTART(a0),d0
	lea	txt_restart_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_restart,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (299,55)-(309,65)
btn_sound_up:			; $043dc
	addq.b	#1,current_sound
	cmpi.b	#$20,current_sound
	ble.s	.skip
	move.b	#$20,current_sound
.skip:
	move.b	#5,value_click_delay
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at
	bra.w	show_sound_number

; Zone in zones_main_screen: (310,55)-(320,65)
btn_sound_down:			; $04418
	subq.b	#1,current_sound
	cmpi.b	#1,current_sound
	bge.s	.skip
	move.b	#1,current_sound
.skip:
	move.b	#5,value_click_delay
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at

show_sound_number:			; $04450
	move.b	current_sound,d0
	lea	txt_sound_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_sound,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (299,66)-(309,76)
btn_velocity_up:			; $04472
	addq.b	#1,current_velocity
	cmpi.b	#$f,current_velocity
	ble.s	.skip
	move.b	#$f,current_velocity
.skip:
	move.b	#5,value_click_delay
	bra.w	show_velocity

; Zone in zones_main_screen: (310,66)-(320,76)
btn_velocity_down:			; $04496
	subq.b	#1,current_velocity
	bpl.s	.skip
	move.b	#0,current_velocity
.skip:
	move.b	#5,value_click_delay

show_velocity:			; $044ae
	move.b	current_velocity,d0
	lea	txt_velocity_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_velocity,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (299,77)-(309,87)
btn_sample_up:			; $044d0
	addq.b	#1,current_sample
	cmpi.b	#$c,current_sample
	ble.s	.skip
	move.b	#$c,current_sample
.skip:
	move.b	#5,value_click_delay
	bra.w	show_sample

; Zone in zones_main_screen: (310,77)-(320,87)
btn_sample_down:			; $044f4
	subq.b	#1,current_sample
	cmpi.b	#1,current_sample
	bge.s	.skip
	move.b	#1,current_sample
.skip:
	move.b	#5,value_click_delay

show_sample:			; $04514
	move.b	current_sample,d0
	lea	txt_sample_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_sample,a0
	bsr.w	print_at_hiding_mouse
	moveq	#0,d0
	move.b	current_sample,d0
	lea	sample_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (299,88)-(309,98)
btn_step_up:			; $0454e
	addq.b	#1,current_step
	cmpi.b	#$3f,current_step
	ble.s	.skip
	move.b	#$3f,current_step
.skip:
	move.b	#5,value_click_delay
	bra.w	show_step

; Zone in zones_main_screen: (310,88)-(320,98)
btn_step_down:			; $04572
	subq.b	#1,current_step
	cmpi.b	#0,current_step
	bge.s	.skip
	move.b	#0,current_step
.skip:
	move.b	#5,value_click_delay

show_step:			; $04592
	move.b	current_step,d0
	lea	txt_step_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_step,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (211,110)-(221,120)
btn_fx_up:			; $045b4
	addq.b	#1,current_fx
	cmpi.b	#$f,current_fx
	ble.s	.skip1
	move.b	#0,current_fx
.skip1:
	cmpi.b	#4,current_fx
	beq.s	.skip2
	cmpi.b	#0,current_fx
	bne.s	.skip3
.skip2:
	lea	gfx_data_arrows_two_digits,a0
	move.l	screen_address,a1
	adda.l	#$44b0,a1
	bra.s	.skip4
.skip3:
	lea	gfx_data_arrows_normal,a0
	move.l	screen_address,a1
	adda.l	#$44b0,a1
.skip4:
	moveq	#$a,d0
.loop:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	move.l	8(a0),8(a1)
	move.l	$c(a0),$c(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop
	move.b	#5,value_click_delay
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at
	bra.w	show_fx_number

; Zone in zones_main_screen: (222,110)-(232,120)
btn_fx_down:			; $04650
	subq.b	#1,current_fx
	bpl.s	.skip1
	move.b	#$f,current_fx
.skip1:
	cmpi.b	#4,current_fx
	beq.s	.skip2
	cmpi.b	#0,current_fx
	bne.s	.skip3
.skip2:
	lea	gfx_data_arrows_two_digits,a0
	move.l	screen_address,a1
	adda.l	#$44b0,a1
	bra.s	.skip4
.skip3:
	lea	gfx_data_arrows_normal,a0
	move.l	screen_address,a1
	adda.l	#$44b0,a1
.skip4:
	moveq	#$a,d0
.loop:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	move.l	8(a0),8(a1)
	move.l	$c(a0),$c(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop
	move.b	#5,value_click_delay
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at

show_fx_number:			; $046e0
	move.b	current_fx,d0
	lea	txt_fx_value,a0
	move.w	#0,d1
	bsr.w	to_hex
	lea	txt_fx,a0
	bsr.w	print_at_hiding_mouse
	bra.w	show_fx_data

; Zone in zones_main_screen: (299,110)-(309,120)
btn_fx_data_up:			; $04702
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_data_values,a1
	adda.w	d0,a1
	cmpi.b	#4,current_fx
	beq.s	.skip1
	cmpi.b	#0,current_fx
	bne.s	.skip4
.skip1:
	btst	#1,mouse_buttons
	bne.w	.skip2
	subi.b	#$10,(a1)
	bra.s	.skip3
.skip2:
	addi.b	#$10,(a1)
.skip3:
	move.b	#5,value_click_delay
	bra.w	show_fx_data
.skip4:
	addq.b	#1,(a1)
	move.b	#5,value_click_delay
	bra.w	show_fx_data

; Zone in zones_main_screen: (310,110)-(320,120)
btn_fx_data_down:			; $04756
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_data_values,a1
	adda.w	d0,a1
	cmpi.b	#4,current_fx
	beq.s	.skip1
	cmpi.b	#0,current_fx
	bne.s	.skip4
.skip1:
	btst	#1,mouse_buttons
	bne.w	.skip2
	subq.b	#1,(a1)
	bra.s	.skip3
.skip2:
	addq.b	#1,(a1)
.skip3:
	move.b	#5,value_click_delay
	bra.w	show_fx_data
.skip4:
	subq.b	#1,(a1)
	move.b	#5,value_click_delay

show_fx_data:			; $047a2
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_data_values,a1
	move.b	0(a1,d0.w),d0
	lea	txt_fx_data_value,a0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_fx_data,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

; Zone in zones_main_screen: (310,99)-(320,109)
btn_octave_up:			; $047d0
	addq.b	#1,current_octave
	cmpi.b	#5,current_octave
	ble.s	.skip
	move.b	#5,current_octave
.skip:
	moveq	#0,d0
	move.b	current_octave,d0
	mulu.w	#$c,d0
	move.b	d0,octave_note_offset
	move.b	#5,value_click_delay
	bra.w	show_octave

; Zone in zones_main_screen: (299,99)-(309,109)
btn_octave_down:			; $04806
	subq.b	#1,current_octave
	bpl.s	.skip
	move.b	#0,current_octave
.skip:
	moveq	#0,d0
	move.b	current_octave,d0
	mulu.w	#$c,d0
	move.b	d0,octave_note_offset
	move.b	#5,value_click_delay

show_octave:			; $04830
	moveq	#0,d0
	move.b	current_octave,d0
	lea	txt_octaves,a0
	mulu.w	#6,d0
	adda.w	d0,a0
	bsr.w	print_at_hiding_mouse
	bra.w	main_loop

;======================================================================
; CLICK ON A VALUE NAME = RESET IT
;======================================================================

; Zone in zones_main_screen: (216,10)-(277,20)
btn_reset_position:			; $0484c
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#0,ST_POSITION(a0)
	bsr.w	redraw_pattern_if_stopped
	bra.w	show_position

; Zone in zones_main_screen: (216,21)-(277,31)
btn_reset_pattern:			; $04864
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	lea	song_data,a1
	adda.l	SONG_ORDER(a1),a1
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	adda.l	d0,a1
	move.b	#0,(a1)
	bsr.w	redraw_pattern_if_stopped
	bra.w	show_pattern_number

; Zone in zones_main_screen: (216,32)-(277,42)
btn_reset_length:			; $0488c
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#1,ST_LENGTH(a0)
	bra.w	show_length

; Zone in zones_main_screen: (216,43)-(277,53)
btn_reset_restart:			; $048a0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#0,ST_RESTART(a0)
	bra.w	show_restart

; Zone in zones_main_screen: (216,54)-(277,64)
btn_reset_sound:			; $048b4
	move.b	#1,current_sound
	moveq	#0,d0
	move.b	current_sound,d0
	lea	sound_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at
	bra.w	show_sound_number

; Zone in zones_main_screen: (216,65)-(277,75)
btn_reset_velocity:			; $048d8
	move.b	#$e,current_velocity
	bra.w	show_velocity

; Zone in zones_main_screen: (216,76)-(277,86)
btn_reset_sample:			; $048e4
	move.b	#1,current_sample
	bra.w	show_sample

; Zone in zones_main_screen: (216,87)-(277,97)
btn_reset_step:			; $048f0
	move.b	#1,current_step
	bra.w	show_step

; Zone in zones_main_screen: (216,98)-(277,108)
btn_reset_octave:			; $048fc
	move.b	#2,current_octave
	move.b	#$18,octave_note_offset
	bra.w	show_octave

; Zone in zones_main_screen: (216,109)-(277,119)
btn_reset_fx_data:			; $04910
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_data_values,a1
	move.b	#0,0(a1,d0.w)
	bra.w	show_fx_data

; Zone in zones_main_screen: (160,109)-(277,119)
btn_reset_fx:			; $04928
	move.b	#0,current_fx
	moveq	#0,d0
	move.b	current_fx,d0
	lea	fx_names,a0
	mulu.w	#NAME_SIZE,d0
	adda.l	d0,a0
	bsr.w	print_at
	lea	gfx_data_arrows_two_digits,a0
	move.l	screen_address,a1
	adda.l	#$44b0,a1
	moveq	#$a,d0
.loop:
	move.l	(a0),(a1)
	move.l	4(a0),4(a1)
	move.l	8(a0),8(a1)
	move.l	$c(a0),$c(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#SCREEN_LINE,a1
	dbra	d0,.loop
	bra.w	show_fx_number

;======================================================================
; BORDER, POLY, RASTERS AND CUT/PASTE/CLEAR
;======================================================================

; Zone in zones_main_screen: (160,43)-(215,53)
btn_border:			; $04984
	bsr.w	hide_mouse
	bsr.w	toggle_lower_border
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

toggle_lower_border:			; $04998
	bchg	#0,border_on
	move.l	screen_address,a0
	adda.l	#$1b30,a0
	move.w	#$a,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ff00,$18(a0)
	lea	$a0(a0),a0
	dbra	d0,.loop
	rts

; Zone in zones_main_screen: (160,65)-(215,75)
btn_poly:			; $049d0
	tst.w	active_window
	bne.w	main_loop
	bchg	#0,poly_mode
	bsr.w	hide_mouse
	move.l	screen_address,a0
	adda.l	#$28f0,a0
	move.w	#$a,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ff00,$18(a0)
	lea	$a0(a0),a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	bra.w	main_loop

; Show used raster time as a coloured border. Only works with the RIGHT mouse button.
; Zone in zones_main_screen: (96,65)-(159,75)
btn_show_raster_time:			; $04a20
	tst.w	active_window
	bne.w	main_loop
	btst	#0,mouse_buttons
	beq.w	.done
	bchg	#0,show_raster_time
	bsr.w	hide_mouse
	move.l	screen_address,a0
	adda.l	#$28d0,a0
	move.w	#$a,d0
.loop:
	eori.w	#$ffff,(a0)
	eori.w	#$ffff,8(a0)
	eori.w	#$ffff,$10(a0)
	eori.w	#$ffff,$18(a0)
	lea	$a0(a0),a0
	dbra	d0,.loop
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
.done:
	bra.w	main_loop

; Cycle through the raster colour tables.
; Zone in zones_main_screen: (160,76)-(215,86)
btn_next_raster_colours:			; $04a7c
	addq.w	#1,raster_table_index

select_raster_table:			; $04a82
	lea	raster_table_list,a0
	move.w	raster_table_index,d0
	lsl.w	#2,d0
	move.l	0(a0,d0.w),d0
	bpl.s	.skip
	move.w	#0,raster_table_index
	bra.s	select_raster_table
.skip:
	move.l	d0,selected_raster_table
	bra.w	main_loop

key_f1_cut:			; $04aaa
	move.b	shift_state,d1
	and.b	#3,d1
	bne.w	btn_cut_one

; Zone in zones_main_screen: (0,43)-(31,64)
btn_cut_all:			; $04ab8
	tst.w	active_window
	bne.w	main_loop
	lea	clipboard_pattern,a1
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	move.w	#$33f,d0
.loop:
	move.b	(a0)+,(a1)+
	dbra	d0,.loop
	bra.w	flash_screen

unused_jump_main_3:			; $04b04
	bra.w	main_loop

; Zone in zones_main_screen: (0,65)-(31,75)
btn_cut_one:			; $04b08
	tst.w	active_window
	bne.w	main_loop
	cmpi.b	#3,cursor_channel
	beq.w	main_loop
	lea	clipboard_channel,a1
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	moveq	#0,d0
	move.b	cursor_channel,d0
	lsl.w	#2,d0
	adda.l	d0,a0
	move.w	#$3f,d0
.loop:
	move.b	(a0)+,(a1)+
	move.b	(a0)+,(a1)+
	move.b	(a0)+,(a1)+
	move.b	(a0)+,(a1)+
	adda.l	#9,a0
	dbra	d0,.loop
	bra.w	flash_screen

unused_jump_main_4:			; $04b78
	bra.w	main_loop

key_f2_paste:			; $04b7c
	move.b	shift_state,d1
	and.b	#3,d1
	bne.w	btn_paste_one

; Zone in zones_main_screen: (32,43)-(63,64)
btn_paste_all:			; $04b8a
	tst.w	active_window
	bne.w	main_loop
	lea	clipboard_pattern,a1
	moveq	#0,d0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	move.w	#$33f,d0
.loop:
	move.b	(a1)+,(a0)+
	dbra	d0,.loop
	bsr.w	redraw_pattern_if_stopped
	bra.w	flash_screen

unused_jump_main_5:			; $04bda
	bra.w	main_loop

; Zone in zones_main_screen: (32,65)-(63,75)
btn_paste_one:			; $04bde
	tst.w	active_window
	bne.w	main_loop
	cmpi.b	#3,cursor_channel
	beq.w	main_loop
	lea	clipboard_channel,a1
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	moveq	#0,d0
	move.b	cursor_channel,d0
	lsl.w	#2,d0
	adda.l	d0,a0
	move.w	#$3f,d0
.loop:
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
	move.b	(a1)+,(a0)+
	adda.l	#9,a0
	dbra	d0,.loop
	bsr.w	redraw_pattern_if_stopped
	bra.w	flash_screen

unused_jump_main_6:			; $04c52
	bra.w	main_loop

key_f3_clear:			; $04c56
	move.b	shift_state,d1
	and.b	#3,d1
	bne.w	btn_clear_one

; Zone in zones_main_screen: (64,43)-(95,64)
; Zone in zones_main_screen: (64,76)-(95,86)
btn_clear_all:			; $04c64
	tst.w	active_window
	bne.w	main_loop
	moveq	#0,d0
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	move.w	#$3f,d0
.loop:
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	dbra	d0,.loop
	bsr.w	redraw_pattern_if_stopped
	bra.w	flash_screen

unused_jump_main_7:			; $04ce0
	bra.w	main_loop

; Zone in zones_main_screen: (64,65)-(95,76)
btn_clear_one:			; $04ce4
	tst.w	active_window
	bne.w	main_loop
	cmpi.b	#3,cursor_channel
	beq.w	main_loop
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	moveq	#0,d0
	move.b	ST_POSITION(a0),d0
	lea	song_data,a0
	adda.l	SONG_PATTERNS(a0),a0
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d0.w),d0
	mulu.w	#PATTERN_SIZE,d0
	adda.l	d0,a0
	moveq	#0,d0
	move.b	cursor_channel,d0
	lsl.w	#2,d0
	adda.l	d0,a0
	move.w	#$3f,d0
.loop:
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	adda.l	#9,a0
	dbra	d0,.loop
	bsr.w	redraw_pattern_if_stopped
	bra.w	flash_screen

unused_jump_main_8:			; $04d5a
	bra.w	main_loop

;======================================================================
; MOUSE POINTER
;======================================================================

; Remove the mouse pointer: put back the background it covered.
hide_mouse:			; $04d5e
	cmpi.b	#1,mouse_visible
	bne.w	.exit
	lea	mouse_background,a0
	move.l	mouse_screen_addr,a1
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.s	.skip
	cmpi.w	#$76,mouse_y
	bge.w	hide_mouse_3_planes
.skip:
	movem.l	0(a0),d0-d3
	movem.l	d0-d3,0(a1)
	movem.l	$10(a0),d0-d3
	movem.l	d0-d3,$a0(a1)
	movem.l	$20(a0),d0-d3
	movem.l	d0-d3,$140(a1)
	movem.l	$30(a0),d0-d3
	movem.l	d0-d3,$1e0(a1)
	movem.l	$40(a0),d0-d3
	movem.l	d0-d3,$280(a1)
	movem.l	$50(a0),d0-d3
	movem.l	d0-d3,$320(a1)
	movem.l	$60(a0),d0-d3
	movem.l	d0-d3,$3c0(a1)
	movem.l	$70(a0),d0-d3
	movem.l	d0-d3,$460(a1)
	movem.l	$80(a0),d0-d3
	movem.l	d0-d3,$500(a1)
	movem.l	$90(a0),d0-d3
	movem.l	d0-d3,$5a0(a1)
	movem.l	$a0(a0),d0-d3
	movem.l	d0-d3,$640(a1)
	movem.l	$b0(a0),d0-d3
	movem.l	d0-d3,$6e0(a1)
	movem.l	$c0(a0),d0-d3
	movem.l	d0-d3,$780(a1)
	movem.l	$d0(a0),d0-d3
	movem.l	d0-d3,$820(a1)
	movem.l	$e0(a0),d0-d3
	movem.l	d0-d3,$8c0(a1)
	movem.l	$f0(a0),d0-d3
	movem.l	d0-d3,$960(a1)
.exit:
	rts

; Same, but leaves bitplane 0 alone (used low on the screen, over the pattern).
hide_mouse_3_planes:			; $04e4e
	move.w	2(a0),2(a1)
	move.l	4(a0),4(a1)
	move.w	$a(a0),$a(a1)
	move.l	$c(a0),$c(a1)
	move.w	$12(a0),$a2(a1)
	move.l	$14(a0),$a4(a1)
	move.w	$1a(a0),$aa(a1)
	move.l	$1c(a0),$ac(a1)
	move.w	$22(a0),$142(a1)
	move.l	$24(a0),$144(a1)
	move.w	$2a(a0),$14a(a1)
	move.l	$2c(a0),$14c(a1)
	move.w	$32(a0),$1e2(a1)
	move.l	$34(a0),$1e4(a1)
	move.w	$3a(a0),$1ea(a1)
	move.l	$3c(a0),$1ec(a1)
	move.w	$42(a0),$282(a1)
	move.l	$44(a0),$284(a1)
	move.w	$4a(a0),$28a(a1)
	move.l	$4c(a0),$28c(a1)
	move.w	$52(a0),$322(a1)
	move.l	$54(a0),$324(a1)
	move.w	$5a(a0),$32a(a1)
	move.l	$5c(a0),$32c(a1)
	move.w	$62(a0),$3c2(a1)
	move.l	$64(a0),$3c4(a1)
	move.w	$6a(a0),$3ca(a1)
	move.l	$6c(a0),$3cc(a1)
	move.w	$72(a0),$462(a1)
	move.l	$74(a0),$464(a1)
	move.w	$7a(a0),$46a(a1)
	move.l	$7c(a0),$46c(a1)
	move.w	$82(a0),$502(a1)
	move.l	$84(a0),$504(a1)
	move.w	$8a(a0),$50a(a1)
	move.l	$8c(a0),$50c(a1)
	move.w	$92(a0),$5a2(a1)
	move.l	$94(a0),$5a4(a1)
	move.w	$9a(a0),$5aa(a1)
	move.l	$9c(a0),$5ac(a1)
	move.w	$a2(a0),$642(a1)
	move.l	$a4(a0),$644(a1)
	move.w	$aa(a0),$64a(a1)
	move.l	$ac(a0),$64c(a1)
	move.w	$b2(a0),$6e2(a1)
	move.l	$b4(a0),$6e4(a1)
	move.w	$ba(a0),$6ea(a1)
	move.l	$bc(a0),$6ec(a1)
	move.w	$c2(a0),$782(a1)
	move.l	$c4(a0),$784(a1)
	move.w	$ca(a0),$78a(a1)
	move.l	$cc(a0),$78c(a1)
	move.w	$d2(a0),$822(a1)
	move.l	$d4(a0),$824(a1)
	move.w	$da(a0),$82a(a1)
	move.l	$dc(a0),$82c(a1)
	move.w	$e2(a0),$8c2(a1)
	move.l	$e4(a0),$8c4(a1)
	move.w	$ea(a0),$8ca(a1)
	move.l	$ec(a0),$8cc(a1)
	move.w	$f2(a0),$962(a1)
	move.l	$f4(a0),$964(a1)
	move.w	$fa(a0),$96a(a1)
	move.l	$fc(a0),$96c(a1)
	rts

; Save the background under the mouse pointer.
save_mouse_background:			; $04fd0
	move.l	mouse_screen_addr,a1
	lea	mouse_background,a3
	movem.l	0(a1),d0-d3
	movem.l	d0-d3,0(a3)
	movem.l	$a0(a1),d0-d3
	movem.l	d0-d3,$10(a3)
	movem.l	$140(a1),d0-d3
	movem.l	d0-d3,$20(a3)
	movem.l	$1e0(a1),d0-d3
	movem.l	d0-d3,$30(a3)
	movem.l	$280(a1),d0-d3
	movem.l	d0-d3,$40(a3)
	movem.l	$320(a1),d0-d3
	movem.l	d0-d3,$50(a3)
	movem.l	$3c0(a1),d0-d3
	movem.l	d0-d3,$60(a3)
	movem.l	$460(a1),d0-d3
	movem.l	d0-d3,$70(a3)
	movem.l	$500(a1),d0-d3
	movem.l	d0-d3,$80(a3)
	movem.l	$5a0(a1),d0-d3
	movem.l	d0-d3,$90(a3)
	movem.l	$640(a1),d0-d3
	movem.l	d0-d3,$a0(a3)
	movem.l	$6e0(a1),d0-d3
	movem.l	d0-d3,$b0(a3)
	movem.l	$780(a1),d0-d3
	movem.l	d0-d3,$c0(a3)
	movem.l	$820(a1),d0-d3
	movem.l	d0-d3,$d0(a3)
	movem.l	$8c0(a1),d0-d3
	movem.l	d0-d3,$e0(a3)
	movem.l	$960(a1),d0-d3
	movem.l	d0-d3,$f0(a3)
	rts

; Draw the mouse pointer: AND with the mask, OR with the graphics.
draw_mouse:			; $0509e
	cmpi.b	#1,mouse_visible
	bne.w	.exit
	move.l	mouse_gfx_ptr,a0
	move.l	mouse_screen_addr,a1
	move.l	mouse_mask_ptr,a2
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.s	.skip
	cmpi.w	#$76,mouse_y
	bge.w	draw_mouse_3_planes
.skip:
	move.l	0(a2),d0
	and.l	d0,0(a1)
	move.l	4(a2),d0
	and.l	d0,4(a1)
	move.l	8(a2),d0
	and.l	d0,8(a1)
	move.l	$c(a2),d0
	and.l	d0,$c(a1)
	move.l	$10(a2),d0
	and.l	d0,$a0(a1)
	move.l	$14(a2),d0
	and.l	d0,$a4(a1)
	move.l	$18(a2),d0
	and.l	d0,$a8(a1)
	move.l	$1c(a2),d0
	and.l	d0,$ac(a1)
	move.l	$20(a2),d0
	and.l	d0,$140(a1)
	move.l	$24(a2),d0
	and.l	d0,$144(a1)
	move.l	$28(a2),d0
	and.l	d0,$148(a1)
	move.l	$2c(a2),d0
	and.l	d0,$14c(a1)
	move.l	$30(a2),d0
	and.l	d0,$1e0(a1)
	move.l	$34(a2),d0
	and.l	d0,$1e4(a1)
	move.l	$38(a2),d0
	and.l	d0,$1e8(a1)
	move.l	$3c(a2),d0
	and.l	d0,$1ec(a1)
	move.l	$40(a2),d0
	and.l	d0,$280(a1)
	move.l	$44(a2),d0
	and.l	d0,$284(a1)
	move.l	$48(a2),d0
	and.l	d0,$288(a1)
	move.l	$4c(a2),d0
	and.l	d0,$28c(a1)
	move.l	$50(a2),d0
	and.l	d0,$320(a1)
	move.l	$54(a2),d0
	and.l	d0,$324(a1)
	move.l	$58(a2),d0
	and.l	d0,$328(a1)
	move.l	$5c(a2),d0
	and.l	d0,$32c(a1)
	move.l	$60(a2),d0
	and.l	d0,$3c0(a1)
	move.l	$64(a2),d0
	and.l	d0,$3c4(a1)
	move.l	$68(a2),d0
	and.l	d0,$3c8(a1)
	move.l	$6c(a2),d0
	and.l	d0,$3cc(a1)
	move.l	$70(a2),d0
	and.l	d0,$460(a1)
	move.l	$74(a2),d0
	and.l	d0,$464(a1)
	move.l	$78(a2),d0
	and.l	d0,$468(a1)
	move.l	$7c(a2),d0
	and.l	d0,$46c(a1)
	move.l	$80(a2),d0
	and.l	d0,$500(a1)
	move.l	$84(a2),d0
	and.l	d0,$504(a1)
	move.l	$88(a2),d0
	and.l	d0,$508(a1)
	move.l	$8c(a2),d0
	and.l	d0,$50c(a1)
	move.l	$90(a2),d0
	and.l	d0,$5a0(a1)
	move.l	$94(a2),d0
	and.l	d0,$5a4(a1)
	move.l	$98(a2),d0
	and.l	d0,$5a8(a1)
	move.l	$9c(a2),d0
	and.l	d0,$5ac(a1)
	move.l	$a0(a2),d0
	and.l	d0,$640(a1)
	move.l	$a4(a2),d0
	and.l	d0,$644(a1)
	move.l	$a8(a2),d0
	and.l	d0,$648(a1)
	move.l	$ac(a2),d0
	and.l	d0,$64c(a1)
	move.l	$b0(a2),d0
	and.l	d0,$6e0(a1)
	move.l	$b4(a2),d0
	and.l	d0,$6e4(a1)
	move.l	$b8(a2),d0
	and.l	d0,$6e8(a1)
	move.l	$bc(a2),d0
	and.l	d0,$6ec(a1)
	move.l	$c0(a2),d0
	and.l	d0,$780(a1)
	move.l	$c4(a2),d0
	and.l	d0,$784(a1)
	move.l	$c8(a2),d0
	and.l	d0,$788(a1)
	move.l	$cc(a2),d0
	and.l	d0,$78c(a1)
	move.l	$d0(a2),d0
	and.l	d0,$820(a1)
	move.l	$d4(a2),d0
	and.l	d0,$824(a1)
	move.l	$d8(a2),d0
	and.l	d0,$828(a1)
	move.l	$dc(a2),d0
	and.l	d0,$82c(a1)
	move.l	$e0(a2),d0
	and.l	d0,$8c0(a1)
	move.l	$e4(a2),d0
	and.l	d0,$8c4(a1)
	move.l	$e8(a2),d0
	and.l	d0,$8c8(a1)
	move.l	$ec(a2),d0
	and.l	d0,$8cc(a1)
	move.l	$f0(a2),d0
	and.l	d0,$960(a1)
	move.l	$f4(a2),d0
	and.l	d0,$964(a1)
	move.l	$f8(a2),d0
	and.l	d0,$968(a1)
	move.l	$fc(a2),d0
	and.l	d0,$96c(a1)
	move.l	0(a0),d0
	or.l	d0,0(a1)
	move.l	4(a0),d0
	or.l	d0,4(a1)
	move.l	8(a0),d0
	or.l	d0,8(a1)
	move.l	$c(a0),d0
	or.l	d0,$c(a1)
	move.l	$10(a0),d0
	or.l	d0,$a0(a1)
	move.l	$14(a0),d0
	or.l	d0,$a4(a1)
	move.l	$18(a0),d0
	or.l	d0,$a8(a1)
	move.l	$1c(a0),d0
	or.l	d0,$ac(a1)
	move.l	$20(a0),d0
	or.l	d0,$140(a1)
	move.l	$24(a0),d0
	or.l	d0,$144(a1)
	move.l	$28(a0),d0
	or.l	d0,$148(a1)
	move.l	$2c(a0),d0
	or.l	d0,$14c(a1)
	move.l	$30(a0),d0
	or.l	d0,$1e0(a1)
	move.l	$34(a0),d0
	or.l	d0,$1e4(a1)
	move.l	$38(a0),d0
	or.l	d0,$1e8(a1)
	move.l	$3c(a0),d0
	or.l	d0,$1ec(a1)
	move.l	$40(a0),d0
	or.l	d0,$280(a1)
	move.l	$44(a0),d0
	or.l	d0,$284(a1)
	move.l	$48(a0),d0
	or.l	d0,$288(a1)
	move.l	$4c(a0),d0
	or.l	d0,$28c(a1)
	move.l	$50(a0),d0
	or.l	d0,$320(a1)
	move.l	$54(a0),d0
	or.l	d0,$324(a1)
	move.l	$58(a0),d0
	or.l	d0,$328(a1)
	move.l	$5c(a0),d0
	or.l	d0,$32c(a1)
	move.l	$60(a0),d0
	or.l	d0,$3c0(a1)
	move.l	$64(a0),d0
	or.l	d0,$3c4(a1)
	move.l	$68(a0),d0
	or.l	d0,$3c8(a1)
	move.l	$6c(a0),d0
	or.l	d0,$3cc(a1)
	move.l	$70(a0),d0
	or.l	d0,$460(a1)
	move.l	$74(a0),d0
	or.l	d0,$464(a1)
	move.l	$78(a0),d0
	or.l	d0,$468(a1)
	move.l	$7c(a0),d0
	or.l	d0,$46c(a1)
	move.l	$80(a0),d0
	or.l	d0,$500(a1)
	move.l	$84(a0),d0
	or.l	d0,$504(a1)
	move.l	$88(a0),d0
	or.l	d0,$508(a1)
	move.l	$8c(a0),d0
	or.l	d0,$50c(a1)
	move.l	$90(a0),d0
	or.l	d0,$5a0(a1)
	move.l	$94(a0),d0
	or.l	d0,$5a4(a1)
	move.l	$98(a0),d0
	or.l	d0,$5a8(a1)
	move.l	$9c(a0),d0
	or.l	d0,$5ac(a1)
	move.l	$a0(a0),d0
	or.l	d0,$640(a1)
	move.l	$a4(a0),d0
	or.l	d0,$644(a1)
	move.l	$a8(a0),d0
	or.l	d0,$648(a1)
	move.l	$ac(a0),d0
	or.l	d0,$64c(a1)
	move.l	$b0(a0),d0
	or.l	d0,$6e0(a1)
	move.l	$b4(a0),d0
	or.l	d0,$6e4(a1)
	move.l	$b8(a0),d0
	or.l	d0,$6e8(a1)
	move.l	$bc(a0),d0
	or.l	d0,$6ec(a1)
	move.l	$c0(a0),d0
	or.l	d0,$780(a1)
	move.l	$c4(a0),d0
	or.l	d0,$784(a1)
	move.l	$c8(a0),d0
	or.l	d0,$788(a1)
	move.l	$cc(a0),d0
	or.l	d0,$78c(a1)
	move.l	$d0(a0),d0
	or.l	d0,$820(a1)
	move.l	$d4(a0),d0
	or.l	d0,$824(a1)
	move.l	$d8(a0),d0
	or.l	d0,$828(a1)
	move.l	$dc(a0),d0
	or.l	d0,$82c(a1)
	move.l	$e0(a0),d0
	or.l	d0,$8c0(a1)
	move.l	$e4(a0),d0
	or.l	d0,$8c4(a1)
	move.l	$e8(a0),d0
	or.l	d0,$8c8(a1)
	move.l	$ec(a0),d0
	or.l	d0,$8cc(a1)
	move.l	$f0(a0),d0
	or.l	d0,$960(a1)
	move.l	$f4(a0),d0
	or.l	d0,$964(a1)
	move.l	$f8(a0),d0
	or.l	d0,$968(a1)
	move.l	$fc(a0),d0
	or.l	d0,$96c(a1)
.exit:
	rts

draw_mouse_3_planes:			; $054d4
	move.w	2(a2),d0
	and.w	d0,2(a1)
	move.l	4(a2),d0
	and.l	d0,4(a1)
	move.w	$a(a2),d0
	and.w	d0,$a(a1)
	move.l	$c(a2),d0
	and.l	d0,$c(a1)
	move.w	$12(a2),d0
	and.w	d0,$a2(a1)
	move.l	$14(a2),d0
	and.l	d0,$a4(a1)
	move.w	$1a(a2),d0
	and.w	d0,$aa(a1)
	move.l	$1c(a2),d0
	and.l	d0,$ac(a1)
	move.w	$22(a2),d0
	and.w	d0,$142(a1)
	move.l	$24(a2),d0
	and.l	d0,$144(a1)
	move.w	$2a(a2),d0
	and.w	d0,$14a(a1)
	move.l	$2c(a2),d0
	and.l	d0,$14c(a1)
	move.w	$32(a2),d0
	and.w	d0,$1e2(a1)
	move.l	$34(a2),d0
	and.l	d0,$1e4(a1)
	move.w	$3a(a2),d0
	and.w	d0,$1ea(a1)
	move.l	$3c(a2),d0
	and.l	d0,$1ec(a1)
	move.w	$42(a2),d0
	and.w	d0,$282(a1)
	move.l	$44(a2),d0
	and.l	d0,$284(a1)
	move.w	$4a(a2),d0
	and.w	d0,$28a(a1)
	move.l	$4c(a2),d0
	and.l	d0,$28c(a1)
	move.w	$52(a2),d0
	and.w	d0,$322(a1)
	move.l	$54(a2),d0
	and.l	d0,$324(a1)
	move.w	$5a(a2),d0
	and.w	d0,$32a(a1)
	move.l	$5c(a2),d0
	and.l	d0,$32c(a1)
	move.w	$62(a2),d0
	and.w	d0,$3c2(a1)
	move.l	$64(a2),d0
	and.l	d0,$3c4(a1)
	move.w	$6a(a2),d0
	and.w	d0,$3ca(a1)
	move.l	$6c(a2),d0
	and.l	d0,$3cc(a1)
	move.w	$72(a2),d0
	and.w	d0,$462(a1)
	move.l	$74(a2),d0
	and.l	d0,$464(a1)
	move.w	$7a(a2),d0
	and.w	d0,$46a(a1)
	move.l	$7c(a2),d0
	and.l	d0,$46c(a1)
	move.w	$82(a2),d0
	and.w	d0,$502(a1)
	move.l	$84(a2),d0
	and.l	d0,$504(a1)
	move.w	$8a(a2),d0
	and.w	d0,$50a(a1)
	move.l	$8c(a2),d0
	and.l	d0,$50c(a1)
	move.w	$92(a2),d0
	and.w	d0,$5a2(a1)
	move.l	$94(a2),d0
	and.l	d0,$5a4(a1)
	move.w	$9a(a2),d0
	and.w	d0,$5aa(a1)
	move.l	$9c(a2),d0
	and.l	d0,$5ac(a1)
	move.w	$a2(a2),d0
	and.w	d0,$642(a1)
	move.l	$a4(a2),d0
	and.l	d0,$644(a1)
	move.w	$aa(a2),d0
	and.w	d0,$64a(a1)
	move.l	$ac(a2),d0
	and.l	d0,$64c(a1)
	move.w	$b2(a2),d0
	and.w	d0,$6e2(a1)
	move.l	$b4(a2),d0
	and.l	d0,$6e4(a1)
	move.w	$ba(a2),d0
	and.w	d0,$6ea(a1)
	move.l	$bc(a2),d0
	and.l	d0,$6ec(a1)
	move.w	$c2(a2),d0
	and.w	d0,$782(a1)
	move.l	$c4(a2),d0
	and.l	d0,$784(a1)
	move.w	$ca(a2),d0
	and.w	d0,$78a(a1)
	move.l	$cc(a2),d0
	and.l	d0,$78c(a1)
	move.w	$d2(a2),d0
	and.w	d0,$822(a1)
	move.l	$d4(a2),d0
	and.l	d0,$824(a1)
	move.w	$da(a2),d0
	and.w	d0,$82a(a1)
	move.l	$dc(a2),d0
	and.l	d0,$82c(a1)
	move.w	$e2(a2),d0
	and.w	d0,$8c2(a1)
	move.l	$e4(a2),d0
	and.l	d0,$8c4(a1)
	move.w	$ea(a2),d0
	and.w	d0,$8ca(a1)
	move.l	$ec(a2),d0
	and.l	d0,$8cc(a1)
	move.w	$f2(a2),d0
	and.w	d0,$962(a1)
	move.l	$f4(a2),d0
	and.l	d0,$964(a1)
	move.w	$fa(a2),d0
	and.w	d0,$96a(a1)
	move.l	$fc(a2),d0
	and.l	d0,$96c(a1)
	move.w	2(a0),d0
	or.w	d0,2(a1)
	move.l	4(a0),d0
	or.l	d0,4(a1)
	move.w	$a(a0),d0
	or.w	d0,$a(a1)
	move.l	$c(a0),d0
	or.l	d0,$c(a1)
	move.w	$12(a0),d0
	or.w	d0,$a2(a1)
	move.l	$14(a0),d0
	or.l	d0,$a4(a1)
	move.w	$1a(a0),d0
	or.w	d0,$aa(a1)
	move.l	$1c(a0),d0
	or.l	d0,$ac(a1)
	move.w	$22(a0),d0
	or.w	d0,$142(a1)
	move.l	$24(a0),d0
	or.l	d0,$144(a1)
	move.w	$2a(a0),d0
	or.w	d0,$14a(a1)
	move.l	$2c(a0),d0
	or.l	d0,$14c(a1)
	move.w	$32(a0),d0
	or.w	d0,$1e2(a1)
	move.l	$34(a0),d0
	or.l	d0,$1e4(a1)
	move.w	$3a(a0),d0
	or.w	d0,$1ea(a1)
	move.l	$3c(a0),d0
	or.l	d0,$1ec(a1)
	move.w	$42(a0),d0
	or.w	d0,$282(a1)
	move.l	$44(a0),d0
	or.l	d0,$284(a1)
	move.w	$4a(a0),d0
	or.w	d0,$28a(a1)
	move.l	$4c(a0),d0
	or.l	d0,$28c(a1)
	move.w	$52(a0),d0
	or.w	d0,$322(a1)
	move.l	$54(a0),d0
	or.l	d0,$324(a1)
	move.w	$5a(a0),d0
	or.w	d0,$32a(a1)
	move.l	$5c(a0),d0
	or.l	d0,$32c(a1)
	move.w	$62(a0),d0
	or.w	d0,$3c2(a1)
	move.l	$64(a0),d0
	or.l	d0,$3c4(a1)
	move.w	$6a(a0),d0
	or.w	d0,$3ca(a1)
	move.l	$6c(a0),d0
	or.l	d0,$3cc(a1)
	move.w	$72(a0),d0
	or.w	d0,$462(a1)
	move.l	$74(a0),d0
	or.l	d0,$464(a1)
	move.w	$7a(a0),d0
	or.w	d0,$46a(a1)
	move.l	$7c(a0),d0
	or.l	d0,$46c(a1)
	move.w	$82(a0),d0
	or.w	d0,$502(a1)
	move.l	$84(a0),d0
	or.l	d0,$504(a1)
	move.w	$8a(a0),d0
	or.w	d0,$50a(a1)
	move.l	$8c(a0),d0
	or.l	d0,$50c(a1)
	move.w	$92(a0),d0
	or.w	d0,$5a2(a1)
	move.l	$94(a0),d0
	or.l	d0,$5a4(a1)
	move.w	$9a(a0),d0
	or.w	d0,$5aa(a1)
	move.l	$9c(a0),d0
	or.l	d0,$5ac(a1)
	move.w	$a2(a0),d0
	or.w	d0,$642(a1)
	move.l	$a4(a0),d0
	or.l	d0,$644(a1)
	move.w	$aa(a0),d0
	or.w	d0,$64a(a1)
	move.l	$ac(a0),d0
	or.l	d0,$64c(a1)
	move.w	$b2(a0),d0
	or.w	d0,$6e2(a1)
	move.l	$b4(a0),d0
	or.l	d0,$6e4(a1)
	move.w	$ba(a0),d0
	or.w	d0,$6ea(a1)
	move.l	$bc(a0),d0
	or.l	d0,$6ec(a1)
	move.w	$c2(a0),d0
	or.w	d0,$782(a1)
	move.l	$c4(a0),d0
	or.l	d0,$784(a1)
	move.w	$ca(a0),d0
	or.w	d0,$78a(a1)
	move.l	$cc(a0),d0
	or.l	d0,$78c(a1)
	move.w	$d2(a0),d0
	or.w	d0,$822(a1)
	move.l	$d4(a0),d0
	or.l	d0,$824(a1)
	move.w	$da(a0),d0
	or.w	d0,$82a(a1)
	move.l	$dc(a0),d0
	or.l	d0,$82c(a1)
	move.w	$e2(a0),d0
	or.w	d0,$8c2(a1)
	move.l	$e4(a0),d0
	or.l	d0,$8c4(a1)
	move.w	$ea(a0),d0
	or.w	d0,$8ca(a1)
	move.l	$ec(a0),d0
	or.l	d0,$8cc(a1)
	move.w	$f2(a0),d0
	or.w	d0,$962(a1)
	move.l	$f4(a0),d0
	or.l	d0,$964(a1)
	move.w	$fa(a0),d0
	or.w	d0,$96a(a1)
	move.l	$fc(a0),d0
	or.l	d0,$96c(a1)
	rts

;======================================================================
; KEYBOARD, MOUSE AND MIDI INTERRUPT
;======================================================================

unused_acia_handler:			; $058d6
	move.w	#$2400,sr
	movem.l	d0-d1/a0,-(sp)
	btst	#0,IKBD_CONTROL.w
	beq.s	.skip1
	bsr.s	unused_acia_stub_1
.skip1:
	btst	#0,MIDI_CONTROL.w
	beq.s	.skip2
	bsr.s	unused_acia_stub_2
.skip2:
	btst	#0,IKBD_CONTROL.w
	beq.s	.skip3
	bsr.w	unused_acia_stub_1
.skip3:
	movem.l	(sp)+,d0-d1/a0
	rte

unused_acia_stub_1:			; $05904
	rts

unused_acia_stub_2:			; $05906
	rts

; Keyboard interrupt: normal packets and key presses.
ikbd_handler:			; $05908
	move.w	#$2400,sr
	btst	#0,IKBD_CONTROL.w
	beq.w	midi_handler
	movem.l	d0-d1,-(sp)
	move.b	IKBD_DATA.w,d0
	move.b	d0,d1
	cmp.b	#$ff,d1
	bne.s	.skip1
	move.l	#ikbd_joystick_handler,VEC_ACIA.w
	bra.w	.skip11
.skip1:
	andi.w	#$f8,d1
	cmp.b	#$f8,d1
	bne.s	.skip2
	move.l	#ikbd_mouse_x_handler,VEC_ACIA.w
	move.b	d0,mouse_buttons
	andi.b	#3,mouse_buttons
	bra.w	.skip11
.skip2:
	cmp.b	#$2a,d0
	bne.s	.skip3
	bset	#0,shift_state
	bra.w	.skip11
.skip3:
	cmp.b	#$aa,d0
	bne.s	.skip4
	bclr	#0,shift_state
	bra.s	.skip11
.skip4:
	cmp.b	#$36,d0
	bne.s	.skip5
	bset	#1,shift_state
	bra.s	.skip11
.skip5:
	cmp.b	#$b6,d0
	bne.s	.skip6
	bclr	#1,shift_state
	bra.s	.skip11
.skip6:
	cmp.b	#$38,d0
	bne.s	.skip7
	bset	#2,shift_state
	bra.s	.skip11
.skip7:
	cmp.b	#$b8,d0
	bne.s	.skip8
	bclr	#2,shift_state
	bra.s	.skip11
.skip8:
	cmp.b	#$1d,d0
	bne.s	.skip9
	bset	#3,shift_state
	bra.s	.skip11
.skip9:
	cmp.b	#$9d,d0
	bne.s	.skip10
	bclr	#3,shift_state
	bra.s	.skip11
.skip10:
	move.b	d0,key_scancode
	move.w	#1,key_repeat_timer
.skip11:
	movem.l	(sp)+,d0-d1
	btst	#4,MFP_GPIP.w
	beq.w	ikbd_handler
	rte

; Next mouse byte is the X movement.
ikbd_mouse_x_handler:			; $059f6
	move.w	#$2400,sr
	btst	#0,IKBD_CONTROL.w
	beq.w	midi_handler
	move.l	d0,-(sp)
	move.b	IKBD_DATA.w,d0
	add.b	d0,mouse_delta_x
	move.l	#ikbd_mouse_y_handler,VEC_ACIA.w
	move.l	(sp)+,d0
	btst	#4,MFP_GPIP.w
	beq.w	ikbd_handler
	rte

; Next mouse byte is the Y movement.
ikbd_mouse_y_handler:			; $05a26
	move.w	#$2400,sr
	btst	#0,IKBD_CONTROL.w
	beq.s	midi_handler
	move.l	d0,-(sp)
	move.b	IKBD_DATA.w,d0
	add.b	d0,mouse_delta_y
	move.l	#ikbd_handler,VEC_ACIA.w
	move.l	(sp)+,d0
	btst	#4,MFP_GPIP.w
	beq.w	ikbd_handler
	rte

ikbd_joystick_handler:			; $05a54
	move.w	#$2400,sr
	btst	#0,IKBD_CONTROL.w
	beq.s	midi_handler
	move.l	d0,-(sp)
	move.b	IKBD_DATA.w,d0
	move.b	d0,joystick_state
	move.l	#ikbd_handler,VEC_ACIA.w
	move.l	(sp)+,d0
	btst	#4,MFP_GPIP.w
	beq.w	ikbd_handler
	rte

; MIDI in: note-on bytes are stored as key scancodes (beginning of MIDI support).
midi_handler:			; $05a82
	btst	#0,MIDI_CONTROL.w
	beq.w	ikbd_handler_exit
	move.l	d0,-(sp)
	move.b	MIDI_DATA.w,d0
	move.b	d0,midi_byte
	cmpi.b	#1,midi_bytes_expected
	bne.s	.skip1
	subq.b	#1,midi_bytes_expected
	move.b	d0,midi_note
.skip1:
	cmpi.b	#2,midi_bytes_expected
	bne.s	.skip2
	subq.b	#1,midi_bytes_expected
	cmp.b	#0,d0
	beq.s	.skip2
	move.b	midi_note,key_scancode
.skip2:
	cmp.b	#$90,d0
	bne.s	.skip3
	move.b	#2,midi_bytes_expected
.skip3:
	move.l	(sp)+,d0

ikbd_handler_exit:			; $05ade
	btst	#4,MFP_GPIP.w
	beq.w	ikbd_handler
	rte

key_scancode:			; $05aea
	dc.b	0

last_key_code:			; $05aeb
	dc.b	0

last_mouse_buttons:			; $05aec
	dc.b	0

shift_state:			; $05aed
	dc.b	0

joystick_state:			; $05aee
	dc.b	0

mouse_buttons:			; $05aef
	dc.b	0

mouse_delta_y:			; $05af0
	dc.b	0

mouse_delta_x:			; $05af1
	dc.b	0

midi_byte:			; $05af2
	dc.b	0

midi_bytes_expected:			; $05af3
	dc.b	0

midi_note:			; $05af4
	dc.w	0

;======================================================================
; SCREEN UPDATE EVERY VBL
;======================================================================

update_screen:			; $05af6
	bsr.w	hide_mouse
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.s	.skip1
	tst.w	active_window
	bne.w	draw_level_meters_cont
.skip1:
	tst.b	values_on
	beq.w	.skip3
	tst.w	active_window
	beq.s	.skip2
	bsr.w	sed_show_debug_values
	bra.w	draw_level_meters_cont
.skip2:
	bsr.w	show_debug_values
.skip3:
	tst.b	position_changed
	beq.s	.skip4
	move.b	#0,position_changed
.skip4:
	tst.b	position_needs_redraw
	beq.s	draw_level_meters
	bsr.w	draw_position_and_pattern

draw_level_meters:			; $05b48
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	beq.w	draw_level_meters_cont
	move.l	screen_address,a1
	adda.l	#$311c,a1
	moveq	#0,d0
	move.l	voice_1_ptr,a0
	move.b	V_VOLUME(a0),d0
	lea	level_meter_gfx,a0
	add.w	d0,d0
	add.w	d0,d0
	move.w	0(a0,d0.w),(a1)
	move.w	2(a0,d0.w),8(a1)
	moveq	#0,d0
	move.l	voice_2_ptr,a0
	move.b	V_VOLUME(a0),d0
	lea	level_meter_gfx,a0
	add.w	d0,d0
	add.w	d0,d0
	move.w	0(a0,d0.w),$140(a1)
	move.w	2(a0,d0.w),$148(a1)
	moveq	#0,d0
	move.l	voice_3_ptr,a0
	move.b	V_VOLUME(a0),d0
	lea	level_meter_gfx,a0
	add.w	d0,d0
	add.w	d0,d0
	move.w	0(a0,d0.w),$280(a1)
	move.w	2(a0,d0.w),$288(a1)
	move.l	voice_4_ptr,a0
	subq.b	#1,V_VOLUME(a0)
	bpl.s	.skip
	move.b	#0,V_VOLUME(a0)
.skip:
	move.b	8(a0),d0
	lea	level_meter_gfx,a0
	add.w	d0,d0
	add.w	d0,d0
	move.w	0(a0,d0.w),$3c0(a1)
	move.w	2(a0,d0.w),$3c8(a1)

draw_level_meters_cont:			; $05bf0
	bsr.w	update_mouse
	rts

; Move the mouse (mouse + joystick), and pick the pre-shifted pointer to draw.
update_mouse:			; $05bf6
	move.b	joystick_state,d0
	btst	#0,d0
	bne.s	.skip1
	addq.w	#1,mouse_y
.skip1:
	btst	#1,d0
	bne.s	.skip2
	subq.w	#1,mouse_y
.skip2:
	btst	#2,d0
	bne.s	.skip3
	addq.w	#1,mouse_x
.skip3:
	btst	#3,d0
	bne.s	.skip4
	subq.w	#1,mouse_x
.skip4:
	move.w	mouse_y,d0
	moveq	#0,d1
	move.b	mouse_delta_y,d1
	move.b	#0,mouse_delta_y
	ext.w	d1
	add.w	d1,d0
	bpl.s	.skip5
	move.w	#0,d0
.skip5:
	cmp.w	#$c8,d0
	bmi.s	.skip6
	move.w	#$c7,d0
.skip6:
	move.w	d0,mouse_y
	move.w	mouse_x,d0
	moveq	#0,d1
	move.b	mouse_delta_x,d1
	move.b	#0,mouse_delta_x
	ext.w	d1
	add.w	d1,d0
	bpl.s	.skip7
	move.w	#0,d0
.skip7:
	cmp.w	#$140,d0
	bmi.s	.skip8
	move.w	#$13f,d0
.skip8:
	move.w	d0,mouse_x
	move.w	mouse_x,d0
	move.w	d0,d1
	and.w	#$f,d0
	and.w	#$fff0,d1
	lsr.w	#1,d1
	move.l	screen_address,a1
	adda.w	d1,a1
	move.w	mouse_y,d1
	mulu.w	#SCREEN_LINE,d1
	adda.w	d1,a1
	tst.b	disk_busy
	bne.s	.skip11
	mulu.w	#$100,d0
	cmpi.w	#$130,mouse_x
	ble.s	.skip9
	lea	arrow_gfx_right_edge,a0
	lea	arrow_mask_right_edge,a2
	bra.s	.skip10
.skip9:
	lea	arrow_gfx,a0
	lea	arrow_mask,a2
.skip10:
	adda.w	d0,a0
	adda.w	d0,a2
	bra.s	.skip14
.skip11:
	mulu.w	#$100,d0
	cmpi.w	#$130,mouse_x
	ble.s	.skip12
	lea	disk_gfx_right_edge,a0
	lea	disk_mask_right_edge,a2
	bra.s	.skip13
.skip12:
	lea	disk_gfx,a0
	lea	disk_mask,a2
.skip13:
	adda.w	d0,a0
	adda.w	d0,a2
.skip14:
	move.l	a0,mouse_gfx_ptr
	move.l	a1,mouse_screen_addr
	move.l	a2,mouse_mask_ptr
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	rts

show_debug_values:			; $05d30
	lea	txt_key_timer_value,a0
	move.w	key_repeat_timer,d0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_key_timer,a0
	bsr.w	print_at
	lea	txt_mouse_x_value,a0
	move.w	mouse_x,d0
	move.w	#2,d1
	bsr.w	to_hex
	lea	txt_mouse_x,a0
	bsr.w	print_at
	lea	txt_mouse_y_value,a0
	move.w	mouse_y,d0
	move.w	#1,d1
	bsr.w	to_hex
	lea	txt_mouse_y,a0
	bsr.w	print_at
	lea	txt_key_code_value,a0
	move.b	key_scancode,d0
	move.b	d0,d1
	lsl.w	#8,d0
	cmpi.b	#1,text_edit_active
	bne.s	.skip1
	lea	ascii_table,a1
	bra.s	.skip2
.skip1:
	lea	key_code_table,a1
.skip2:
	move.b	0(a1,d1.w),d0
	move.w	#3,d1
	bsr.w	to_hex
	lea	txt_key_code,a0
	bsr.w	print_at
	rts

sed_show_debug_values:			; $05dca
	lea	sed_txt_key_timer_value,a0
	move.w	key_repeat_timer,d0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_key_timer,a0
	bsr.w	print_at
	lea	sed_txt_mouse_x_value,a0
	move.w	mouse_x,d0
	move.w	#2,d1
	bsr.w	to_hex
	lea	sed_txt_mouse_x,a0
	bsr.w	print_at
	lea	sed_txt_mouse_y_value,a0
	move.w	mouse_y,d0
	move.w	#1,d1
	bsr.w	to_hex
	lea	sed_txt_mouse_y,a0
	bsr.w	print_at
	lea	sed_txt_key_code_value,a0
	move.b	key_scancode,d0
	move.b	d0,d1
	lsl.w	#8,d0
	cmpi.b	#1,text_edit_active
	bne.s	.skip1
	lea	ascii_table,a1
	bra.s	.skip2
.skip1:
	lea	key_code_table,a1
.skip2:
	move.b	0(a1,d1.w),d0
	move.w	#3,d1
	bsr.w	to_hex
	lea	sed_txt_key_code,a0
	bsr.w	print_at
	rts

;======================================================================
; VBL AND SONG TIMING
;======================================================================

; hdv_mediach replacement
mediach_handler:			; $05e64
	move.l	mediach_result,d0
	move.l	#0,mediach_result
	rts

mediach_result:			; $05e76
	dc.l	0

; etv_critic replacement: gives the error back to the caller, without the system's alert box.
; In: 4(sp) = error number (word), 6(sp) = drive (word). Out: d0 = error number (long)
critical_error_handler:			; $05e7a
	move.w	4(sp),d0
	ext.l	d0
	rts

; VBL: palette, start of the raster chain, song timing and the music player.
vbl_handler:			; $05e82
	movem.l	d0-d7/a0-a6,-(sp)
	movem.l	main_screen_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w
	move.b	#0,MFP_TBCR.w
	move.l	#raster_panel_1,VEC_TIMER_B.w
	move.b	#$a,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	move.l	selected_raster_table,raster_table_ptr
	cmpi.w	#WIN_EXCEPTION,active_window
	bne.s	.skip1
	cmpi.w	#WIN_SOUND_EDITOR,previous_window
	beq.s	.skip2
.skip1:
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	bne.s	vbl_common
.skip2:
	move.b	#0,MFP_TBCR.w
	move.l	#sed_raster_volume,VEC_TIMER_B.w
	move.b	#$10,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	move.b	#$10,sed_volume_lines_left
	move.b	#$20,sed_pitch_lines_left
	move.l	#sed_volume_colours,sed_volume_colour_ptr
	move.l	#sed_pitch_colours,sed_pitch_colour_ptr
	movem.l	sound_editor_palette,d0-d7
	movem.l	d0-d7,PALETTE_0.w

vbl_common:			; $05f22
	move.b	#1,vbl_flag
	tst.w	flash_colour
	beq.s	.skip1
	subi.w	#$111,flash_colour
	move.w	flash_colour,PALETTE_0.w
.skip1:
	tst.b	play_mode
	beq.s	.skip3
	tst.w	player_always_60hz
	bne.s	.is_60hz
	btst	#1,SHIFTER_SYNC.w
	bne.s	.skip2
.is_60hz:
	addi.w	#$d555,replay_60hz_counter
	bcs.s	.skip2
	bra.s	.skip3
.skip2:
	bsr.w	song_step
.skip3:
	move.b	channel_enable_mask,d0
	lea	song_data,a0
	lea	row_buffer,a1
	jsr	player_entry_play_row
	move.l	a0,voice_1_ptr
	move.l	a1,voice_2_ptr
	move.l	a2,voice_3_ptr
	move.l	a3,voice_4_ptr
	tst.b	disk_busy
	beq.w	.skip4
	bsr.w	hide_mouse
	bsr.w	update_mouse
.skip4:
	movem.l	(sp)+,d0-d7/a0-a6
	rte

; Advance the song one VBL. Fetches a new row to row_buffer when it is time.
song_step:			; $05faa
	cmpi.b	#PLAY_SONG_START,play_mode
	bne.s	.skip1
	lea	song_data,a1
	adda.l	SONG_STATE(a1),a1
	subq.b	#1,play_mode
	move.b	ST_SPEED(a1),ST_TICKS(a1)
	bra.s	.skip3
.skip1:
	lea	song_data,a1
	adda.l	SONG_STATE(a1),a1
	subq.b	#1,ST_TICKS(a1)
	bne.w	.exit
	move.b	ST_SPEED(a1),ST_TICKS(a1)
	addq.b	#1,ST_ROW(a1)
	cmpi.b	#$3f,ST_ROW(a1)
	ble.s	.skip3
	move.b	#0,ST_ROW(a1)
	cmpi.b	#PLAY_PATTERN,play_mode
	beq.s	.skip2
	addq.b	#1,ST_POSITION(a1)
	st	position_needs_redraw
	move.b	#1,position_changed
.skip2:
	move.b	0(a1),d0
	cmp.b	1(a1),d0
	bne.s	.skip3
	move.b	2(a1),0(a1)
	move.b	#1,position_changed
.skip3:
	lea	row_buffer,a0
	moveq	#0,d1
	move.b	5(a1),d1
	mulu.w	#ROW_SIZE,d1
	lea	song_data,a2
	adda.l	SONG_PATTERNS(a2),a2
	adda.l	d1,a2
	moveq	#0,d1
	move.b	0(a1),d1
	lea	song_data,a3
	adda.l	SONG_ORDER(a3),a3
	move.b	0(a3,d1.w),d1
	mulu.w	#PATTERN_SIZE,d1
	adda.l	d1,a2
	cmpi.b	#$ff,(a0)
	bne.s	.skip4
	move.b	0(a2),0(a0)
	move.b	1(a2),1(a0)
	move.b	2(a2),2(a0)
	move.b	3(a2),3(a0)
.skip4:
	cmpi.b	#$ff,4(a0)
	bne.s	.skip5
	move.b	4(a2),4(a0)
	move.b	5(a2),5(a0)
	move.b	6(a2),6(a0)
	move.b	7(a2),7(a0)
.skip5:
	cmpi.b	#$ff,8(a0)
	bne.s	.skip6
	move.b	8(a2),8(a0)
	move.b	9(a2),9(a0)
	move.b	$a(a2),$a(a0)
	move.b	$b(a2),$b(a0)
.skip6:
	cmpi.b	#0,$c(a0)
	bne.s	.skip7
	move.b	$c(a2),$c(a0)
.skip7:
	st	channel_1_trigger
	st	channel_2_trigger
	st	channel_3_trigger
	st	channel_4_trigger
.exit:
	rts

channel_1_trigger:			; $060e6
	dc.b	0

channel_2_trigger:			; $060e7
	dc.b	0

channel_3_trigger:			; $060e8
	dc.b	0

channel_4_trigger:			; $060e9
	dc.b	0

replay_60hz_counter:			; $060ea
	dc.w	0

unused_get_current_row:			; $060ec
	lea	row_buffer,a0
	moveq	#0,d1
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	ST_ROW(a0),d1
	mulu.w	#ROW_SIZE,d1
	lea	song_data,a2
	adda.l	SONG_PATTERNS(a2),a2
	adda.l	d1,a2
	moveq	#0,d1
	move.b	ST_POSITION(a0),d1
	lea	song_data,a0
	adda.l	SONG_ORDER(a0),a0
	move.b	0(a3,d1.w),d1
	mulu.w	#PATTERN_SIZE,d1
	adda.l	d1,a2
	rts

;======================================================================
; RASTERS (TIMER B)
;======================================================================

; Timer B raster chain: each handler sets colours and installs the next one.
raster_panel_1:			; $0612e
	move.b	#0,MFP_TBCR.w
	move.w	#$700,PALETTE_1.w
	move.w	#$300,PALETTE_4.w
	move.w	#$500,PALETTE_5.w
	move.l	#raster_panel_2,VEC_TIMER_B.w
	move.b	#$21,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

raster_panel_2:			; $06162
	move.b	#0,MFP_TBCR.w
	move.w	#$77,PALETTE_9.w
	move.w	#$55,PALETTE_11.w
	move.w	#$33,PALETTE_13.w
	move.l	#raster_panel_3,VEC_TIMER_B.w
	move.b	#$4c,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

raster_panel_3:			; $06196
	move.b	#0,MFP_TBCR.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$5500770,PALETTE_4.w
	move.w	#$330,PALETTE_1.w
	move.l	#raster_panel_4,VEC_TIMER_B.w
	move.b	#$c,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

raster_panel_4:			; $061de
	move.b	#0,MFP_TBCR.w
	move.w	#$300,PALETTE_4.w
	move.l	#raster_pattern_top,VEC_TIMER_B.w
	move.b	#1,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

; Remember the background colour and start the raster bars over the pattern.
raster_pattern_top:			; $06206
	move.b	#0,MFP_TBCR.w
	move.w	PALETTE_0.w,saved_background_colour
	move.l	first_raster_bar_handler,VEC_TIMER_B.w
	move.b	#1,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_1:			; $06230
	move.b	#0,MFP_TBCR.w
	move.l	#$2000330,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$2000321,PALETTE_4.w
	move.l	#st_raster_bar_2,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_2:			; $0627a
	move.b	#0,MFP_TBCR.w
	move.l	#$3000440,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$3000431,PALETTE_4.w
	move.l	#st_raster_bar_3,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_3:			; $062c4
	move.b	#0,MFP_TBCR.w
	move.l	#$4000550,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$4000541,PALETTE_4.w
	move.l	#st_raster_bar_4,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_4:			; $0630e
	move.b	#0,MFP_TBCR.w
	move.l	#$5000660,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$5000651,PALETTE_4.w
	move.l	#st_raster_bar_5,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_5:			; $06358
	move.b	#0,MFP_TBCR.w
	move.l	#$6000770,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$6000761,PALETTE_4.w
	move.l	#st_raster_bar_6,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_6:			; $063a2
	move.b	#0,MFP_TBCR.w
	move.l	#$5000660,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$5000651,PALETTE_4.w
	move.l	#st_raster_bar_7,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_7:			; $063ec
	move.b	#0,MFP_TBCR.w
	move.l	#$4000550,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$4000541,PALETTE_4.w
	move.l	#st_raster_bar_8,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_8:			; $06436
	move.b	#0,MFP_TBCR.w
	move.l	#$3000440,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$3000431,PALETTE_4.w
	move.l	#st_raster_bar_9,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_bar_9:			; $06480
	move.b	#0,MFP_TBCR.w
	move.l	#$2000330,PALETTE_0.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	move.l	#$2000321,PALETTE_4.w
	move.l	#st_raster_pattern_end,VEC_TIMER_B.w
	move.b	#7,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

st_raster_pattern_end:			; $064ca
	move.b	#0,MFP_TBCR.w
	move.w	saved_background_colour,PALETTE_0.w
	move.w	#$770,PALETTE_1.w
	move.l	#$750,PALETTE_4.w
	move.l	#$7770777,PALETTE_8.w
	move.l	#$5550555,PALETTE_10.w
	move.l	#$3330333,PALETTE_12.w
	tst.b	border_on
	bne.s	.skip
	move.b	#$ff,MFP_TBDR.w
	move.b	#0,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte
.skip:
	move.l	#raster_open_lower_border,VEC_TIMER_B.w
	move.b	#3,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

border_on:			; $06536
	dc.w	0

; Opens the lower border by switching 50/60 Hz at the right scanline.
raster_open_lower_border:			; $06538
	move.l	a6,-(sp)
	move.l	d7,-(sp)
	lea	MFP_TBDR.w,a6
	move.b	(a6),d7
.repeat:
	cmp.b	(a6),d7
	beq.s	.repeat
	bchg	#1,SHIFTER_SYNC.w
	nop
	nop
	nop
	nop
	moveq	#1,d7
.loop:
	nop
	dbra	d7,.loop
	bchg	#1,SHIFTER_SYNC.w
	clr.b	MFP_TBCR.w
	move.l	(sp)+,d7
	move.l	(sp)+,a6
	move.w	#$666,PALETTE_1.w
	move.l	#$4440222,PALETTE_2.w
	move.l	#$3300440,PALETTE_4.w
	move.l	#$5500660,PALETTE_6.w
	move.l	#$7770071,PALETTE_8.w
	move.l	#$5550050,PALETTE_10.w
	move.l	#$3330030,PALETTE_12.w
	move.l	#$1110fff,PALETTE_14.w
	rte

saved_background_colour:			; $065aa
	dc.w	0

; Raster bars for STE/TT, driven by a table (10 bytes per entry).
ste_raster_bars:			; $065ac
	pea	(a0)
	move.l	raster_table_ptr,a0
	move.l	(a0),PALETTE_0.w
	move.l	4(a0),PALETTE_4.w
	move.b	#0,MFP_TBCR.w
	move.b	9(a0),MFP_TBDR.w
	tst.w	$a(a0)
	bmi.s	.skip
	move.l	(sp)+,a0
	addi.l	#$a,raster_table_ptr
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte
.skip:
	move.l	(sp)+,a0
	move.l	#ste_raster_pattern_end,VEC_TIMER_B.w
	move.b	#2,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

ste_raster_pattern_end:			; $06608
	move.w	saved_background_colour,PALETTE_0.w
	move.b	#0,MFP_TBCR.w
	tst.b	border_on
	bne.s	.skip
	move.b	#$ff,MFP_TBDR.w
	move.b	#0,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte
.skip:
	move.l	#raster_open_lower_border,VEC_TIMER_B.w
	move.b	#3,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

unused_white_background:			; $0664e
	move.w	#$ffff,PALETTE_0.w
	rte

raster_table_list:			; $06656
	dc.l	raster_table_1
	dc.l	raster_table_2
	dc.l	raster_table_3
	dc.l	raster_table_4
	dc.w	$ffff,$ffff

raster_table_index:			; $0666a
	dc.w	0

selected_raster_table:			; $0666c
	dc.l	raster_table_1

raster_table_ptr:			; $06670
	dc.w	$0000,$0000,$0200,$0002,$0a00,$0003,$0300,$0004
	dc.w	$0b00,$0003,$0400,$0004,$0c00,$0003,$0500,$0004
	dc.w	$0d00,$0003,$0600,$0004,$0700,$0003,$0600,$0004
	dc.w	$0d00,$0003,$0500,$0004,$0c00,$0003,$0400,$0004
	dc.w	$0b00,$0003,$0300,$0004,$0a00,$0003,$0200,$0002
	dc.w	$ffff,$ffff,$0fff,$0002,$000f,$0003,$0fff,$0004
	dc.w	$000f,$0003,$0fff,$0004,$000f,$0003,$0fff,$0004
	dc.w	$000f,$0003,$0fff,$0004,$000f,$0003,$0fff,$0004
	dc.w	$000f,$0003,$0fff,$0004,$000f,$0003,$0fff,$0004
	dc.w	$000f,$0003,$0fff,$0004,$000f,$0003,$0fff,$0002
	dc.w	$ffff,$ffff

raster_table_1:			; $06714
	dc.w	$0200,$0220,$0200,$0290,$0002,$0a00,$0aa0,$0a00
	dc.w	$0a20,$0003,$0300,$0330,$0300,$03a0,$0004,$0b00
	dc.w	$0bb0,$0b00,$0b30,$0003,$0400,$0440,$0400,$04b0
	dc.w	$0004,$0c00,$0cc0,$0c00,$0c40,$0003,$0500,$0550
	dc.w	$0500,$05c0,$0004,$0d00,$0dd0,$0d00,$0d50,$0003
	dc.w	$0600,$0660,$0600,$06d0,$0004,$0e00,$0ee0,$0700
	dc.w	$0e60,$0003,$0600,$0660,$0600,$06d0,$0004,$0d00
	dc.w	$0dd0,$0d00,$0d50,$0003,$0500,$0550,$0500,$05c0
	dc.w	$0004,$0c00,$0cc0,$0c00,$0c40,$0003,$0400,$0440
	dc.w	$0400,$04b0,$0004,$0b00,$0bb0,$0b00,$0b30,$0003
	dc.w	$0300,$0330,$0300,$03a0,$0004,$0a00,$0aa0,$0a00
	dc.w	$0a20,$0003,$0200,$0220,$0200,$0290,$0002,$ffff

raster_table_3:			; $067d4
	dc.w	$0020,$0222,$0020,$0222,$0002,$00a0,$0aaa,$00a0
	dc.w	$0aaa,$0003,$0030,$0333,$0030,$0333,$0004,$00b0
	dc.w	$0bbb,$00b0,$0bbb,$0003,$0040,$0444,$0040,$0444
	dc.w	$0004,$00c0,$0ccc,$00c0,$0ccc,$0003,$0050,$0555
	dc.w	$0050,$0555,$0004,$00d0,$0ddd,$00d0,$0ddd,$0003
	dc.w	$0060,$0666,$0060,$0666,$0004,$00e0,$0eee,$0070
	dc.w	$0eee,$0003,$0060,$0666,$0060,$0666,$0004,$00d0
	dc.w	$0ddd,$00d0,$0ddd,$0003,$0050,$0555,$0050,$0555
	dc.w	$0004,$00c0,$0ccc,$00c0,$0ccc,$0003,$0040,$0444
	dc.w	$0040,$0444,$0004,$00b0,$0bbb,$00b0,$0bbb,$0003
	dc.w	$0030,$0333,$0030,$0333,$0004,$00a0,$0aaa,$00a0
	dc.w	$0aaa,$0003,$0020,$0222,$0020,$0222,$0002,$ffff

raster_table_4:			; $06894
	dc.w	$0000,$0770,$0000,$0660,$0002,$0000,$0770,$0000
	dc.w	$0660,$0003,$0000,$0770,$0000,$0660,$0004,$0000
	dc.w	$0770,$0000,$0660,$0003,$0000,$0770,$0000,$0660
	dc.w	$0004,$0000,$0770,$0000,$0660,$0003,$0000,$0770
	dc.w	$0000,$0660,$0004,$0000,$0770,$0000,$0660,$0003
	dc.w	$0000,$0770,$0000,$0660,$0004,$0000,$0770,$0000
	dc.w	$0660,$0003,$0000,$0770,$0000,$0660,$0004,$0000
	dc.w	$0770,$0000,$0660,$0003,$0000,$0770,$0000,$0660
	dc.w	$0004,$0000,$0770,$0000,$0660,$0003,$0000,$0770
	dc.w	$0000,$0660,$0004,$0000,$0770,$0000,$0660,$0003
	dc.w	$0000,$0770,$0000,$0660,$0004,$0000,$0770,$0000
	dc.w	$0660,$0003,$0000,$0770,$0000,$0660,$0002,$ffff

raster_table_2:			; $06954
	dc.w	$0002,$0220,$0002,$0290,$0002,$000a,$0aa0,$000a
	dc.w	$0a20,$0003,$0003,$0330,$0003,$03a0,$0004,$000b
	dc.w	$0bb0,$000b,$0b30,$0003,$0004,$0440,$0004,$04b0
	dc.w	$0004,$000c,$0cc0,$000c,$0c40,$0003,$0005,$0550
	dc.w	$0005,$05c0,$0004,$000d,$0dd0,$000d,$0d50,$0003
	dc.w	$0006,$0660,$0006,$06d0,$0004,$000e,$0ee0,$0007
	dc.w	$0e60,$0003,$0006,$0660,$0006,$06d0,$0004,$000d
	dc.w	$0dd0,$000d,$0d50,$0003,$0005,$0550,$0005,$05c0
	dc.w	$0004,$000c,$0cc0,$000c,$0c40,$0003,$0004,$0440
	dc.w	$0004,$04b0,$0004,$000b,$0bb0,$000b,$0b30,$0003
	dc.w	$0003,$0330,$0003,$03a0,$0004,$000a,$0aa0,$000a
	dc.w	$0a20,$0003,$0002,$0220,$0002,$0290,$0002,$ffff

sed_raster_volume:			; $06a14
	move.b	#0,MFP_TBCR.w
	pea	(a0)
	move.l	sed_volume_colour_ptr,a0
	move.w	(a0)+,PALETTE_4.w
	move.l	a0,sed_volume_colour_ptr
	move.l	(sp)+,a0
	subq.b	#1,sed_volume_lines_left
	beq.s	.skip
	move.b	#4,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte
.skip:
	move.l	#sed_raster_pitch,VEC_TIMER_B.w
	move.b	#$f,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

sed_raster_pitch:			; $06a66
	move.b	#0,MFP_TBCR.w
	pea	(a0)
	move.l	sed_pitch_colour_ptr,a0
	move.w	(a0)+,PALETTE_4.w
	move.l	a0,sed_pitch_colour_ptr
	move.l	(sp)+,a0
	subq.b	#1,sed_pitch_lines_left
	beq.s	.skip
	move.b	#2,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte
.skip:
	move.l	#sed_raster_end,VEC_TIMER_B.w
	move.b	#$2b,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

sed_raster_end:			; $06ab8
	move.b	#0,MFP_TBCR.w
	tst.b	border_on
	bne.s	.skip
	move.b	#$ff,MFP_TBDR.w
	move.b	#0,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte
.skip:
	move.l	#raster_open_lower_border,VEC_TIMER_B.w
	move.b	#3,MFP_TBDR.w
	move.b	#8,MFP_TBCR.w
	andi.b	#$fe,MFP_ISRA.w
	rte

sed_volume_colour_ptr:			; $06af6
	dc.l	0

sed_pitch_colour_ptr:			; $06afa
	dc.l	0

sed_volume_lines_left:			; $06afe
	dc.b	0

sed_pitch_lines_left:			; $06aff
	dc.b	0

sed_volume_colours:			; $06b00
	dc.w	$000f,$0007,$000e,$0006,$000d,$0005,$000c,$0004
	dc.w	$000b,$0003,$000a,$0002,$0009,$0001,$0008,$0000

sed_pitch_colours:			; $06b20
	dc.w	$0000,$0000,$0800,$0100,$0900,$0200,$0a00,$0300
	dc.w	$0b00,$0400,$0c00,$0500,$0d00,$0600,$0e00,$0700
	dc.w	$0f00,$0f00,$0700,$0e00,$0e00,$0600,$0d00,$0500
	dc.w	$0c00,$0400,$0b00,$0300,$0a00,$0200,$0900,$0100
	dc.w	$0800,$0000

;======================================================================
; PRE-SHIFTING OF MOUSE POINTERS
;======================================================================

; Pre-shift the mouse pointers 16 steps.
preshift_mouse_pointers:			; $06b64
	lea	gfx_arrow,a0
	lea	arrow_gfx,a1
	move.l	a0,a2
	bsr.w	preshift_gfx
	lea	gfx_arrow_mask,a0
	lea	arrow_mask,a1
	move.l	a0,a2
	bsr.w	preshift_mask
	lea	gfx_arrow_right_edge,a0
	lea	arrow_gfx_right_edge,a1
	move.l	a0,a2
	bsr.w	preshift_gfx_right_edge
	lea	gfx_arrow_mask_right_edge,a0
	lea	arrow_mask_right_edge,a1
	move.l	a0,a2
	bsr.w	preshift_mask_right_edge
	lea	gfx_disk,a0
	move.l	a0,a2
	lea	disk_gfx,a1
	bsr.w	preshift_gfx
	lea	gfx_disk_mask,a0
	lea	disk_mask,a1
	move.l	a0,a2
	bsr.w	preshift_mask
	lea	gfx_disk_right_edge,a0
	lea	disk_gfx_right_edge,a1
	move.l	a0,a2
	bsr.w	preshift_gfx_right_edge
	lea	gfx_disk_mask_right_edge,a0
	lea	disk_mask_right_edge,a1
	move.l	a0,a2
	bsr.w	preshift_mask_right_edge
	rts

preshift_gfx:			; $06bf6
	moveq	#$f,d7
.loop1:
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop1
	moveq	#$e,d6
.loop2:
	move.l	a2,a0
	moveq	#$f,d7
.loop3:
	move.w	#0,ccr
	lsr.w	0(a0)
	roxr.w	8(a0)
	lsr.w	2(a0)
	roxr.w	$a(a0)
	lsr.w	4(a0)
	roxr.w	$c(a0)
	lsr.w	6(a0)
	roxr.w	$e(a0)
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop3
	dbra	d6,.loop2
	rts

preshift_mask:			; $06c58
	moveq	#$f,d7
.loop1:
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop1
	moveq	#$e,d6
.loop2:
	move.l	a2,a0
	moveq	#$f,d7
.loop3:
	move.w	#$ff,ccr
	roxr.w	0(a0)
	roxr.w	8(a0)
	ori.w	#1,sr
	roxr.w	2(a0)
	roxr.w	$a(a0)
	ori.w	#1,sr
	roxr.w	4(a0)
	roxr.w	$c(a0)
	ori.w	#1,sr
	roxr.w	6(a0)
	roxr.w	$e(a0)
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop3
	dbra	d6,.loop2
	rts

preshift_gfx_right_edge:			; $06cc6
	moveq	#$f,d7
.loop1:
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop1
	moveq	#$e,d6
.loop2:
	move.l	a2,a0
	moveq	#$f,d7
.loop3:
	move.w	#0,ccr
	lsr.w	0(a0)
	lsr.w	2(a0)
	lsr.w	4(a0)
	lsr.w	6(a0)
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop3
	dbra	d6,.loop2
	rts

preshift_mask_right_edge:			; $06d18
	moveq	#$f,d7
.loop1:
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop1
	moveq	#$e,d6
.loop2:
	move.l	a2,a0
	moveq	#$f,d7
.loop3:
	move.w	#$ff,ccr
	roxr.w	0(a0)
	move.w	#$ff,ccr
	roxr.w	2(a0)
	move.w	#$ff,ccr
	roxr.w	4(a0)
	move.w	#$ff,ccr
	roxr.w	6(a0)
	movem.l	(a0),d0-d3
	movem.l	d0-d3,(a1)
	adda.l	#SCREEN_LINE,a0
	adda.l	#$10,a1
	dbra	d7,.loop3
	dbra	d6,.loop2
	rts

;======================================================================
; WINDOW DRAWING
;======================================================================

; Open a window. In: d0/d1 = position, d2/d3 = size, a0 = text
open_window_with_text:			; $06d76
	move.w	d0,d5
	add.w	d5,d5
	addq.w	#1,d5
	move.w	d5,text_column
	move.w	d5,window_text_column
	move.w	d1,text_row
	addq.w	#6,text_row
	move.w	text_row,window_text_row
	move.l	screen_address,a2
	lsl.w	#3,d0
	adda.l	d0,a2
	mulu.w	#SCREEN_LINE,d1
	adda.l	d1,a2
	move.l	a2,a3
	tst.b	window_redraw_only
	bne.s	.skip1
	move.l	a2,window_screen_addr
	move.w	d2,window_width
	move.w	d3,window_height
.skip1:
	tst.b	window_redraw_only
	bne.s	.skip2
	bsr.w	save_window_background
.skip2:
	bsr.s	draw_window_top
	adda.l	#$4f8,a3
	move.l	d2,d5
	lsl.w	#3,d5
	suba.l	d5,a3
	bsr.s	draw_window_body
	bsr.w	draw_window_button_gap
	adda.l	#$4f8,a3
	move.l	d2,d5
	lsl.w	#3,d5
	suba.l	d5,a3
	bsr.w	draw_window_bottom
	bsr.w	print_window_text
	rts

draw_window_top:			; $06e00
	lea	gfx_win_top_left,a4
	bsr.w	draw_window_tile_8
	move.w	d2,d5
	subq.w	#2,d5
.loop:
	lea	gfx_win_top,a4
	bsr.w	draw_window_tile_8
	dbra	d5,.loop
	lea	gfx_win_top_right,a4
	bsr.w	draw_window_tile_8
	rts

draw_window_body:			; $06e28
	sub.w	#3,d3
.loop1:
	lea	gfx_win_left,a4
	bsr.w	draw_window_tile_8
	move.w	d2,d5
	subq.w	#2,d5
.loop2:
	lea	gfx_win_middle,a4
	bsr.w	draw_window_tile_8
	dbra	d5,.loop2
	lea	gfx_win_right,a4
	bsr.w	draw_window_tile_8
	adda.l	#$4f8,a3
	move.l	d2,d5
	lsl.w	#3,d5
	suba.l	d5,a3
	dbra	d3,.loop1
	rts

draw_window_button_gap:			; $06e64
	lea	gfx_win_left,a4
	bsr.w	draw_window_tile_8
	move.w	d2,d5
	subq.w	#5,d5
	lsr.w	#1,d5
	btst	#0,d2
	beq.s	.loop1
	sub.b	#1,d5
.loop1:
	lea	gfx_win_middle,a4
	bsr.w	draw_window_tile_8
	dbra	d5,.loop1
	lea	gfx_win_middle,a4
	bsr.w	draw_window_tile_8
	lea	gfx_win_middle,a4
	bsr.w	draw_window_tile_8
	lea	gfx_win_middle,a4
	bsr.w	draw_window_tile_8
	move.w	d2,d5
	subq.w	#5,d5
	lsr.w	#1,d5
.loop2:
	lea	gfx_win_middle,a4
	bsr.w	draw_window_tile_8
	dbra	d5,.loop2
	lea	gfx_win_right,a4
	bsr.w	draw_window_tile_8
	rts

draw_window_bottom:			; $06eca
	lea	gfx_win_bottom_left,a4
	bsr.w	draw_window_tile_20
	move.w	d2,d5
	subq.w	#5,d5
	lsr.w	#1,d5
	btst	#0,d2
	beq.s	.loop1
	sub.b	#1,d5
.loop1:
	lea	gfx_win_bottom,a4
	bsr.w	draw_window_tile_20
	dbra	d5,.loop1
	lea	gfx_win_ok_left,a4
	bsr.w	draw_window_tile_20
	lea	gfx_win_ok_middle,a4
	bsr.w	draw_window_tile_20
	lea	gfx_win_ok_right,a4
	bsr.w	draw_window_tile_20
	move.w	d2,d5
	subq.w	#5,d5
	lsr.w	#1,d5
.loop2:
	lea	gfx_win_bottom,a4
	bsr.w	draw_window_tile_20
	dbra	d5,.loop2
	lea	gfx_win_bottom_right,a4
	bsr.w	draw_window_tile_20
	rts

draw_window_tile_8:			; $06f30
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	suba.l	#$500,a3
	adda.l	#8,a3
	rts

draw_window_tile_20:			; $06fde
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	movem.l	(a4),d6-d7
	movem.l	d6-d7,(a3)
	adda.l	#SCREEN_LINE,a3
	adda.l	#SCREEN_LINE,a4
	suba.l	#$be0,a3
	adda.l	#8,a3
	rts

restore_window_background:			; $07168
	moveq	#0,d0
	moveq	#0,d1
	move.l	window_screen_addr,a1
	move.w	window_width,d0
	move.w	window_height,d1
	addq.w	#3,d1
	lsl.w	#3,d1
	lea	screen_backup_buffer,a0
.loop1:
	move.w	d0,d2
	move.l	a1,a2
.loop2:
	movem.l	(a0)+,d6-d7
	movem.l	d6-d7,(a1)
	addq.l	#8,a1
	dbra	d2,.loop2
	move.l	a2,a1
	adda.l	#SCREEN_LINE,a1
	dbra	d1,.loop1
	rts

save_window_background:			; $071a8
	movem.l	d0-d4/a0-a2,-(sp)
	moveq	#0,d0
	moveq	#0,d1
	move.l	window_screen_addr,a1
	move.w	window_width,d0
	move.w	window_height,d1
	addq.w	#3,d1
	lsl.w	#3,d1
	lea	screen_backup_buffer,a0
.loop1:
	move.w	d0,d2
	move.l	a1,a2
.loop2:
	movem.l	(a1)+,d3-d4
	movem.l	d3-d4,(a0)
	addq.l	#8,a0
	dbra	d2,.loop2
	move.l	a2,a1
	adda.l	#SCREEN_LINE,a1
	dbra	d1,.loop1
	movem.l	(sp)+,d0-d4/a0-a2
	rts

;======================================================================
; TEXT OUTPUT
;======================================================================

draw_text_cursor:			; $071f0
	moveq	#0,d0
	moveq	#0,d1
	move.l	screen_address,a1
	move.b	edit_cursor_column,d0
	move.b	d0,d1
	bclr	#0,d0
	add.w	d0,d0
	add.w	d0,d0
	btst	#0,d1
	beq.s	.skip1
	addq.w	#1,d0
.skip1:
	adda.l	d0,a1
	moveq	#0,d0
	move.b	edit_cursor_line,d0
	add.w	d0,d0
	lea	screen_line_offsets,a2
	move.w	0(a2,d0.w),d0
	adda.l	d0,a1
	tst.b	text_cursor_drawn
	beq.s	.skip2
	move.l	text_cursor_addr,a0
	move.b	#0,0(a0)
	move.b	#0,$a0(a0)
	move.b	#0,$140(a0)
	move.b	#0,$1e0(a0)
	move.b	#0,$280(a0)
	move.b	#0,$320(a0)
.skip2:
	move.l	a1,text_cursor_addr
	move.b	#$ff,0(a1)
	move.b	#$ff,$a0(a1)
	move.b	#$ff,$140(a1)
	move.b	#$ff,$1e0(a1)
	move.b	#$ff,$280(a1)
	move.b	#$ff,$320(a1)
	st	text_cursor_drawn
	rts

erase_text_cursor:			; $0728e
	move.l	text_cursor_addr,a0
	move.b	#0,0(a0)
	move.b	#0,$a0(a0)
	move.b	#0,$140(a0)
	move.b	#0,$1e0(a0)
	move.b	#0,$280(a0)
	move.b	#0,$320(a0)
	sf	text_cursor_drawn
	rts

text_cursor_drawn:			; $072c0
	dc.w	0

print_at_hiding_mouse:			; $072c2
	move.b	mouse_visible,saved_mouse_visible
	movem.l	d0/a0,-(sp)
	bsr.w	hide_mouse
	movem.l	(sp)+,d0/a0
	bsr.w	print_at
	bsr.w	save_mouse_background
	bsr.w	draw_mouse
	rts

; Print a text on the screen. In: a0 = column.b, line.b, characters, 0
print_at:			; $072e6
	moveq	#0,d0
	moveq	#0,d1
	move.l	screen_address,a1
	addq.l	#4,a1
	move.b	(a0)+,d0
	move.b	d0,d1
	bclr	#0,d0
	add.w	d0,d0
	add.w	d0,d0
	btst	#0,d1
	beq.s	.skip
	addq.w	#1,d0
.skip:
	adda.l	d0,a1
	moveq	#0,d0
	move.b	(a0)+,d0
	add.w	d0,d0
	lea	screen_line_offsets,a2
	move.w	0(a2,d0.w),d0
	adda.l	d0,a1

; Print characters. In: a0 = text, a1 = screen address, d1 = column
print_chars:			; $0731a
	moveq	#0,d0
	move.b	(a0)+,d0
	beq.s	.exit
	add.w	d0,d0
	lea	font_char_offsets,a2
	move.w	0(a2,d0.w),d0
	lea	gfx_font,a2
	adda.l	d0,a2
	move.b	(a2),(a1)
	move.b	$a0(a2),$a0(a1)
	move.b	$140(a2),$140(a1)
	move.b	$1e0(a2),$1e0(a1)
	move.b	$280(a2),$280(a1)
	move.b	$320(a2),$320(a1)
	btst	#0,d1
	beq.s	.skip
	addq.l	#6,a1
.skip:
	addq.l	#1,a1
	addq.l	#1,d1
	bra.s	print_chars
.exit:
	rts

print_pattern_line:			; $07364
	moveq	#0,d0
	moveq	#0,d1
	move.l	screen_address,a1
	move.b	(a0)+,d0
	move.b	d0,d1
	bclr	#0,d0
	add.w	d0,d0
	add.w	d0,d0
	btst	#0,d1
	beq.s	.skip1
	addq.w	#1,d0
.skip1:
	adda.l	d0,a1
	moveq	#0,d0
	move.b	(a0)+,d0
	add.w	d0,d0
	lea	screen_line_offsets,a2
	move.w	0(a2,d0.w),d0
	adda.l	d0,a1
.repeat:
	moveq	#0,d0
	move.b	(a0)+,d0
	beq.s	.exit
	add.w	d0,d0
	lea	font_char_offsets,a2
	move.w	0(a2,d0.w),d0
	lea	gfx_font,a2
	adda.l	d0,a2
	move.b	(a2),(a1)
	move.b	$a0(a2),$a0(a1)
	move.b	$140(a2),$140(a1)
	move.b	$1e0(a2),$1e0(a1)
	move.b	$280(a2),$280(a1)
	btst	#0,d1
	beq.s	.skip2
	addq.l	#6,a1
.skip2:
	addq.l	#1,a1
	addq.l	#1,d1
	bra.s	.repeat
.exit:
	rts

reprint_window_text:			; $073da
	move.w	window_text_column,text_column
	move.w	window_text_row,text_row

; Print a window text. 1 = new line, 0 = end
print_window_text:			; $073ee
	moveq	#0,d0
	moveq	#0,d1
.repeat1:
	move.l	screen_address,a1
	move.w	text_column,d0
	move.w	text_row,d1
	move.b	d0,d2
	bclr	#0,d0
	add.w	d0,d0
	add.w	d0,d0
	btst	#0,d2
	beq.s	.skip1
	addq.w	#1,d0
.skip1:
	adda.l	d0,a1
	add.w	d1,d1
	lea	screen_line_offsets,a2
	move.w	0(a2,d1.w),d1
	adda.l	d1,a1
	adda.l	#$280,a1
.repeat2:
	moveq	#0,d0
	move.b	(a0)+,d0
	beq.s	.exit
	cmp.b	#1,d0
	bne.s	.skip2
	addq.w	#8,text_row
	bra.s	.repeat1
.skip2:
	add.w	d0,d0
	lea	font_char_offsets,a2
	move.w	0(a2,d0.w),d0
	lea	gfx_font,a2
	adda.l	d0,a2
	move.b	(a2),(a1)
	move.b	$a0(a2),$a0(a1)
	move.b	$140(a2),$140(a1)
	move.b	$1e0(a2),$1e0(a1)
	move.b	$280(a2),$280(a1)
	move.b	$320(a2),$320(a1)
	move.b	6(a2),6(a1)
	move.b	$a6(a2),$a6(a1)
	move.b	$146(a2),$146(a1)
	move.b	$1e6(a2),$1e6(a1)
	move.b	$286(a2),$286(a1)
	move.b	$326(a2),$326(a1)
	btst	#0,d2
	beq.s	.skip3
	addq.l	#6,a1
.skip3:
	addq.l	#1,a1
	addq.l	#1,d2
	bra.s	.repeat2
.exit:
	rts

;======================================================================
; TEXT FIELD EDITING
;======================================================================

; Handle one key in a text field. In: d0 = key code
edit_text_key:			; $074a8
	cmp.b	#1,d0
	beq.w	edit_cursor_end
	cmp.b	#2,d0
	beq.w	edit_cursor_right
	cmp.b	#3,d0
	beq.w	edit_cursor_home
	cmp.b	#4,d0
	beq.w	edit_cursor_left
	cmp.b	#5,d0
	beq.w	edit_insert_space
	cmp.b	#6,d0
	beq.w	edit_undo
	cmp.b	#8,d0
	beq.w	edit_backspace
	cmp.b	#9,d0
	beq.w	edit_key_done
	cmp.b	#$1b,d0
	beq.w	edit_clear_field
	cmp.b	#$7f,d0
	beq.w	edit_delete
	tst.b	edit_filename_mode
	beq.s	.skip
	cmpi.b	#$20,d0
	beq.w	edit_key_done
	cmp.b	#$2a,d0
	beq.w	edit_key_done
	cmpi.b	#$3f,d0
	beq.w	edit_key_done
	cmp.b	#$2e,d0
	beq.w	edit_key_done
.skip:
	bsr.w	edit_insert_char
	bsr.w	redraw_edit_field
	move.b	edit_max_index,d0
	cmp.b	edit_cursor_index,d0
	beq.s	edit_key_done
	addq.b	#1,edit_cursor_text
	addq.b	#1,edit_cursor_index
	addq.l	#1,edit_char_ptr
	addq.b	#1,edit_cursor_column

edit_key_done:			; $0754e
	rts

edit_backspace:			; $07550
	cmpi.b	#0,edit_cursor_index
	beq.s	edit_key_done
	move.b	edit_cursor_index,d0
	move.l	edit_char_ptr,a0
	move.l	a0,a1
	subq.l	#1,a0
.repeat:
	move.b	(a1)+,(a0)+
	addq.b	#1,d0
	cmp.b	edit_max_index,d0
	bls.s	.repeat
	move.b	#$20,(a0)
	bsr.w	redraw_edit_field
	subq.b	#1,edit_cursor_text
	subq.b	#1,edit_cursor_index
	subq.l	#1,edit_char_ptr
	subq.b	#1,edit_cursor_column
	bra.s	edit_key_done

edit_cursor_end:			; $07598
	tst.b	edit_filename_mode
	bne.s	.skip1
	move.b	edit_first_column,d0
	add.b	edit_max_index,d0
	move.b	d0,edit_cursor_column
	move.b	edit_max_index,edit_cursor_index
	move.l	edit_field_ptr,a0
	addq.l	#2,a0
	moveq	#0,d0
	move.b	edit_max_index,d0
	adda.l	d0,a0
	move.l	a0,edit_char_ptr
	bra.w	edit_key_done
.skip1:
	moveq	#0,d0
	moveq	#0,d1
	move.b	edit_max_index,d1
	move.l	edit_field_ptr,a0
	addq.l	#2,a0
.loop:
	addq.b	#1,d0
	cmpi.b	#$20,(a0)+
	beq.s	.skip2
	dbra	d1,.loop
.skip2:
	subq.b	#1,d0
	subq.w	#1,a0
	move.b	edit_first_column,d1
	add.b	d0,d1
	move.b	d1,edit_cursor_column
	move.b	d0,edit_cursor_index
	move.l	a0,edit_char_ptr
	bra.w	edit_key_done

edit_cursor_home:			; $07618
	move.b	edit_first_column,edit_cursor_column
	move.b	#0,edit_cursor_index
	move.l	edit_field_ptr,a0
	addq.l	#2,a0
	move.l	a0,edit_char_ptr
	bra.w	edit_key_done

edit_cursor_left:			; $0763c
	cmpi.b	#0,edit_cursor_index
	beq.w	edit_key_done
	subq.b	#1,edit_cursor_text
	subq.b	#1,edit_cursor_index
	subq.l	#1,edit_char_ptr
	subq.b	#1,edit_cursor_column
	bra.w	edit_key_done

edit_cursor_right:			; $07664
	move.b	edit_max_index,d0
	cmp.b	edit_cursor_index,d0
	beq.w	edit_key_done
	tst.b	edit_filename_mode
	beq.s	.skip
	move.l	edit_char_ptr,a0
	cmpi.b	#$20,(a0)
	beq.w	edit_key_done
.skip:
	addq.b	#1,edit_cursor_text
	addq.b	#1,edit_cursor_index
	addq.l	#1,edit_char_ptr
	addq.b	#1,edit_cursor_column
	bra.w	edit_key_done

edit_clear_field:			; $076a6
	moveq	#0,d0
	move.b	edit_max_index,d0
	move.l	edit_field_ptr,a0
	addq.l	#2,a0
.loop:
	move.b	#$20,(a0)+
	dbra	d0,.loop
	bsr.w	redraw_edit_field
	bra.w	edit_cursor_home

edit_delete:			; $076c6
	move.b	edit_cursor_index,d0
	move.l	edit_char_ptr,a0
	move.l	a0,a1
	addq.l	#1,a1
.repeat:
	move.b	(a1)+,(a0)+
	addq.b	#1,d0
	cmp.b	edit_max_index,d0
	bls.s	.repeat
	move.b	#$20,-1(a0)
	bsr.w	redraw_edit_field
	bra.w	edit_key_done

edit_insert_space:			; $076f0
	tst.b	edit_filename_mode
	bne.w	edit_key_done
	moveq	#0,d0
	move.b	edit_max_index,d0
	cmp.b	edit_cursor_index,d0
	beq.s	.skip
	sub.b	edit_cursor_index,d0
	move.l	edit_char_ptr,a0
	move.l	a0,a1
	adda.l	d0,a0
	subq.b	#1,d0
	adda.l	d0,a1
	addq.l	#1,a0
	addq.l	#1,a1
.loop:
	move.b	-(a1),-(a0)
	dbra	d0,.loop
.skip:
	move.l	edit_char_ptr,a0
	move.b	#$20,(a0)
	bsr.w	redraw_edit_field
	bra.w	edit_key_done

edit_insert_char:			; $0773a
	moveq	#0,d1
	move.b	edit_max_index,d1
	cmp.b	edit_cursor_index,d1
	beq.s	.skip
	sub.b	edit_cursor_index,d1
	move.l	edit_char_ptr,a0
	move.l	a0,a1
	adda.l	d1,a0
	subq.b	#1,d1
	adda.l	d1,a1
	addq.l	#1,a0
	addq.l	#1,a1
.loop:
	move.b	-(a1),-(a0)
	dbra	d1,.loop
.skip:
	move.l	edit_char_ptr,a0
	move.b	d0,(a0)
	rts

edit_undo:			; $07772
	lea	edit_undo_buffer,a0
	move.l	edit_field_ptr,a1
	addq.l	#2,a1
	moveq	#0,d0
	move.b	edit_max_index,d0
.loop:
	move.b	(a0)+,(a1)+
	dbra	d0,.loop
	bsr.w	redraw_edit_field
	tst.b	edit_filename_mode
	bne.w	edit_cursor_end
	bra.w	edit_key_done

redraw_edit_field:			; $077a0
	cmpi.w	#WIN_SOUND_EDITOR,active_window
	bne.s	.skip
	lea	sed_txt_name_position,a0
	bsr.w	print_at
	move.l	edit_field_ptr,a0
	addq.l	#2,a0
	bsr.w	print_chars
	bra.s	.exit
.skip:
	move.l	edit_field_ptr,a0
	bsr.w	print_at
.exit:
	rts

;======================================================================
; NUMBER CONVERSION AND INITIAL VALUES
;======================================================================

; Number to hex text. In: d0 = number, d1 = digits - 1, a0 = text
to_hex:			; $077ce
	lea	hex_digits,a1
.loop:
	move.b	d0,d2
	and.w	#$f,d2
	move.b	0(a1,d2.w),0(a0,d1.w)
	lsr.l	#4,d0
	dbra	d1,.loop
	rts

; Number to decimal text. In: d0 = number, d1 = 0 for one digit, else two
to_decimal:			; $077e8
	lea	decimal_digits,a1
	move.l	#$30303030,(a1)
.repeat1:
	cmp.w	#$3e8,d0
	blt.w	.repeat2
	addi.b	#1,0(a1)
	sub.w	#$3e8,d0
	bra.w	.repeat1
.repeat2:
	cmp.w	#$64,d0
	blt.w	.repeat3
	addi.b	#1,1(a1)
	sub.w	#$64,d0
	bra.w	.repeat2
.repeat3:
	cmp.w	#$a,d0
	blt.w	.skip1
	addi.b	#1,2(a1)
	sub.w	#$a,d0
	bra.w	.repeat3
.skip1:
	add.b	d0,3(a1)
	cmp.b	#0,d1
	bne.s	.skip2
	move.b	3(a1),(a0)
	rts
.skip2:
	move.b	2(a1),(a0)
	move.b	3(a1),1(a0)
	rts

decimal_digits:			; $07852
	dc.b	"0000"

; Reset song state, editor settings and the sound tables.
init_song_and_settings:			; $07856
	lea	song_data,a0
	adda.l	SONG_STATE(a0),a0
	move.b	#0,ST_POSITION(a0)
	move.b	#1,ST_LENGTH(a0)
	move.b	#0,ST_RESTART(a0)
	move.b	#4,ST_SPEED(a0)
	move.b	#1,ST_TICKS(a0)
	move.b	#0,ST_ROW(a0)
	lea	song_data,a1
	adda.l	SONG_ORDER(a1),a1
	move.w	#$ff,d0
.loop1:
	move.b	#0,(a1)+
	dbra	d0,.loop1
	move.b	#1,current_sound
	move.b	#$e,current_velocity
	move.b	#1,current_sample
	move.b	#1,current_step
	move.b	#0,current_fx
	lea	fx_data_values,a1
	move.b	#$47,(a1)+
	move.b	#2,(a1)+
	move.b	#2,(a1)+
	move.b	#0,(a1)+
	move.b	#$48,(a1)+
	move.b	#1,(a1)+
	move.b	#0,(a1)+
	move.b	#0,(a1)+
	move.b	#0,(a1)+
	move.b	#1,(a1)+
	move.b	#0,(a1)+
	move.b	#0,(a1)+
	move.b	#0,(a1)+
	move.b	#0,(a1)+
	move.b	#0,(a1)+
	move.b	#4,(a1)+
	move.b	#2,current_octave
	move.b	#$18,octave_note_offset
	move.b	#1,value_click_delay
	move.w	#1,key_repeat_timer
	move.w	#1,mouse_repeat_timer
	move.w	#$97,mouse_x
	move.w	#$5b,mouse_y
	lea	txt_default_filename,a0
	lea	txt_filename_chars,a1
	moveq	#7,d0
.loop2:
	move.b	(a0)+,(a1)+
	dbra	d0,.loop2
	lea	song_data,a0
	move.l	a0,a1
	adda.l	SONG_SOUNDS(a1),a1
	lea	song_sounds,a2
	suba.l	a0,a2
	move.w	#$1f,d0
.loop3:
	move.l	a2,(a1)+
	adda.l	#$4c,a2
	dbra	d0,.loop3
	move.l	#song_sounds,(a1)+
	move.l	a0,a1
	adda.l	$e(a1),a1
	lea	song_pitch_envs,a2
	suba.l	a0,a2
	move.w	#$20,d0
.loop4:
	move.l	a2,(a1)+
	adda.l	#$4a,a2
	dbra	d0,.loop4
	st	channel_1_trigger
	st	channel_2_trigger
	st	channel_3_trigger
	st	channel_4_trigger
	rts

	DATA

;======================================================================
; TEXTS
;======================================================================

txt_mouse_x:			; $079b6
	dc.b	$14,$7a,"X:"

txt_mouse_x_value:			; $079ba
	dc.b	"000",0

txt_mouse_y:			; $079be
	dc.b	$1e,$7a,"Y:"

txt_mouse_y_value:			; $079c2
	dc.b	"00",0

txt_key_timer:			; $079c5
	dc.b	$04,$7a

txt_key_timer_value:			; $079c7
	dc.b	"00",0,$d
	dc.b	"eB:  00",0

txt_key_code:			; $079d3
	dc.b	$0b,$7a,"C:"

txt_key_code_value:			; $079d7
	dc.b	"0000",0

sed_txt_mouse_x:			; $079dc
	dc.b	$05,$aa,"X:"

sed_txt_mouse_x_value:			; $079e0
	dc.b	"000",0

sed_txt_mouse_y:			; $079e4
	dc.b	$05,$b1,"Y:"

sed_txt_mouse_y_value:			; $079e8
	dc.b	"00",0

sed_txt_key_timer:			; $079eb
	dc.b	$07,$bf

sed_txt_key_timer_value:			; $079ed
	dc.b	"00",0

sed_txt_key_code:			; $079f0
	dc.b	$05,$b8,"C:"

sed_txt_key_code_value:			; $079f4
	dc.b	"0000",0

txt_position:			; $079f9
	dc.b	$23,$0d

txt_position_value:			; $079fb
	dc.b	"00",0

txt_pattern:			; $079fe
	dc.b	$23,$18

txt_pattern_value:			; $07a00
	dc.b	"00",0

txt_length:			; $07a03
	dc.b	$23,$23

txt_length_value:			; $07a05
	dc.b	"00",0

txt_restart:			; $07a08
	dc.b	$23,$2e

txt_restart_value:			; $07a0a
	dc.b	"00",0

txt_sound:			; $07a0d
	dc.b	$23,$39

txt_sound_value:			; $07a0f
	dc.b	"00",0

txt_velocity:			; $07a12
	dc.b	$23,$44

txt_velocity_value:			; $07a14
	dc.b	"00",0

txt_sample:			; $07a17
	dc.b	$23,$4f

txt_sample_value:			; $07a19
	dc.b	"00",0

txt_step:			; $07a1c
	dc.b	$23,$5a

txt_step_value:			; $07a1e
	dc.b	"00",0

txt_fx:			; $07a21
	dc.b	$19,$70

txt_fx_value:			; $07a23
	dc.b	$30,$00

txt_fx_data:			; $07a25
	dc.b	$23,$70

txt_fx_data_value:			; $07a27
	dc.b	"00",0

txt_octaves:			; $07a2a
	dc.b	$22,$65,"123",0
	dc.b	$22,$65,"234",0
	dc.b	$22,$65,"345",0
	dc.b	$22,$65,"456",0
	dc.b	$22,$65,"567",0
	dc.b	$22,$65,"678",0

sed_txt_sound:			; $07a4e
	dc.b	$23,$b5

sed_txt_sound_value:			; $07a50
	dc.b	"00",0

sed_txt_pitch_env:			; $07a53
	dc.b	$23,$c0

sed_txt_pitch_env_value:			; $07a55
	dc.b	"00",0

sed_txt_volume_speed:			; $07a58
	dc.b	$16,$b5

sed_txt_volume_speed_value:			; $07a5a
	dc.b	"00",0

sed_txt_pitch_speed:			; $07a5d
	dc.b	$16,$c0

sed_txt_pitch_speed_value:			; $07a5f
	dc.b	"00",0

hex_digits:			; $07a62
	dc.b	"0123456789ABCDEF"

edit_cursor_text:			; $07a72
	dc.b	$09,$5a,"X",0

txt_filename:			; $07a76
	dc.b	$09,$5a

txt_filename_chars:			; $07a78
	dc.b	"FILENAME",0

txt_sound_no_label:			; $07a81
	dc.b	$04,$61,"SOUND NO.      ",0

txt_sample_no_label:			; $07a93
	dc.b	$04,$68,"SAMPLE NO.     ",0

txt_fx_name_label:			; $07aa5
	dc.b	$04,$6f,"FX NAME        ",0

txt_fx_param_label:			; $07ab7
	dc.b	$11,$6b,"00",0,$c,"q$000000",0

txt_version:			; $07ac6
	dc.b	$1d,$02,"0.101",0

txt_machine_st:			; $07acd
	dc.b	$24,$02,"ST ",0

txt_machine_ste:			; $07ad3
	dc.b	$24,$02,"STE",0

txt_machine_tt:			; $07ad9
	dc.b	$24,$02,"TT ",0

txt_machine_falcon:
	dc.b	$24,$02,"F30",0

key_history:			; $07adf
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00

key_history_newest:			; $07ae8
	dc.b	0

; Number of keys followed by the key codes for: D E M O space S A V E F10
cheat_key_sequence:			; $07ae9
	dc.b	$0a,$03,$15,$0b,$1f,$fc,$01,$c0,$05,$15,$d0
	even

fx_names:			; $07af4
	dc.b	$04,$6f,"NORMAL/ARPEGGIO",0
	dc.b	$04,$6f,"PORTAMENTO UP  ",0
	dc.b	$04,$6f,"PORTAMENTO DOWN",0
	dc.b	$04,$6f,"AUTO SLIDE    *",0
	dc.b	$04,$6f,"VIBRATO       *",0
	dc.b	$04,$6f,"DOUBLE NOTE    ",0
	dc.b	$04,$6f,"NOT USED YET  *",0
	dc.b	$04,$6f,"BUZZ BASS #1   ",0
	dc.b	$04,$6f,"BUZZ BASS #2  *",0
	dc.b	$04,$6f,"ST DRUMS       ",0
	dc.b	$04,$6f,"NOT USED YET  *",0
	dc.b	$04,$6f,"NOT USED YET  *",0
	dc.b	$04,$6f,"SET VOLUME    *",0
	dc.b	$04,$6f,"PATTERN BREAK *",0
	dc.b	$04,$6f,"NOT USED YET  *",0
	dc.b	$04,$6f,"TEMPO          ",0

sample_names:			; $07c14
	dc.b	$04,$68,"SAMPLE 00      ",0
	dc.b	$04,$68,"BASS DRUM      ",0
	dc.b	$04,$68,"SNARE DRUM     ",0
	dc.b	$04,$68,"CLOSED HI-HAT  ",0
	dc.b	$04,$68,"OPEN HI-HAT    ",0
	dc.b	$04,$68,"BASS DRUM 2    ",0
	dc.b	$04,$68,"SNARE DRUM 2   ",0
	dc.b	$04,$68,"CLOSED HI-HAT 2",0
	dc.b	$04,$68,"OPEN HI-HAT 2  ",0
	dc.b	$04,$68,"ZAP            ",0
	dc.b	$04,$68,"SAMPLE 10      ",0
	dc.b	$04,$68,"SAMPLE 11      ",0
	dc.b	$04,$68,"SAMPLE 12      ",0

sed_txt_name_position:			; $07cfe
	dc.b	$40,$02,0,0

sound_names:			; $07d02
	dc.b	$04,$61,"SOUND 00       ",0
	dc.b	$04,$61,"SOUND 01       ",0
	dc.b	$04,$61,"SOUND 02       ",0
	dc.b	$04,$61,"SOUND 03       ",0
	dc.b	$04,$61,"SOUND 04       ",0
	dc.b	$04,$61,"SOUND 05       ",0
	dc.b	$04,$61,"SOUND 06       ",0
	dc.b	$04,$61,"SOUND 07       ",0
	dc.b	$04,$61,"SOUND 08       ",0
	dc.b	$04,$61,"BASS DRUM #1   ",0
	dc.b	$04,$61,"SNARE DRUM     ",0
	dc.b	$04,$61,"BASS DRUM #2   ",0
	dc.b	$04,$61,"BUZZ BASS 1    ",0
	dc.b	$04,$61,"BUZZ BASS 2    ",0
	dc.b	$04,$61,"BUZZ BASS 3    ",0
	dc.b	$04,$61,"BUZZ BASS 4    ",0
	dc.b	$04,$61,"DOV BUZZ BAZZ  ",0
	dc.b	$04,$61,"SOUND 17       ",0
	dc.b	$04,$61,"SOUND 18       ",0
	dc.b	$04,$61,"SOUND 19       ",0
	dc.b	$04,$61,"SOUND 20       ",0
	dc.b	$04,$61,"SOUND 21       ",0
	dc.b	$04,$61,"SOUND 22       ",0
	dc.b	$04,$61,"SOUND 23       ",0
	dc.b	$04,$61,"SOUND 24       ",0
	dc.b	$04,$61,"SOUND 25       ",0
	dc.b	$04,$61,"SOUND 26       ",0
	dc.b	$04,$61,"SOUND 27       ",0
	dc.b	$04,$61,"SOUND 28       ",0
	dc.b	$04,$61,"SOUND 29       ",0
	dc.b	$04,$61,"SOUND 30       ",0
	dc.b	$04,$61,"SOUND 31       ",0
	dc.b	$04,$61,"SOUND 32       ",0
	dc.b	$04,$61,"NO MORE SOUNDS!",0

txt_error_header:			; $07f66
	dc.b	"           ---> ERROR!!! <---",0

txt_err_unknown:			; $07f84
	dc.b	"SHIT! WHAT IN THE WORLD WENT WRONG?",1,0
	dc.b	"SOMETHING CERTAINLY WENT DEADLY WRONG!",1,0

txt_err_drive_not_ready:			; $07fd1
	dc.b	"WHY DON'T YOU PUT A DISK IN THE DRIVE?",1,0

txt_err_write_protected:			; $07ff9
	dc.b	"THIS DISK IS WRITE PROTECTED!!!",1,0

txt_err_disk_changed:			; $0801a
	dc.b	"AHA! YOU'VE CHANGED DISKS, HA HA!",1,0

txt_err_file_not_found:			; $0803d
	dc.b	"I CAN'T FIND THAT FILE...",1,0

txt_err_read:			; $08058
	dc.b	"OH NO! READ ERROR...",1,0

txt_err_not_a_tune:			; $0806e
	dc.b	"WHAT? THIS IS NO .TUN FILE!!!",1,0

txt_err_disk_full:
	dc.b	"OH NO! THE DISK IS FULL!!!",1,0

txt_err_write:
	dc.b	"OH NO! WRITE ERROR...",1,0

txt_err_bad_disk:
	dc.b	"THIS DISK IS BAD OR NOT FORMATTED!",1,0

txt_error_no:			; $0808d
	dc.b	"ERROR NO: -"

txt_error_no_value:			; $08098
	dc.b	"00",0,0
	even

exception_text_table:			; $0809c
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_bus_error
	dc.l	txt_exc_address_error
	dc.l	txt_exc_illegal
	dc.l	txt_exc_zero_divide
	dc.l	txt_exc_chk
	dc.l	txt_exc_trapv
	dc.l	txt_exc_privilege
	dc.l	txt_exc_trace
	dc.l	txt_exc_line_a
	dc.l	txt_exc_line_f
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_unknown
	dc.l	txt_exc_spurious

txt_exception_header:			; $080ec
	dc.b	"       DID YOU SEE THOSE BOMBS?       ",0

txt_exc_bus_error:			; $08113
	dc.b	"              BUS ERROR!              ",1,0

txt_exc_address_error:			; $0813b
	dc.b	"            ADDRESS ERROR!            ",1,0

txt_exc_reading:			; $08163
	dc.b	"          READING $"

txt_exc_reading_value:			; $08176
	dc.b	"00000000",1,0

txt_exc_writing:			; $08180
	dc.b	"          WRITING $"

txt_exc_writing_value:			; $08193
	dc.b	"00000000",1,0

txt_exc_illegal:			; $0819d
	dc.b	"QUE? AN ILLEGAL EXECPTION HAS OCCURED.",1,0

txt_exc_zero_divide:			; $081c5
	dc.b	"       SHIT! DIVISION BY ZERO...      ",1,0

txt_exc_privilege:			; $081ed
	dc.b	"      PRIVILIEGE ERROR!!! SORRY...    ",1,0

txt_exc_chk:			; $08215
	dc.b	"          CHK INSTRUCTION?!?          ",1,0

txt_exc_trapv:			; $0823d
	dc.b	"         TRAPV INSTRUCTION?!?         ",1,0

txt_exc_trace:			; $08265
	dc.b	"               TRACE???               ",1,0

txt_exc_line_a:			; $0828d
	dc.b	"LINE A...",1,0

txt_exc_line_f:			; $08298
	dc.b	"LINE F...",1,0

txt_exc_spurious:			; $082a3
	dc.b	"            ",$22,"FALSE ERROR",$22,"             ",1,0
	dc.b	"          STOP RESETTING ME!          ",1,0

txt_exc_unknown:			; $082f3
	dc.b	"           UNKNOWN ERROR...           ",1,0,0

register_text_table:			; $0831c
	dc.l	txt_reg_d0
	dc.l	txt_reg_d1
	dc.l	txt_reg_d2
	dc.l	txt_reg_d3
	dc.l	txt_reg_d4
	dc.l	txt_reg_d5
	dc.l	txt_reg_d6
	dc.l	txt_reg_d7
	dc.l	txt_reg_a0
	dc.l	txt_reg_a1
	dc.l	txt_reg_a2
	dc.l	txt_reg_a3
	dc.l	txt_reg_a4
	dc.l	txt_reg_a5
	dc.l	txt_reg_a6
	dc.l	txt_reg_a7
	dc.l	txt_reg_sr
	dc.l	txt_reg_usp
	dc.l	txt_reg_pc

txt_registers:			; $08368
	dc.b	1
	dc.b	"  D0 = $"

txt_reg_d0:			; $08371
	dc.b	"00000000     A0 = $"

txt_reg_a0:			; $08384
	dc.b	"00000000",1
	dc.b	"  D1 = $"

txt_reg_d1:			; $08395
	dc.b	"00000000     A1 = $"

txt_reg_a1:			; $083a8
	dc.b	"00000000",1
	dc.b	"  D2 = $"

txt_reg_d2:			; $083b9
	dc.b	"00000000     A2 = $"

txt_reg_a2:			; $083cc
	dc.b	"00000000",1
	dc.b	"  D3 = $"

txt_reg_d3:			; $083dd
	dc.b	"00000000     A3 = $"

txt_reg_a3:			; $083f0
	dc.b	"00000000",1
	dc.b	"  D4 = $"

txt_reg_d4:			; $08401
	dc.b	"00000000     A4 = $"

txt_reg_a4:			; $08414
	dc.b	"00000000",1
	dc.b	"  D5 = $"

txt_reg_d5:			; $08425
	dc.b	"00000000     A5 = $"

txt_reg_a5:			; $08438
	dc.b	"00000000",1
	dc.b	"  D6 = $"

txt_reg_d6:			; $08449
	dc.b	"00000000     A6 = $"

txt_reg_a6:			; $0845c
	dc.b	"00000000",1
	dc.b	"  D7 = $"

txt_reg_d7:			; $0846d
	dc.b	"00000000     A7 = $"

txt_reg_a7:			; $08480
	dc.b	"00000000",1
	dc.b	"  SR = $"

txt_reg_sr:			; $08491
	dc.b	"0000         USP= $"

txt_reg_usp:			; $084a4
	dc.b	"00000000",1
	dc.b	"  PC = $"

txt_reg_pc:			; $084b5
	dc.b	"00000000",0

txt_title_window:			; $084be
	dc.b	"-THE BLIPP BLOPPER!-",1
	dc.b	"   VERSION 0.101    ",1,1
	dc.b	"     WRITTEN BY     ",1
	dc.b	"  NICLAS  PENNSKOG  ",1,1
	dc.b	"    (C) 1991-2027   ",1
	dc.b	"     TKT/UNIT 17    ",0

txt_buy_real_version:			; $08569
	dc.b	"       WELL...      ",1,1
	dc.b	"  YOU'LL JUST HAVE  ",1
	dc.b	"     TO BUY THE     ",1
	dc.b	"    REAL VERSION    ",0

txt_not_implemented:			; $085be
	dc.b	"NOT IMPLEMENTED YET.",0
	dc.b	"THIS IS ONLY A",1
	dc.b	" DEMO VERSION!",0

txt_demo_save_note:			; $085f1
	dc.b	1
	dc.b	"        NOTE!       ",1,1
	dc.b	" THIS DEMO VERSION  ",1
	dc.b	" WILL SAVE THE TUNE ",1
	dc.b	" AS A BLOCK OF DATA,",1
	dc.b	" WHICH WILL NOT BE  ",1
	dc.b	" RECOGNISED BY THE  ",1
	dc.b	" FINAL VERSION...   ",1,0,0

	even
help_page_table:			; $08688
	dc.l	txt_about_page_2
	dc.l	txt_help_page_1
	dc.l	txt_help_page_2
	dc.l	txt_help_page_3
	dc.l	txt_help_page_4
	dc.b	$ff,$ff,$ff,$ff,"--------------------------------------",0

txt_about_page_1:			; $086c7
	dc.b	"        - THE BLIPP BLOPPER -         ",1
	dc.b	"                                      ",1
	dc.b	"            DEMO VERSION              ",1
	dc.b	"                                      ",1
	dc.b	"   THIS IS AN IMPROVED DEMO VERSION   ",1
	dc.b	"           UPDATED IN 2026            ",1
	dc.b	"        (35 YEAR ANNIVERSARY)         ",0

txt_about_page_2:			; $089ac
	dc.b	"        - THE BLIPP BLOPPER -         ",1,1
	dc.b	"            DEMO VERSION              ",1,1
	dc.b	"        OFFICIAL GITHUB REPO:         ",1
	dc.b	"          HTTP://GITHUB.COM           ",1
	dc.b	"        /PENNAN71/BLIPPBLOPPER        ",0

txt_help_page_1:			; $08c91
	dc.b	"          - HELP WINDOW 1 -           ",1
	dc.b	"                                      ",1
	dc.b	"                KEYS:                 ",1
	dc.b	"                                      ",1
	dc.b	"ESC    - QUIT                         ",1
	dc.b	"ENTER  - PLAY/OK                      ",1
	dc.b	"KPD *  - RECORD ON/OFF                ",1
	dc.b	"KPD 0  - STOP/CANCEL                  ",1
	dc.b	"KPD /  - MONITOR ON/OFF               ",1
	dc.b	"SPACE  - CLEAR/STOP                   ",1
	dc.b	"TAB    - POLY ON/OFF                  ",1
	dc.b	"HELP   - HELP...                      ",1
	dc.b	"HOME   - GOTO POS $00                 ",1
	dc.b	"BACKSP - INSERT FX+DATA ONLY          ",1
	dc.b	"                                      ",1
	dc.b	"INSERT- INSERT...  *                  ",1
	dc.b	"DELETE- DELETE...  *                  ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",0

txt_help_page_2:			; $08f76
	dc.b	"          - HELP WINDOW 2 -           ",1
	dc.b	"                                      ",1
	dc.b	"            FUNCTIONKEYS:             ",1
	dc.b	"                                      ",1
	dc.b	"F 1 - CUT ALL       SF 1- CUT ONE     ",1
	dc.b	"F 2 - PASTE ALL     SF 2- PASTE ONE   ",1
	dc.b	"F 3 - CLEAR ALL     SF 3- CLEAR ONE   ",1
	dc.b	"F 4 - 50/60 Hz      SF 4-             ",1
	dc.b	"F 5 -               SF 5-             ",1
	dc.b	"F 6 -               SF 6-             ",1
	dc.b	"F 7 - GOTO POS $00  SF 7-             ",1
	dc.b	"F 8 - GOTO POS $10  SF 8-             ",1
	dc.b	"F 9 - GOTO POS $20  SF 9-             ",1
	dc.b	"F10 - GOTO POS $30  SF10-             ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",0

txt_help_page_3:			; $0925b
	dc.b	"          - HELP WINDOW 3 -           ",1
	dc.b	"                                      ",1
	dc.b	"        a b - SCROLL UP/DOWN          ",1
	dc.b	"SHIFT + a b - SCROLL 4 STEPS UP/DOWN  ",1
	dc.b	"CTRL  + a b - POSITION +/-            ",1
	dc.b	"ALT   + a b - MOVE MOUSE CURSOR       ",1
	dc.b	"        c d - SCROLL THROUGH DATA     ",1
	dc.b	"SHIFT + c d - CHANNEL LEFT/RIGHT      ",1
	dc.b	"CTRL  + c d - PATTERN -/+             ",1
	dc.b	"ALT   + c d - MOVE MOUSE CURSOR       ",1
	dc.b	"                                      ",1
	dc.b	"              KEYBOARD:               ",1
	dc.b	"                                      ",1
	dc.b	"         2 3 4   6 7   9 0 -          ",1
	dc.b	"        Q W E R T Y U I O P [         ",1
	dc.b	"                                      ",1
	dc.b	"         S D   G H J   L ;            ",1
	dc.b	"        Z X C V B N M , . /           ",1
	dc.b	"                                      ",0

txt_help_page_4:			; $09540
	dc.b	"          - HELP WINDOW 4 -           ",1
	dc.b	"                                      ",1
	dc.b	"C#403E047 d [C#] [4] [03] [E] [0] [47]",1
	dc.b	"                                      ",1
	dc.b	"           C# - TONE (C-B)            ",1
	dc.b	"            4 - OCTAVE (1-8)          ",1
	dc.b	"           03 - SOUND NO. (00-FF)     ",1
	dc.b	"            E - VELOCITY (0-F)        ",1
	dc.b	"            0 - FX NO. (0-F)          ",1
	dc.b	"           47 - FX DATA (00-FF)       ",1
	dc.b	"                                      ",1
	dc.b	" CHANNEL 4:                           ",1
	dc.b	"                                      ",1
	dc.b	" 03000 d [01] [0] [00]                ",1
	dc.b	"                                      ",1
	dc.b	"           03 - SAMPLE NO. (00-FF)    ",1
	dc.b	"            0 - COMMAND (0-F) *       ",1
	dc.b	"           00 - DATA (00-FF) *        ",1
	dc.b	"                                      ",0
	dc.b	"              - NOTE ! -              ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",1
	dc.b	"                                      ",0

txt_greetings:			; $09b0a
	dc.b	"        THE GREETINGS GOES TO:",1
	dc.b	"--------------------------------------",1,1
	dc.b	" UNIT 17: COPSON, GEM TWO, MUMMEL,",1
	dc.b	"          RANCOR & COLIBRI.",1
	dc.b	" ELECTRA: KASPER, ABEL, ICARUZ",1
	dc.b	"          & STIGELS.",1
	dc.b	" TCB:     AN COOL, TANIS.",1
	dc.b	" LYNX:    JOKE, HEADHUNTER, WACKO",1
	dc.b	"          & SNIPER.",1
	dc.b	" ZPC:     AZID HOUSE & NEW FREQUENCY.",1
	dc.b	" ONC:     ZAPHOD BEEBLEBROX.",1
	dc.b	" OMEGA:   CUGEL.",1
	dc.b	" NO CREW: CMT.",1
	dc.b	" SYNDICATE: MAVERICK, QJO, BEAST,",1
	dc.b	"            RED ZONE, ETC...",1
	dc.b	" 2 LIFE CREW: MEGA CRIBB & GREENIE.",1,1
	dc.b	"--------------------------------------",0

txt_muzak_greetings:			; $09d02
	dc.b	"   AND THE MUZAK GREETINGS GOES TO:",1
	dc.b	"--------------------------------------",1,1
	dc.b	"               MAD MAX",1,1
	dc.b	"              COUNT ZERO",1,1
	dc.b	"            DAVID WHITTAKER",1,1
	dc.b	"--------------------------------------",0

txt_system_config:			; $09dc4
	dc.b	"  - SYSTEM CONFIGURATION -",1,1
	dc.b	"  HARDWARE: "

; Filled in from hardware_names when the window is opened.
txt_hardware:
	dcb.b	HARDWARE_NAME_SIZE,$20
	dc.b	1
	dc.b	"  TOS VERSION: "

txt_tos_major:			; $09deb
	dc.b	"0."

txt_tos_minor:			; $09ded
	dc.b	"00",1
	dc.b	"  TOTAL MEMORY: "

txt_memory_mb:			; $09dfe
	dc.b	"00."

txt_memory_fraction:			; $09e01
	dc.b	"0 MB",1
	dc.b	"  SYNC MODE: "

txt_sync_rate:			; $09e11
	dc.b	"00 HZ",0,0

; Indexed by machine_type. The font has no lower case letters.
; Each name is HARDWARE_NAME_SIZE characters long.
hardware_names:
	dc.b	"ATARI ST       "
	dc.b	"ATARI STE      "
	dc.b	"ATARI TT       "
	dc.b	"ATARI FALCON030"
	even

pattern_line_texts:			; $09e18
	dc.b	$01,$86,"00 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$8d,"01 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$94,"02 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$9b,"03 ---000000 ---000000 ---000000 00000",0

pattern_edit_line_text:			; $09ebc
	dc.b	$01,$a2,"04 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$a9,"05 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$b0,"06 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$b7,"07 ---000000 ---000000 ---000000 00000",0
	dc.b	$01,$be,"08 ---000000 ---000000 ---000000 00000",0
	dc.b	$00

;======================================================================
; VARIABLES
;======================================================================
	even

saved_vbl_vector:			; $09f8a
	dc.l	0

saved_ikbd_vector:			; $09f8e
	dc.l	0

saved_timer_c_vector:			; $09f92
	dc.l	0

saved_timer_b_vector:			; $09f96
	dc.l	0

saved_resolution:			; $09f9a
	dc.w	0

; TT: the shift mode from EgetShift. Falcon: the mode from VsetMode.
saved_extended_mode:
	dc.w	0

saved_physbase:			; $09f9c
	dc.l	0

saved_logbase:			; $09fa0
	dc.l	0

saved_critical_vector:			; $09fa4
	dc.l	0

saved_mediach_vector:			; $09fa8
	dc.l	0

saved_exception_vectors:			; $09fac
	dcb.b	96,0

saved_mfp_iera:			; $0a00c
	dc.b	0

saved_mfp_ierb:			; $0a00d
	dc.b	0

saved_mfp_imra:			; $0a00e
	dc.b	0

saved_mfp_vr:			; $0a00f
	dc.b	$00,$00,$00,$00,$00,$00,$00

saved_supervisor_stack:			; $0a016
	dc.l	0

saved_palette:			; $0a01a
	dcb.b	32,0

; TT: 256 words. Falcon: up to 256 longs.
saved_extended_palette:
	dcb.b	1024,0

black_palette:			; $0a03a
	dcb.b	32,0

screen_address:			; $0a05a
	dc.l	0

digit_cursor_addr:			; $0a05e
	dc.l	0

first_raster_bar_handler:			; $0a062
	dc.l	0

mouse_x:			; $0a066
	dc.w	0

mouse_y:			; $0a068
	dc.l	0

active_window:			; $0a06c
	dc.w	0

previous_window:			; $0a06e
	dc.w	0

window_before_quit:			; $0a070
	dc.w	0

text_column:			; $0a072
	dc.w	0

text_row:			; $0a074
	dc.w	0

window_text_column:			; $0a076
	dc.w	0

window_text_row:			; $0a078
	dc.w	0

edit_cursor_column:			; $0a07a
	dc.b	0

edit_cursor_line:			; $0a07b
	dc.b	0

edit_first_column:			; $0a07c
	dc.b	0

vbl_flag:			; $0a07d
	dc.b	0

machine_type:			; $0a07e
	dc.b	0

window_redraw_only:			; $0a07f
	dc.b	0

saved_border_on:			; $0a080
	dc.b	0

saved_mouse_visible:			; $0a081
	dc.b	0

cursor_column:			; $0a082
	dc.b	0

entered_hex_digit:			; $0a083
	dc.b	0

position_changed:			; $0a084
	dc.w	0

position_needs_redraw:			; $0a086
	dc.b	0

show_raster_time:			; $0a087
	dcb.b	4097,0

;======================================================================
; TABLES
;======================================================================

; Screen offset of each text line.
screen_line_offsets:			; $0b088
	dc.w	$0000,$00a0,$0140,$01e0,$0280,$0320,$03c0,$0460
	dc.w	$0500,$05a0,$0640,$06e0,$0780,$0820,$08c0,$0960
	dc.w	$0a00,$0aa0,$0b40,$0be0,$0c80,$0d20,$0dc0,$0e60
	dc.w	$0f00,$0fa0,$1040,$10e0,$1180,$1220,$12c0,$1360
	dc.w	$1400,$14a0,$1540,$15e0,$1680,$1720,$17c0,$1860
	dc.w	$1900,$19a0,$1a40,$1ae0,$1b80,$1c20,$1cc0,$1d60
	dc.w	$1e00,$1ea0,$1f40,$1fe0,$2080,$2120,$21c0,$2260
	dc.w	$2300,$23a0,$2440,$24e0,$2580,$2620,$26c0,$2760
	dc.w	$2800,$28a0,$2940,$29e0,$2a80,$2b20,$2bc0,$2c60
	dc.w	$2d00,$2da0,$2e40,$2ee0,$2f80,$3020,$30c0,$3160
	dc.w	$3200,$32a0,$3340,$33e0,$3480,$3520,$35c0,$3660
	dc.w	$3700,$37a0,$3840,$38e0,$3980,$3a20,$3ac0,$3b60
	dc.w	$3c00,$3ca0,$3d40,$3de0,$3e80,$3f20,$3fc0,$4060
	dc.w	$4100,$41a0,$4240,$42e0,$4380,$4420,$44c0,$4560
	dc.w	$4600,$46a0,$4740,$47e0,$4880,$4920,$49c0,$4a60
	dc.w	$4b00,$4ba0,$4c40,$4ce0,$4d80,$4e20,$4ec0,$4f60
	dc.w	$5000,$50a0,$5140,$51e0,$5280,$5320,$53c0,$5460
	dc.w	$5500,$55a0,$5640,$56e0,$5780,$5820,$58c0,$5960
	dc.w	$5a00,$5aa0,$5b40,$5be0,$5c80,$5d20,$5dc0,$5e60
	dc.w	$5f00,$5fa0,$6040,$60e0,$6180,$6220,$62c0,$6360
	dc.w	$6400,$64a0,$6540,$65e0,$6680,$6720,$67c0,$6860
	dc.w	$6900,$69a0,$6a40,$6ae0,$6b80,$6c20,$6cc0,$6d60
	dc.w	$6e00,$6ea0,$6f40,$6fe0,$7080,$7120,$71c0,$7260
	dc.w	$7300,$73a0,$7440,$74e0,$7580,$7620,$76c0,$7760
	dc.w	$7800,$78a0,$7940,$79e0,$7a80,$7b20,$7bc0,$7c60

; Offset in the font graphics for each character code.
font_char_offsets:			; $0b218
	dcb.b	67,0
	dc.b	$01,$00,$08,$00,$09,$00,$10,$00,$11,$00,$18,$00,$19,$00,$20,$00
	dc.b	$21,$00,$28,$00,$29,$00,$30,$00,$31,$00,$38,$00,$39,$00,$40,$00
	dc.b	$41,$00,$48,$00,$49,$00,$50,$00,$51,$00,$58,$00,$59,$00,$60,$00
	dc.b	$61,$00,$68,$00,$69,$00,$70,$00,$71,$00,$78,$00,$79,$00,$80,$00
	dc.b	$81,$00,$88,$00,$89,$00,$90,$00,$91,$00,$98,$00,$99,$03,$c0,$03
	dc.b	$c1,$03,$c8,$03,$c9,$03,$d0,$03,$d1,$03,$d8,$03,$d9,$03,$e0,$03
	dc.b	$e1,$03,$e8,$03,$e9,$03,$f0,$03,$f1,$03,$f8,$03,$f9,$04,$00,$04
	dc.b	$01,$04,$08,$04,$09,$04,$10,$04,$11,$04,$18,$04,$19,$04,$20,$04
	dc.b	$21,$04,$28,$04,$29,$04,$30,$04,$31,$04,$38,$04,$39,$04,$40,$04
	dc.b	$41,$04,$48,$04,$49,$04,$50,$04,$51,$04,$58,$04,$59,$07,$80,$07
	dc.b	$81,$07,$88,$07,$89,$07,$90,$07,$91,$07,$98,$07,$99,$07,$a0,$07
	dc.b	$a1,$07,$a8,$07,$a9,$07,$b0,$07,$b1,$07,$b8,$07,$b9,$07,$c0,$07
	dc.b	$c1,$07,$c8,$07,$c9,$07,$d0,$07,$d1,$07,$d8,$07,$d9,$07,$e0,$07
	dc.b	$e1,$07,$e8,$07,$e9,$07,$f0,$07,$f1,$07,$f8,$07,$f9,$08,$00,$08
	dc.b	$01,$08,$08,$08,$09,$08,$10,$08,$11,$08,$18,$08,$19,$0b,$40,$0b
	dc.b	$41,$0b,$48,$0b,$49,$0b,$50,$0b,$51,$0b,$58,$0b,$59,$0b,$60,$0b
	dc.b	$61,$0b,$68,$0b,$69,$0b,$70,$0b,$71,$0b,$78,$0b,$79,$0b,$80,$0b
	dc.b	$81,$0b,$88,$0b,$89,$0b,$90,$0b,$91,$0b,$98,$0b,$99,$0b,$a0,$0b
	dc.b	$a1,$0b,$a8,$0b,$a9,$0b,$b0,$0b,$b1,$0b,$b8,$0b,$b9,$0b,$c0,$0b
	dc.b	$c1,$0b,$c8,$0b,$c9,$0b,$d0,$0b,$d1,$0b,$d8,$0b,$d9
	dcb.b	160,0
	dc.w	$8000,$4000,$2000,$1000,$0800,$0400,$0200,$0100
	dc.w	$0080,$0040,$0020,$0010,$0008,$0004,$0002,$0001

;======================================================================
; MOUSE ZONES
;======================================================================

	even
; Zone list per window, indexed by active_window.
window_zone_table:			; $0b458
	dc.l	zones_main_screen
	dc.l	zones_quit
	dc.l	zones_title
	dc.l	zones_disk_error
	dc.l	zones_system_info
	dc.l	zones_buy_message
	dc.l	zones_greetings
	dc.l	zones_muzak_greetings
	dc.l	zones_help
	dc.l	zones_sound_editor
	dc.l	zones_exception
	dc.l	zones_not_implemented
	dc.l	zones_save_note

; Zones: x1,y1,x2,y2 (inclusive x1/y1), handler. -1 = end of list
zones_main_screen:			; $0b48c
	dc.w	0,0,10,10
	dc.l	open_quit_window
	dc.w	8,15,24,31
	dc.l	btn_record
	dc.w	41,15,57,31
	dc.l	btn_play
	dc.w	64,10,95,42
	dc.l	btn_rewind
	dc.w	96,10,127,42
	dc.l	btn_fast_forward
	dc.w	136,15,153,31
	dc.l	btn_stop
	dc.w	160,87,215,108
	dc.l	open_sound_editor
	dc.w	64,43,95,64
	dc.l	btn_clear_all
	dc.w	10,0,215,9
	dc.l	btn_greetings
	dc.w	96,43,159,53
	dc.l	btn_monitor
	dc.w	299,11,309,21
	dc.l	btn_position_up
	dc.w	310,11,320,21
	dc.l	btn_position_down
	dc.w	299,22,309,32
	dc.l	btn_pattern_up
	dc.w	310,22,320,32
	dc.l	btn_pattern_down
	dc.w	299,33,309,43
	dc.l	btn_length_up
	dc.w	310,33,320,43
	dc.l	btn_length_down
	dc.w	299,44,309,54
	dc.l	btn_restart_up
	dc.w	310,44,320,54
	dc.l	btn_restart_down
	dc.w	299,55,309,65
	dc.l	btn_sound_up
	dc.w	310,55,320,65
	dc.l	btn_sound_down
	dc.w	299,66,309,76
	dc.l	btn_velocity_up
	dc.w	310,66,320,76
	dc.l	btn_velocity_down
	dc.w	299,77,309,87
	dc.l	btn_sample_up
	dc.w	310,77,320,87
	dc.l	btn_sample_down
	dc.w	299,88,309,98
	dc.l	btn_step_up
	dc.w	310,88,320,98
	dc.l	btn_step_down
	dc.w	299,99,309,109
	dc.l	btn_octave_down
	dc.w	310,99,320,109
	dc.l	btn_octave_up
	dc.w	211,110,221,120
	dc.l	btn_fx_up
	dc.w	222,110,232,120
	dc.l	btn_fx_down
	dc.w	299,110,309,120
	dc.l	btn_fx_data_up
	dc.w	310,110,320,120
	dc.l	btn_fx_data_down
	dc.w	160,10,176,42
	dc.l	btn_load
	dc.w	199,10,215,42
	dc.l	btn_save
	dc.w	0,65,31,75
	dc.l	btn_cut_one
	dc.w	0,43,31,64
	dc.l	btn_cut_all
	dc.w	32,65,63,75
	dc.l	btn_paste_one
	dc.w	32,43,63,64
	dc.l	btn_paste_all
	dc.w	64,76,95,86
	dc.l	btn_clear_all
	dc.w	64,65,95,76
	dc.l	btn_clear_one
	dc.w	0,76,63,86
	dc.l	show_buy_message
	dc.w	216,10,277,20
	dc.l	btn_reset_position
	dc.w	216,21,277,31
	dc.l	btn_reset_pattern
	dc.w	216,32,277,42
	dc.l	btn_reset_length
	dc.w	216,43,277,53
	dc.l	btn_reset_restart
	dc.w	216,54,277,64
	dc.l	btn_reset_sound
	dc.w	216,65,277,75
	dc.l	btn_reset_velocity
	dc.w	216,76,277,86
	dc.l	btn_reset_sample
	dc.w	216,87,277,97
	dc.l	btn_reset_step
	dc.w	216,98,277,108
	dc.l	btn_reset_octave
	dc.w	216,109,277,119
	dc.l	btn_reset_fx_data
	dc.w	160,109,277,119
	dc.l	btn_reset_fx
	dc.w	32,161,56,166
	dc.l	btn_select_channel_1
	dc.w	112,161,136,166
	dc.l	btn_select_channel_2
	dc.w	192,161,216,166
	dc.l	btn_select_channel_3
	dc.w	272,161,287,166
	dc.l	btn_select_channel_4
	dc.w	128,76,159,86
	dc.l	btn_info
	dc.w	96,54,159,64
	dc.l	btn_preferences
	dc.w	160,53,215,64
	dc.l	btn_values
	dc.w	96,76,127,86
	dc.l	btn_help
	dc.w	160,43,215,53
	dc.l	btn_border
	dc.w	160,65,215,75
	dc.l	btn_poly
	dc.w	57,120,77,131
	dc.l	btn_mute_channel_1
	dc.w	136,120,157,131
	dc.l	btn_mute_channel_2
	dc.w	217,120,237,131
	dc.l	btn_mute_channel_3
	dc.w	281,120,301,131
	dc.l	btn_mute_channel_4
	dc.w	73,90,137,94
	dc.l	edit_filename
	dc.w	33,97,158,102
	dc.l	edit_sound_name
	dc.w	33,104,158,109
	dc.l	edit_sample_name
	dc.w	96,65,159,75
	dc.l	btn_show_raster_time
	dc.w	160,76,215,86
	dc.l	btn_next_raster_colours
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_quit:			; $0b7ea
	dc.w	106,53,138,63
	dc.l	quit_program
	dc.w	149,53,194,63
	dc.l	close_quit_window
	dc.w	96,28,207,65
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_title:			; $0b824
	dc.w	137,109,168,118
	dc.l	close_window
	dc.w	64,3,240,127
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_disk_error:			; $0b852
	dc.w	136,85,168,95
	dc.l	close_window
	dc.w	0,37,320,104
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_system_info:			; $0b880
	dc.w	136,109,168,119
	dc.l	close_window
	dc.w	32,5,272,128
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_buy_message:			; $0b8ae
	dc.w	136,85,168,95
	dc.l	close_window
	dc.w	63,30,239,104
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_greetings:			; $0b8dc
	dc.w	136,174,168,184
	dc.l	show_muzak_greetings
	dc.w	0,6,320,193
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_muzak_greetings:			; $0b90a
	dc.w	136,142,168,168
	dc.l	close_window
	dc.w	0,46,320,161
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_help:			; $0b938
	dc.w	136,174,168,184
	dc.l	next_help_page
	dc.w	0,6,320,193
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_sound_editor:			; $0b966
	dc.w	0,0,10,10
	dc.l	close_sound_editor
	dc.w	16,16,303,84
	dc.l	draw_envelope_with_mouse
	dc.w	16,91,303,159
	dc.l	flash_screen
	dc.w	298,167,308,177
	dc.l	flash_screen
	dc.w	309,167,319,177
	dc.l	flash_screen
	dc.w	298,178,308,188
	dc.l	sed_sound_up
	dc.w	309,178,319,188
	dc.l	sed_sound_down
	dc.w	298,189,308,199
	dc.l	sed_pitch_env_up
	dc.w	309,189,319,199
	dc.l	sed_pitch_env_down
	dc.w	190,0,319,9
	dc.l	sed_edit_sound_name
	dc.w	216,167,277,177
	dc.l	flash_screen
	dc.w	216,178,277,188
	dc.l	sed_reset_sound
	dc.w	216,189,277,199
	dc.l	sed_reset_pitch_env
	dc.w	194,178,204,188
	dc.l	sed_volume_speed_up
	dc.w	205,178,215,188
	dc.l	sed_volume_speed_down
	dc.w	194,189,204,199
	dc.l	sed_pitch_speed_up
	dc.w	205,189,215,199
	dc.l	sed_pitch_speed_down
	dc.w	307,90,317,100
	dc.l	flash_screen
	dc.w	307,150,317,160
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_exception:			; $0ba54
	dc.w	136,161,168,168
	dc.l	close_exception_window
	dc.w	0,25,320,180
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_not_implemented:			; $0ba82
	dc.w	136,165,168,175
	dc.l	close_window
	dc.w	0,37,319,181
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

zones_save_note:			; $0bab0
	dc.w	137,109,168,118
	dc.l	save_tune
	dc.w	64,3,240,127
	dc.l	zone_ignore
	dc.w	0,0,320,200
	dc.l	flash_screen
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

;======================================================================
; BUFFERS
;======================================================================

window_screen_addr:			; $0bade
	dc.l	0

window_width:			; $0bae2
	dc.w	0

window_height:			; $0bae4
	dc.w	0

; A tune is loaded here first, so that a read error can not destroy the tune in memory.
; It fills the three buffers below (43,394 bytes), so keep them together. None of them
; holds anything needed during a load: no window, quit window or text edit is open then.
load_buffer:
screen_backup_buffer:			; $0bae6
	dcb.b	32000,0

quit_window_background:			; $137e6
	dcb.b	10370,0

edit_undo_buffer:			; $16068
	dcb.b	1024,0

;======================================================================
; GRAPHICS (DEGAS .PI1 PICTURES)
;======================================================================
	even
main_screen_pic:			; $16468
	incbin	"data/main_screen.pi1"
main_screen_palette	equ	main_screen_pic+2
main_screen_pixels	equ	main_screen_pic+34

sound_editor_pic:			; $1e1aa
	incbin	"data/sound_editor.pi1"
sound_editor_palette	equ	sound_editor_pic+2
sound_editor_pixels	equ	sound_editor_pic+34

gfx_sheet_pic:			; $25eec
	incbin	"data/gfx_sheet.pi1"
gfx_font	equ	gfx_sheet_pic+34
gfx_data_arrows_two_digits	equ	gfx_sheet_pic+3874
gfx_data_arrows_normal	equ	gfx_sheet_pic+3890
gfx_quit_box_normal	equ	gfx_sheet_pic+5634
gfx_quit_box_pressed	equ	gfx_sheet_pic+5642
gfx_disk	equ	gfx_sheet_pic+7714
gfx_disk_mask	equ	gfx_sheet_pic+7730
gfx_disk_right_edge	equ	gfx_sheet_pic+7746
gfx_disk_mask_right_edge	equ	gfx_sheet_pic+7762
gfx_arrow	equ	gfx_sheet_pic+10274
gfx_arrow_mask	equ	gfx_sheet_pic+10290
gfx_arrow_right_edge	equ	gfx_sheet_pic+10306
gfx_arrow_mask_right_edge	equ	gfx_sheet_pic+10322
gfx_quit_window	equ	gfx_sheet_pic+12834
gfx_record_button	equ	gfx_sheet_pic+19234
gfx_lower_border	equ	gfx_sheet_pic+21954
gfx_win_top_left	equ	gfx_sheet_pic+25634
gfx_win_top	equ	gfx_sheet_pic+25642
gfx_win_top_right	equ	gfx_sheet_pic+25650
gfx_win_left	equ	gfx_sheet_pic+25682
gfx_win_right	equ	gfx_sheet_pic+25690
gfx_win_middle	equ	gfx_sheet_pic+25698
gfx_win_bottom_left	equ	gfx_sheet_pic+25706
gfx_win_bottom	equ	gfx_sheet_pic+25714
gfx_win_bottom_right	equ	gfx_sheet_pic+25722
gfx_win_ok_left	equ	gfx_sheet_pic+25730
gfx_win_ok_middle	equ	gfx_sheet_pic+25738
gfx_win_ok_right	equ	gfx_sheet_pic+25746
gfx_channel_1_on	equ	gfx_sheet_pic+29634
gfx_channel_2_on	equ	gfx_sheet_pic+29650
gfx_channel_3_on	equ	gfx_sheet_pic+29666
gfx_channel_4_on	equ	gfx_sheet_pic+29682
gfx_channel_1_off	equ	gfx_sheet_pic+29698
gfx_channel_2_off	equ	gfx_sheet_pic+29714
gfx_channel_3_off	equ	gfx_sheet_pic+29730
gfx_channel_4_off	equ	gfx_sheet_pic+29746

;======================================================================
; MOUSE POINTER BUFFERS
;======================================================================

mouse_gfx_ptr:			; $2dc2e
	dc.l	0

mouse_mask_ptr:			; $2dc32
	dc.l	0

mouse_screen_addr:			; $2dc36
	dc.l	0

mouse_background:			; $2dc3a
	dcb.b	256,0

arrow_gfx:			; $2dd3a
	dcb.b	4096,0

arrow_mask:			; $2ed3a
	dcb.b	4096,0

arrow_gfx_right_edge:			; $2fd3a
	dcb.b	4096,0

arrow_mask_right_edge:			; $30d3a
	dcb.b	4096,0

disk_mask:			; $31d3a
	dcb.b	4096,0

disk_gfx:			; $32d3a
	dcb.b	4096,0

disk_gfx_right_edge:			; $33d3a
	dcb.b	4096,0

disk_mask_right_edge:			; $34d3a
	dcb.b	4096,0

;======================================================================
; CLIPBOARD AND KEY TABLES
;======================================================================

; Cut/paste buffer for a whole pattern.
clipboard_pattern:			; $35d3a
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000,$00ff
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$00ff,$0000,$00ff,$0000
	dc.w	$00ff,$0000,$0000,$ff00,$0000,$ff00,$0000,$ff00
	dc.w	$0000,$00ff,$0000,$00ff,$0000,$00ff,$0000,$0000

; Cut/paste buffer for one channel.
clipboard_channel:			; $3607a
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.w	$ff00,$0000,$ff00,$0000,$ff00,$0000
	dc.b	$ff
	dcb.b	67,0

note_names:			; $361ba
	dc.b	"C 1."
	dc.b	"C#1."
	dc.b	"D 1."
	dc.b	"D#1."
	dc.b	"E 1."
	dc.b	"F 1."
	dc.b	"F#1."
	dc.b	"G 1."
	dc.b	"G#1."
	dc.b	"A 1."
	dc.b	"A#1."
	dc.b	"B 1."
	dc.b	"C 2."
	dc.b	"C#2."
	dc.b	"D 2."
	dc.b	"D#2."
	dc.b	"E 2."
	dc.b	"F 2."
	dc.b	"F#2."
	dc.b	"G 2."
	dc.b	"G#2."
	dc.b	"A 2."
	dc.b	"A#2."
	dc.b	"B 2."
	dc.b	"C 3."
	dc.b	"C#3."
	dc.b	"D 3."
	dc.b	"D#3."
	dc.b	"E 3."
	dc.b	"F 3."
	dc.b	"F#3."
	dc.b	"G 3."
	dc.b	"G#3."
	dc.b	"A 3."
	dc.b	"A#3."
	dc.b	"B 3."
	dc.b	"C 4."
	dc.b	"C#4."
	dc.b	"D 4."
	dc.b	"D#4."
	dc.b	"E 4."
	dc.b	"F 4."
	dc.b	"F#4."
	dc.b	"G 4."
	dc.b	"G#4."
	dc.b	"A 4."
	dc.b	"A#4."
	dc.b	"B 4."
	dc.b	"C 5."
	dc.b	"C#5."
	dc.b	"D 5."
	dc.b	"D#5."
	dc.b	"E 5."
	dc.b	"F 5."
	dc.b	"F#5."
	dc.b	"G 5."
	dc.b	"G#5."
	dc.b	"A 5."
	dc.b	"A#5."
	dc.b	"B 5."
	dc.b	"C 6."
	dc.b	"C#6."
	dc.b	"D 6."
	dc.b	"D#6."
	dc.b	"E 6."
	dc.b	"F 6."
	dc.b	"F#6."
	dc.b	"G 6."
	dc.b	"G#6."
	dc.b	"A 6."
	dc.b	"A#6."
	dc.b	"B 6."
	dc.b	"C 7."
	dc.b	"C#7."
	dc.b	"D 7."
	dc.b	"D#7."
	dc.b	"E 7."
	dc.b	"F 7."
	dc.b	"F#7."
	dc.b	"G 7."
	dc.b	"G#7."
	dc.b	"A 7."
	dc.b	"A#7."
	dc.b	"B 7."
	dc.b	"C 8."
	dc.b	"C#8."
	dc.b	"D 8."
	dc.b	"D#8."
	dc.b	"E 8."
	dc.b	"F 8."
	dc.b	"F#8."
	dc.b	"G 8."
	dc.b	"G#8."
	dc.b	"A 8."
	dc.b	"A#8."
	dc.b	"B 8."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."
	dc.b	"BUG."

buzz_1_period_table:			; $3636a
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20

buzz_2_period_table:			; $363ca
	dc.b	$ea,$e3,$d4,$ca,$be,$b2,$a8,$9e,$96,$8e,$86,$7e
	dc.b	$7a,$72,$6a,$65,$5f,$59,$54,$4f,$4b,$47,$43,$3f
	dc.b	$3c,$38,$35,$32,$30,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$1e,$1c,$1b,$19,$18,$16,$15,$14,$13,$12,$11,$10
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$ee,$e2,$d4,$c8,$be,$b2,$a8,$a0,$96,$8e,$86,$7e
	dc.b	$77,$71,$6a,$64,$5f,$59,$54,$50,$4b,$47,$43,$3f
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20
	dc.b	$3c,$38,$35,$32,$2f,$2d,$2a,$28,$26,$24,$22,$20

key_code_table:			; $3648a
	dc.w	$fffe,$f612,$1416,$f619,$1bf6,$1e20,$22ff,$fafd
	dc.w	$1113,$1517,$181a,$1c1d,$1f21,$2324,$90ff,$c001
	dc.w	$03f6,$0608,$0aff,$0d0f,$ffff,$ffff,$0002,$0405
	dc.w	$0709,$0b0c,$0e10,$ffff,$fffc,$ffd1,$d2d3,$d4d5
	dc.w	$d6d7,$d8d9,$d0ff,$ffd7,$80ff,$9382,$ff83,$92ff
	dc.w	$81ff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$fbf0,$f1c1,$f7f6,$f6f6,$f6f6,$f6f6,$f6f6
	dc.w	$91ff,$90ff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ff00

ascii_table:			; $3658c
	dc.w	$001b,$3132,$3334,$3536,$3738,$3930,$2b90,$0809
	dc.w	$5157,$4552,$5459,$5549,$4f50,$8f9a,$0d00,$4153
	dc.w	$4446,$4748,$4a4b,$4c99,$8e27,$005c,$5a58,$4356
	dc.w	$424e,$4d2c,$2e2d,$0000,$0020,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0100,$2d04,$0002,$2b00
	dc.w	$0300,$057f,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$3c06,$0028,$292f,$2a37,$3839,$3435,$3631,$3233
	dc.w	$302e
	dc.b	$0d
	dcb.b	141,0

ascii_table_shift:			; $3668c
	dc.w	$001b,$2122,$2324,$2526,$2f28,$293d,$3f90,$0809
	dc.w	$5157,$4552,$5459,$5549,$4f50,$8f9a,$0d00,$4153
	dc.w	$4446,$4748,$4a4b,$4c99,$8e2a,$007c,$5a58,$4356
	dc.w	$424e,$4d3b,$3a5f,$0000,$0020,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0100,$2d04,$0002,$2b00
	dc.w	$0300,$057f,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$3e06,$0028,$292f,$2a37,$3839,$3435,$3631,$3233
	dc.w	$302e
	dc.b	$0d
	dcb.b	141,0

ascii_table_capslock:			; $3678c
	dc.w	$001b,$3132,$3334,$3536,$3738,$3930,$2b90,$0809
	dc.w	$5157,$4552,$5459,$5549,$4f50,$8f9a,$0d00,$4153
	dc.w	$4446,$4748,$4a4b,$4c99,$8e27,$005c,$5a58,$4356
	dc.w	$424e,$4d2c,$2e2d,$0000,$0020,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0100,$2d04,$0002,$2b00
	dc.w	$0300,$057f,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$3c06,$0028,$292f,$2a37,$3839,$3435,$3631,$3233
	dc.w	$302e
	dc.b	$0d
	dcb.b	141,0

hex_key_table:			; $3688c
	dc.w	$0000,$0203,$0405,$0607,$0809,$0a01,$0000,$0000
	dc.w	$0000,$0f00,$0000,$0000,$0000,$0000,$0000,$0b00
	dc.w	$0e10,$0000,$0000,$0000,$0000,$0000,$0000,$0d00
	dc.b	$0c
	dcb.b	54,0
	dc.b	$08,$09,$0a,$05,$06,$07,$02,$03,$04,$01
	dcb.b	143,0

level_meter_gfx:			; $3698c
	dc.w	$0000,$0000,$0001,$8000,$0003,$c000,$0007,$e000
	dc.w	$000f,$f000,$001f,$f800,$003f,$fc00,$007f,$fe00
	dc.w	$00ff,$ff00,$01ff,$ff80,$03ff,$ffc0,$07ff,$ffe0
	dc.w	$0fff,$fff0,$1fff,$fff8,$3fff,$fffc,$7fff,$fffe
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff

;======================================================================
; MUSIC PLAYER - "The Blipp Blopper Muzak Routine 0.78a"
;======================================================================

voice_1_ptr:			; $369dc
	dc.l	0

voice_2_ptr:			; $369e0
	dc.l	0

voice_3_ptr:			; $369e4
	dc.l	0

voice_4_ptr:			; $369e8
	dc.l	0

; Row to be played at the next VBL: 3 x (note, sound, velocity/fx, data) + sample.
row_buffer:			; $369ec
	dc.w	$3001,$0501,$2401,$0147,$0c01,$0104,$0000

; Jump table of the music player.
player_entry_init:			; $369fa
	bra.w	player_init

player_entry_init_2:			; $369fe
	bra.w	player_init

player_entry_init_3:			; $36a02
	bra.w	player_init

player_entry_init_4:			; $36a06
	bra.w	player_init

player_entry_replay:			; $36a0a
	bra.w	player_replay

; Called once per VBL by the tracker. In: d0 = channel mask, a0 = song, a1 = row
player_entry_play_row:			; $36a0e
	bra.w	player_play_row

player_entry_init_5:			; $36a12
	bra.w	player_init

player_entry_silence:			; $36a16
	bra.w	player_silence

player_entry_init_6:			; $36a1a
	bra.w	player_init

txt_player_version:			; $36a1e
	dc.b	"The Blipp Blopper Muzak Routine 0.78a, written by Niclas Pennskog.",0,0
	dc.b	$ff,$ff

player_init:			; $36a64
	lea	song_data(pc),a0
	move.l	SONG_SOUNDS(a0),a1
	adda.l	a0,a1
	move.l	(a1),a1
	adda.l	a0,a1
	lea	voice_1(pc),a6
	move.l	a1,(a6)
	move.b	#0,V_VOL_SPEED(a6)
	move.b	#0,V_VOL_COUNT(a6)
	move.b	#0,V_PERIOD(a6)
	move.b	#0,V_VOLUME(a6)
	lea	V_ARP_TABLE(a6),a2
	move.l	a2,V_ARP_PTR(a6)
	lea	voice_2(pc),a6
	move.l	a1,(a6)
	move.b	#0,V_VOL_SPEED(a6)
	move.b	#0,V_VOL_COUNT(a6)
	move.b	#0,V_PERIOD(a6)
	move.b	#0,V_VOLUME(a6)
	lea	V_ARP_TABLE(a6),a2
	move.l	a2,V_ARP_PTR(a6)
	lea	voice_3(pc),a6
	move.l	a1,(a6)
	move.b	#0,V_VOL_SPEED(a6)
	move.b	#0,V_VOL_COUNT(a6)
	move.b	#0,V_PERIOD(a6)
	move.b	#0,V_VOLUME(a6)
	lea	V_ARP_TABLE(a6),a2
	move.l	a2,V_ARP_PTR(a6)
	move.l	SONG_STATE(a0),a4
	adda.l	a0,a4
	move.b	#1,ST_TICKS(a4)
	rts

; Stand-alone replay of the whole song, called from a VBL. Not used by the tracker.
player_replay:			; $36af2
	btst	#1,SHIFTER_SYNC.w
	bne.s	player_replay_tick
	lea	player_60hz_counter(pc),a0
	addi.w	#$d555,(a0)
	bcs.s	player_replay_tick
	rts

player_60hz_counter:			; $36b06
	dc.w	0

player_replay_tick:			; $36b08
	lea	song_data(pc),a0
	move.l	SONG_STATE(a0),a4
	adda.l	a0,a4
	subq.b	#1,ST_TICKS(a4)
	bne.s	player_replay_update
	move.b	ST_SPEED(a4),ST_TICKS(a4)
	moveq	#0,d0
	moveq	#0,d1
	move.b	ST_POSITION(a4),d0
	move.l	SONG_ORDER(a0),a1
	adda.l	a0,a1
	move.b	0(a1,d0.w),d1
	mulu.w	#PATTERN_SIZE,d1
	move.l	SONG_PATTERNS(a0),a1
	adda.l	a0,a1
	adda.w	d1,a1
	moveq	#0,d1
	move.b	ST_ROW(a4),d1
	mulu.w	#ROW_SIZE,d1
	adda.w	d1,a1
	addq.b	#1,ST_ROW(a4)
	cmpi.b	#$40,ST_ROW(a4)
	bne.s	.skip2
	addq.b	#1,d0
	move.b	ST_LENGTH(a4),d1
	cmp.b	d0,d1
	bne.s	.skip1
	move.b	ST_RESTART(a4),d0
.skip1:
	move.b	d0,ST_POSITION(a4)
	move.b	#0,ST_ROW(a4)
.skip2:
	lea	voice_1(pc),a6
	bsr.w	player_read_channel
	lea	voice_2(pc),a6
	bsr.w	player_read_channel
	lea	voice_3(pc),a6
	bsr.w	player_read_channel
	lea	voice_4(pc),a6
	bsr.w	player_start_sample

player_replay_update:			; $36b8c
	lea	voice_1(pc),a6
	bsr.w	player_update_voice
	lea	voice_2(pc),a6
	bsr.w	player_update_voice
	lea	voice_3(pc),a6
	bsr.w	player_update_voice
	bsr.w	player_build_psg_registers
	bsr.w	player_write_psg
	rts

; Write PSG registers 0-10. The ST, STE and TT repeat the two PSG addresses up to $FF88FF,
; so one movem can write them all. The Falcon does not: there it gives a bus error.
; Changes d0-d7/a0-a3.
player_write_psg:
	lea	psg_registers(pc),a0
	move.w	player_psg_loop(pc),d0
	bne.s	.one_by_one
	movem.l	(a0),d0-d7/a1-a3
	movem.l	d0-d7/a1-a3,PSG_SELECT.w
	rts
.one_by_one:
	lea	PSG_SELECT.w,a1
	moveq	#11-1,d0
	move.w	sr,-(sp)
	ori.w	#$700,sr	; no interrupt may select another register in between
.loop:
	move.b	(a0),(a1)	; register number
	move.b	2(a0),2(a1)	; value
	addq.l	#4,a0
	dbra	d0,.loop
	move.w	(sp)+,sr
	rts

player_play_row:			; $36bb8
	lea	player_channel_mask(pc),a2
	move.b	d0,(a2)
	lea	player_row_ptr(pc),a2
	move.l	a1,(a2)
	move.l	SONG_STATE(a0),a4
	adda.l	a0,a4
	lea	voice_1(pc),a6
	bsr.w	player_read_channel
	lea	voice_2(pc),a6
	bsr.w	player_read_channel
	lea	voice_3(pc),a6
	bsr.w	player_read_channel
	lea	player_channel_mask(pc),a2
	btst	#3,(a2)
	beq.s	.skip1
	lea	voice_4(pc),a6
	bsr.w	player_start_sample
.skip1:
	lea	voice_1(pc),a6
	bsr.w	player_update_voice
	lea	voice_2(pc),a6
	bsr.w	player_update_voice
	lea	voice_3(pc),a6
	bsr.w	player_update_voice
	lea	player_channel_mask(pc),a2
	btst	#0,(a2)
	bne.s	.skip2
	lea	voice_1(pc),a3
	move.b	#0,V_VOLUME(a3)
.skip2:
	lea	player_channel_mask(pc),a2
	btst	#1,(a2)
	bne.s	.skip3
	lea	voice_2(pc),a3
	move.b	#0,V_VOLUME(a3)
.skip3:
	lea	player_channel_mask(pc),a2
	btst	#2,(a2)
	bne.s	.skip4
	lea	voice_3(pc),a3
	move.b	#0,V_VOLUME(a3)
.skip4:
	bsr.w	player_build_psg_registers
	bsr.w	player_write_psg
	move.l	player_row_ptr(pc),a0
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#$ff,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	move.b	#0,(a0)+
	lea	voice_1(pc),a0
	lea	voice_2(pc),a1
	lea	voice_3(pc),a2
	lea	voice_4(pc),a3
	rts

player_row_ptr:			; $36ca4
	dc.l	0

player_channel_mask:			; $36ca8
	dc.w	0

; Read one channel event. In: a0 = song, a1 = event, a6 = voice
player_read_channel:			; $36caa
	moveq	#0,d0
	move.b	(a1)+,d0
	bmi.s	.skip
	move.b	d0,V_NOTE(a6)
.skip:
	move.b	(a1)+,d0
	beq.s	player_read_velocity_fx
	move.l	SONG_SOUNDS(a0),a3
	adda.l	a0,a3
	lsl.w	#2,d0
	move.l	0(a3,d0.w),d0
	move.l	a0,a3
	adda.w	d0,a3
	move.b	(a3)+,V_VOL_SPEED(a6)
	move.b	#0,V_VOL_COUNT(a6)
	moveq	#0,d0
	move.b	(a3)+,d0
	move.b	d0,V_PITCH_ENV(a6)
	move.b	(a3)+,V_PITCH_SPEED(a6)
	move.l	a3,(a6)
	move.l	SONG_PITCH_ENVS(a0),a3
	adda.l	a0,a3
	lsl.w	#2,d0
	move.l	0(a3,d0.w),d0
	move.l	a0,a3
	adda.w	d0,a3
	move.l	a3,V_PITCH_PTR(a6)
	bsr.w	player_set_note_period
	move.b	#0,V_ARP_NOTE_2(a6)
	move.b	#0,V_ARP_NOTE_3(a6)
	move.b	#0,V_ARP_ON(a6)
	move.b	#0,V_VELOCITY(a6)
	move.w	#0,V_PORTAMENTO(a6)
	move.b	#0,V_VIB_DEPTH(a6)

player_read_velocity_fx:			; $36d1c
	move.b	(a1)+,d0
	move.b	d0,d1
	andi.b	#$f,d0
	lsr.b	#4,d1
	tst.b	d1
	beq.s	.skip1
	subi.b	#$f,d1
	move.b	d1,V_VELOCITY(a6)
.skip1:
	tst.b	d0
	bne.s	.skip2
	tst.b	(a1)
	bne.w	fx0_arpeggio
.skip2:
	cmp.b	#1,d0
	beq.w	fx1_portamento_up
	cmp.b	#2,d0
	beq.w	fx2_portamento_down
	cmp.b	#4,d0
	beq.w	fx4_vibrato
	cmp.b	#5,d0
	beq.w	fx5_double_note
	cmp.b	#7,d0
	beq.w	fx7_buzz_bass_1
	cmp.b	#8,d0
	beq.w	fx8_buzz_bass_2
	cmp.b	#$a,d0
	beq.w	fxa_glide
	cmp.b	#$f,d0
	beq.w	fxf_tempo
	addq.l	#1,a1
	rts

; Start a sample with STE DMA sound. In: a0 = song, a1 = event, a6 = voice
player_start_sample:			; $36d80
	moveq	#0,d0
	move.b	(a1)+,d0
	beq.s	.exit
	move.b	d0,d2
	move.b	d0,V_NOTE(a6)
	move.l	SONG_SAMPLES(a0),a2
	adda.l	a0,a2
	lsl.w	#2,d0
	adda.l	d0,a2
	move.l	(a2),d0
	move.l	4(a2),d1
	add.l	a0,d0
	add.l	a0,d1
	move.l	d0,(a6)
	move.b	d0,DMASND_START_LOW.w
	lsr.l	#8,d0
	move.b	d0,DMASND_START_MID.w
	lsr.w	#8,d0
	move.b	d0,DMASND_START_HIGH.w
	move.b	d1,DMASND_END_LOW.w
	lsr.l	#8,d1
	move.b	d1,DMASND_END_MID.w
	lsr.w	#8,d1
	move.b	d1,DMASND_END_HIGH.w
	move.b	#$81,DMASND_MODE.w
	move.b	#0,DMASND_CONTROL.w
	move.b	#1,DMASND_CONTROL.w
	move.b	#$f,V_VOLUME(a6)
.exit:
	rts

unused_player_get_period:			; $36ddc
	lea	note_period_table(pc),a3
	lsl.w	#1,d0
	move.w	0(a3,d0.w),d1
	move.w	d1,V_PERIOD(a6)
	rts

player_set_note_period:			; $36dec
	moveq	#0,d0
	move.b	V_NOTE(a6),d0
	lea	note_period_table(pc),a3
	lsl.w	#1,d0
	move.w	0(a3,d0.w),d1
	move.w	d1,V_PERIOD(a6)
	rts

player_set_current_period:			; $36e02
	moveq	#0,d0
	move.b	V_CURRENT_NOTE(a6),d0
	lea	note_period_table(pc),a3
	lsl.w	#1,d0
	move.w	0(a3,d0.w),d1
	move.w	d1,V_PERIOD(a6)
	rts

fx0_arpeggio:			; $36e18
	move.b	(a1)+,d0
	move.b	d0,d1
	andi.b	#$f0,d0
	andi.b	#$f,d1
	lsr.w	#4,d0
	lea	V_ARP_TABLE(a6),a2
	move.l	a2,V_ARP_PTR(a6)
	move.b	d0,V_ARP_NOTE_2(a6)
	move.b	d1,V_ARP_NOTE_3(a6)
	move.b	#1,V_ARP_ON(a6)
	rts

unused_fx_set_volume:			; $36e3e
	move.b	(a1)+,V_VELOCITY(a6)
	rts

fx1_portamento_up:			; $36e44
	moveq	#0,d0
	move.b	(a1)+,d0
	sub.w	d0,V_PORTAMENTO(a6)
	rts

fx2_portamento_down:			; $36e4e
	moveq	#0,d0
	move.b	(a1)+,d0
	add.w	d0,V_PORTAMENTO(a6)
	rts

fx5_double_note:			; $36e58
	move.b	(a1)+,V_DOUBLE_NOTE(a6)
	rts

fx7_buzz_bass_1:			; $36e5e
	move.b	#$b,PSG_SELECT.w
	move.b	(a1)+,PSG_WRITE.w
	move.b	#$c,PSG_SELECT.w
	move.b	#0,PSG_WRITE.w
	move.b	#$d,PSG_SELECT.w
	move.b	#$a,PSG_WRITE.w
	rts

fx8_buzz_bass_2:			; $36e82
	move.b	#$b,PSG_SELECT.w
	move.b	(a1)+,PSG_WRITE.w
	move.b	#$c,PSG_SELECT.w
	move.b	#0,PSG_WRITE.w
	move.b	#$d,PSG_SELECT.w
	move.b	#$a,PSG_WRITE.w
	move.b	#0,V_MIXER(a6)
	rts

unused_fx_set_pitch_env:			; $36eac
	move.b	(a1)+,V_PITCH_ENV(a6)
	moveq	#0,d0
	move.b	V_PITCH_ENV(a6),d0
	move.l	SONG_PITCH_ENVS(a0),a3
	adda.l	a0,a3
	lsl.w	#2,d0
	move.l	0(a3,d0.w),d0
	move.l	a0,a3
	adda.w	d0,a3
	move.b	(a3)+,V_PITCH_SPEED(a6)
	move.l	a3,V_PITCH_PTR(a6)
	rts

fx4_vibrato:			; $36ed0
	move.b	(a1)+,d0
	move.b	d0,d1
	andi.b	#$f0,d0
	andi.b	#$f,d1
	lsr.b	#4,d0
	move.b	d0,V_VIB_SPEED(a6)
	move.b	d1,V_VIB_DEPTH(a6)
	move.b	#1,V_VIB_DIR(a6)
	move.b	#0,V_VIB_COUNT(a6)
	rts

fxf_tempo:			; $36ef4
	move.b	(a1),ST_SPEED(a4)
	move.b	(a1)+,ST_TICKS(a4)
	rts

fxa_glide:			; $36efe
	move.b	(a1)+,d0
	move.b	d0,d1
	andi.b	#$f0,d0
	andi.w	#$f,d1
	lsr.b	#4,d0
	move.b	d0,V_GLIDE_ON(a6)
	move.w	d0,V_GLIDE(a6)
	rts

; Silence the three voices until they get a new sound. The sound chip is updated at
; the next call to player_play_row or player_replay.
player_silence:			; $36f16
	lea	silent_volume_envelope(pc),a1
	lea	voice_1(pc),a6
	move.l	a1,(a6)
	move.b	#0,V_VOL_COUNT(a6)
	move.b	#0,V_VOLUME(a6)
	lea	voice_2(pc),a6
	move.l	a1,(a6)
	move.b	#0,V_VOL_COUNT(a6)
	move.b	#0,V_VOLUME(a6)
	lea	voice_3(pc),a6
	move.l	a1,(a6)
	move.b	#0,V_VOL_COUNT(a6)
	move.b	#0,V_VOLUME(a6)
	rts

silent_volume_envelope:
	dc.b	0,$ff

; Combine period, volume and noise from the three voices into the PSG registers.
player_build_psg_registers:			; $36f2e
	lea	psg_registers(pc),a1
	move.b	#$ff,$1e(a1)
	lea	voice_1(pc),a6
	move.w	V_PERIOD(a6),d0
	add.w	V_PORTAMENTO(a6),d0
	add.w	V_PITCH_OFFSET(a6),d0
	move.b	d0,2(a1)
	lsr.w	#8,d0
	move.b	d0,6(a1)
	move.b	V_VOLUME(a6),$22(a1)
	btst	#4,V_MIXER(a6)
	beq.s	.skip1
	bclr	#0,$1e(a1)
	move.b	#$c,$1a(a1)
.skip1:
	btst	#5,V_MIXER(a6)
	beq.s	.skip2
	bclr	#3,$1e(a1)
	move.b	#$c,$1a(a1)
.skip2:
	lea	voice_2(pc),a6
	move.w	V_PERIOD(a6),d0
	add.w	V_PORTAMENTO(a6),d0
	add.w	V_PITCH_OFFSET(a6),d0
	move.b	d0,$a(a1)
	lsr.w	#8,d0
	move.b	d0,$e(a1)
	move.b	V_VOLUME(a6),$26(a1)
	btst	#4,V_MIXER(a6)
	beq.s	.skip3
	bclr	#1,$1e(a1)
	move.b	#$c,$1a(a1)
.skip3:
	btst	#5,V_MIXER(a6)
	beq.s	.skip4
	bclr	#4,$1e(a1)
	move.b	#$c,$1a(a1)
.skip4:
	lea	voice_3(pc),a6
	move.w	V_PERIOD(a6),d0
	add.w	V_PORTAMENTO(a6),d0
	add.w	V_PITCH_OFFSET(a6),d0
	move.b	d0,$12(a1)
	lsr.w	#8,d0
	move.b	d0,$16(a1)
	move.b	V_VOLUME(a6),$2a(a1)
	btst	#4,V_MIXER(a6)
	beq.s	.skip5
	bclr	#2,$1e(a1)
	move.b	#$c,$1a(a1)
.skip5:
	btst	#5,V_MIXER(a6)
	beq.s	.exit
	bclr	#5,$1e(a1)
	move.b	#$c,$1a(a1)
.exit:
	rts

; Update one voice: envelopes, arpeggio, vibrato and glide. In: a6 = voice
player_update_voice:			; $37012
	subq.b	#1,V_VOL_COUNT(a6)
	bpl.s	.skip4
	move.b	V_VOL_SPEED(a6),V_VOL_COUNT(a6)
	move.l	(a6),a1
	move.b	(a1),d0
	cmp.b	#$ff,d0
	bne.s	.skip1
	move.b	-1(a1),d0
	bra.s	.skip2
.skip1:
	addq.l	#1,(a6)
.skip2:
	tst.b	V_VELOCITY(a6)
	beq.s	.skip3
	move.b	V_VELOCITY(a6),d1
	add.b	d1,d0
	bpl.s	.skip3
	move.b	#0,d0
.skip3:
	move.b	d0,V_VOLUME(a6)
.skip4:
	move.b	V_NOTE(a6),V_CURRENT_NOTE(a6)
	subq.b	#1,V_ARP_DELAY(a6)
	bne.s	.skip6
	move.b	#1,V_ARP_DELAY(a6)
	move.l	V_ARP_PTR(a6),a1
.repeat1:
	move.b	(a1),d0
	cmp.b	#$ff,d0
	bne.s	.skip5
	lea	V_ARP_TABLE(a6),a1
	move.l	a1,V_ARP_PTR(a6)
	bra.s	.repeat1
.skip5:
	addq.l	#1,V_ARP_PTR(a6)
	add.b	d0,V_CURRENT_NOTE(a6)
	bsr.w	player_set_current_period
.skip6:
	subq.b	#1,V_DOUBLE_NOTE(a6)
	bmi.s	.skip7
	addi.b	#$c,V_CURRENT_NOTE(a6)
	bsr.w	player_set_current_period
	bra.s	.skip8
.skip7:
	move.b	#0,V_DOUBLE_NOTE(a6)
.skip8:
	tst.b	V_VIB_DEPTH(a6)
	beq.s	.skip10
	subq.b	#1,V_VIB_COUNT(a6)
	bpl.s	.skip10
	move.b	V_VIB_SPEED(a6),V_VIB_COUNT(a6)
.repeat2:
	moveq	#0,d0
	move.b	V_VIB_POS(a6),d0
	add.b	V_VIB_DIR(a6),d0
	cmp.b	V_VIB_DEPTH(a6),d0
	bls.s	.skip9
	neg.b	V_VIB_DIR(a6)
	bra.s	.repeat2
.skip9:
	move.b	d0,V_VIB_POS(a6)
	add.w	d0,V_PERIOD(a6)
.skip10:
	tst.b	V_GLIDE_ON(a6)
	beq.s	.skip11
	moveq	#0,d0
	move.w	V_GLIDE(a6),d0
	add.w	d0,d0
	move.w	d0,V_GLIDE(a6)
	add.w	d0,V_PERIOD(a6)
.skip11:
	subq.b	#1,V_PITCH_COUNT(a6)
	bpl.s	.exit
	move.b	V_PITCH_SPEED(a6),V_PITCH_COUNT(a6)
	moveq	#0,d0
	move.l	V_PITCH_PTR(a6),a1
	move.b	(a1),d0
	lsl.w	#8,d0
	move.b	1(a1),d0
	cmp.w	#$ffff,d0
	beq.s	.exit
	move.w	d0,d1
	lsr.w	#8,d1
	move.b	d1,V_MIXER(a6)
	tst.b	d0
	bmi.s	.skip12
	andi.w	#$fff,d0
	neg.w	d0
	move.w	d0,V_PITCH_OFFSET(a6)
	bra.s	.skip13
.skip12:
	andi.w	#$fff,d0
	move.w	d0,V_PITCH_OFFSET(a6)
.skip13:
	addq.l	#2,V_PITCH_PTR(a6)
.exit:
	rts

; Digidrum replay for a plain ST, driven by a timer. Not connected yet.
digidrum_timer_handler:			; $3711e
	addi.w	#$123,PALETTE_0.w
	pea	(a0)
	move.l	usp,a0
	move.b	#$a,PSG_SELECT.w
	move.b	(a0)+,PSG_WRITE.w
	move.l	a0,usp
	lea	digidrum_samples_left(pc),a0
	subq.w	#1,(a0)
	bne.s	.skip
	lea	voice_3(pc),a0
	move.b	#0,V_VOLUME(a0)
	andi.b	#$f,MFP_TCDCR.w
.skip:
	move.l	(sp)+,a0
	rte

; 1 = write the PSG registers one by one (Falcon), 0 = with movem.
player_psg_loop:
	dc.w	0

; 1 = TT, or Falcon with a VGA monitor. They run at 60 Hz whatever SHIFTER_SYNC says.
player_always_60hz:
	dc.w	0

digidrum_samples_left:			; $37150
	dc.w	0

psg_registers:			; $37152
	dc.w	$0000,$0000,$0101,$0000,$0202,$0000,$0303,$0000
	dc.w	$0404,$0000,$0505,$0000,$0606,$0000,$0707,$f8ff
	dc.w	$0808,$0000,$0909,$0000,$0a0a,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

; PSG period for each note.
note_period_table:			; $37192
	dc.w	$0eee,$0e17,$0d4d,$0c8e,$0bd9,$0b2f,$0a8e,$09f7
	dc.w	$0967,$08e0,$0861,$07e8,$0777,$070b,$06a6,$0647
	dc.w	$05ec,$0597,$0547,$04fb,$04b3,$0470,$0430,$03f4
	dc.w	$03bb,$0385,$0353,$0323,$02f6,$02cb,$02a3,$027d
	dc.w	$0259,$0238,$0218,$01fa,$01dd,$01c2,$01a9,$0191
	dc.w	$017b,$0165,$0151,$013e,$012c,$011c,$010c,$00fd
	dc.w	$00ee,$00e1,$00d4,$00c8,$00bd,$00b2,$00a8,$009f
	dc.w	$0096,$008e,$0086,$007e,$0077,$0070,$006a,$0064
	dc.w	$005e,$0059,$0054,$004f,$004b,$0047,$0043,$003f
	dc.w	$003b,$0038,$0035,$0032,$002f,$002c,$002a,$0027
	dc.w	$0025,$0023,$0021,$001f,$001d,$001c,$001a,$0019
	dc.w	$0017,$0016,$0015,$0013,$0012,$0011,$0010,$000f

voice_1:			; $37252
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$00ff,$0100,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$00fd,$0000,$0000,$0000

voice_2:			; $3727e
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$00ff,$0100,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$00fd,$0000,$0000,$0000

voice_3:			; $372aa
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$00ff,$0100,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$00fd,$0000,$0000,$0000

voice_4:			; $372d6
	dc.w	$0000,$0000,$0000,$0000,$0000

;======================================================================
; DEFAULT SONG (same format as a .TUN file)
;======================================================================

; The default song. Exactly this block is what is loaded from and saved to .TUN files.
song_data:			; $372e0
	dc.b	"Elof"		; magic number of a .TUN file
	dc.w	$0089,$ffff,$0000	; $0089 = version of the format, not of the program
	dc.l	song_sound_table-song_data	; SONG_SOUNDS
	dc.l	song_pitch_env_table-song_data	; SONG_PITCH_ENVS
	dc.l	song_sample_table-song_data	; SONG_SAMPLES
	dc.l	song_order_list-song_data	; SONG_ORDER
	dc.l	0
	dc.l	song_patterns-song_data	; SONG_PATTERNS
	dc.l	song_state-song_data	; SONG_STATE
	dc.b	0,0,0,0,"Hej!"

; Playback state, see the ST_ constants.
song_state:			; $3730e
	dc.w	$0000,$0000,$0000,$4f6a,$6a21

; Pattern number for each song position.
song_order_list:			; $37318
	dcb.b	256,0

song_sample_table:			; $37418
	dc.l	sample_bass_drum-song_data
	dc.l	sample_bass_drum-song_data
	dc.l	sample_snare_drum-song_data
	dc.l	sample_closed_hihat-song_data
	dc.l	sample_open_hihat-song_data
	dc.l	sample_bass_drum_2-song_data
	dc.l	sample_snare_drum_2-song_data
	dc.l	sample_closed_hihat_2-song_data
	dc.l	sample_open_hihat_2-song_data
	dc.l	sample_zap-song_data
	dc.l	sample_10-song_data
	dc.l	sample_11-song_data
	dc.l	sample_12-song_data

; One offset (from song_data) per sound.
song_sound_table:			; $3744c
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0

; Sounds, $4C bytes each: volume speed, pitch envelope, pitch speed, 72 volumes, $FF.
song_sounds:			; $374d4
	dc.b	1,0,0,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	3,0,0,$f,$e,$d,$c,$b,$a,8,6,4,2,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	3,0,3,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$d,$b,9,7,5,3,1,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	2,0,3,$f,$e,$d,$c,$b,$a,8,6,4,2,1,1,2,3,4,5,6,7,8,9,$a,$b
	dc.b	$c,$d,$e,$d,$c,$b,$a,8,6,4,2,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	5,0,0,$f,$f,$f,$f,$e,$d,$c,$b,$a,9,8,7,6,5,4,3,2,1,0,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	2,0,0,$f,$e,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$e,$d,$c,$a,8,6,4,1,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,1,0,$d,$f,$f,$f,$f,$d,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,2,0,$d,$f,$f,$f,$e,$d,$c,$b,$a,9,8,6,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,3,0,$d,$f,$f,$f,$f,$d,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,0,0,$10,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,0,0,$10,$10,$10,$10,$10,$d,$a,6,4,2,1,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,0,0,$10,$10,$10,$10,$10,$e,$c,$a,8,6,4,2,1,0,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,0,0,1,2,4,6,8,$a,$c,$e,$10,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	0,7,0,$10,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff
	dc.b	1,0,0,$f,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff,$ff
	dc.b	$ff

song_pitch_env_table:			; $37eec
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0
	dc.l	0

; Pitch envelopes, $4A bytes each: words with the mixer bits (tone/noise) and pitch.
song_pitch_envs:			; $37f70
	dc.w	$1000,$1000,$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$27e3,$1957,$17e3,$1460,$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$27e3,$1afa,$1b69,$27e3,$3afa,$3a3b,$39a7,$3957,$38a7,$3460,$368d,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$27e3,$1957,$17e3,$1460,$00ff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$1002,$1003,$1004,$1005,$100a,$100f,$1014,$1023,$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$100a,$1014,$101e,$302a,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$9000,$1001,$1002,$1003,$1003,$1002,$1001,$1000,$9001,$9002,$9003,$9003,$9002,$9001,$1000,$101e
	dc.w	$901e,$1000,$1000,$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$0000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$9000,$9001,$9002,$9003,$9004,$9005,$9006,$9007,$9008,$9009,$900a,$900b,$900c,$900d,$900e,$900f
	dc.w	$9010,$9011,$9012,$9013,$9014,$9015,$9016,$9017,$9018,$9019,$901a,$901b,$901c,$901d,$901e,$901f
	dc.w	$9020,$9021,$9022,$9023,$9024
	dc.w	$9025,$9026,$9027,$9028,$9029,$902a,$902b,$902c,$902d,$902e,$902f,$9030,$9031,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$1001,$1002,$1003,$1004,$1005,$1006,$1007,$1008,$1009,$100a,$100b,$100c,$100d,$100e,$100f
	dc.w	$1010,$1011,$1012,$1013,$1014,$1015,$1016,$1017,$1018,$1019,$101a,$101b,$101c,$101d,$101e,$101f
	dc.w	$1020,$1021,$1022,$1023,$1024
	dc.w	$1025,$1026,$1027,$1028,$1029,$102a,$102b,$102c,$102d,$102e,$102f,$1030,$1031,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$1000,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,$ffff

; Patterns: 64 rows of 13 bytes. 3 x (note, sound, velocity/fx, fx data) + sample.
song_patterns:			; $3898e
	dc.b	$27,4,0,$49,$30,8,$f,6,$c,1,5,1,1
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$30,8,0,0,$18,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$27,4,0,$49,$30,8,0,0,$c,3,5,1,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$18,3,5,1,3
	dc.b	$ff,0,0,0,$2e,8,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$30,8,0,0,$c,3,5,1,3
	dc.b	$3c,3,5,1,$ff,0,0,0,$18,3,5,1,1
	dc.b	$3f,3,0,$49,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$c,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$18,3,5,1,3
	dc.b	$3f,3,0,$49,$ff,0,0,0,$ff,0,0,0,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$c,3,5,1,3
	dc.b	$ff,0,0,0,$2b,8,0,0,$18,3,5,1,3
	dc.b	$ff,0,0,0,$2e,8,0,0,$ff,0,0,0,4
	dc.b	$27,4,0,$49,$30,8,0,0,$c,1,5,1,1
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$30,8,0,0,$18,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$30,8,0,0,$c,3,5,1,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$18,3,5,1,3
	dc.b	$27,4,0,$49,$2e,8,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$33,8,0,0,$c,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$18,3,5,1,1
	dc.b	$ff,0,0,0,$30,8,0,0,$ff,0,0,0,3
	dc.b	$27,1,0,$49,$ff,0,0,0,$c,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$18,3,5,1,4
	dc.b	$27,1,0,$47,$ff,0,0,0,$ff,0,0,0,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$f,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$1b,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,4
	dc.b	$29,4,0,$47,$35,8,0,0,$11,1,5,1,1
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$33,8,0,0,$1d,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$29,4,0,$47,$35,8,0,0,$11,3,5,1,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$1d,3,5,1,3
	dc.b	$ff,0,0,0,$33,8,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$35,8,0,0,$11,3,5,1,3
	dc.b	$35,3,5,1,$ff,0,0,0,$1d,3,5,1,1
	dc.b	$41,3,0,$47,$ff,0,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$11,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$1d,3,5,1,3
	dc.b	$41,3,0,$47,$ff,0,0,0,$ff,0,0,0,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$11,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$1d,3,5,1,3
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,4
	dc.b	$29,4,0,$47,$48,8,0,0,$11,1,5,1,1
	dc.b	$ff,0,0,0,$46,8,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$43,8,0,0,$1d,3,5,1,3
	dc.b	$ff,0,0,0,$42,8,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$41,8,0,0,$11,3,5,1,2
	dc.b	$ff,0,0,0,$3f,8,0,0,$1d,3,5,1,3
	dc.b	$29,4,0,$47,$3c,8,0,0,$ff,0,0,0,3
	dc.b	$ff,0,0,0,$3a,8,0,0,$11,3,5,1,3
	dc.b	$ff,0,0,0,$37,8,0,0,$1d,3,5,1,1
	dc.b	$ff,0,0,0,$36,8,0,0,$1d,3,5,1,3
	dc.b	$29,1,0,$47,$35,8,0,0,$11,3,5,1,2
	dc.b	$ff,0,0,0,$33,8,0,0,$1d,3,5,1,4
	dc.b	$27,1,0,$47,$30,8,0,0,$ff,0,0,0,2
	dc.b	$ff,0,0,0,$2e,8,0,0,$1d,3,5,1,3
	dc.b	$ff,0,0,0,$2b,8,0,0,$18,3,5,1,2
	dc.b	$ff,0,0,0,$2e,8,0,0,$1b,3,5,1,2
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0
	dc.b	$ff,0,0,0,$ff,0,0,0,$ff,0,0,0,0

sample_bass_drum:			; $3ad4e
	incbin	"data/bass_drum.sam"

sample_snare_drum:			; $3b156
	incbin	"data/snare_drum.sam"

sample_closed_hihat:			; $3ba22
	incbin	"data/closed_hihat.sam"

sample_open_hihat:			; $3bb26
	incbin	"data/open_hihat.sam"

sample_bass_drum_2:			; $3c96e
	incbin	"data/bass_drum_2.sam"

sample_snare_drum_2:			; $3d20e
	incbin	"data/snare_drum_2.sam"

sample_closed_hihat_2:			; $3e586
	incbin	"data/closed_hihat_2.sam"

sample_open_hihat_2:			; $3eba4
	incbin	"data/open_hihat_2.sam"

sample_zap:			; $40ee2
	incbin	"data/zap.sam"

sample_10:			; $41bb8
	dc.w	0

sample_11:			; $41bba
	dc.w	0

sample_12:			; $41bbc
	dc.b	"End!"

	END
