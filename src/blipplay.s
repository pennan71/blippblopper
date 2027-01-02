;======================================================================
; blipplay 0.101 - GEM player for .TUN files from The Blipp Blopper
;
; Uses the compiled replay routine (bin\bliplib.bin), like playtun.s does.
; Build it with build_bliplib.cmd first, then build_blipplay.cmd.
;
; Everything is drawn by the AES from one object tree in a window, so it runs
; in all resolutions. There is no resource file.
;======================================================================

; --- System variables ---
sysvar_nvbls	equ	$454		; word, number of slots in the VBL queue
sysvar_vblqueue	equ	$456		; address of the VBL queue
sysvar_hz_200	equ	$4ba		; 200 Hz counter
p_cookies	equ	$5a0

; --- Hardware registers ---
PSG_SELECT	equ	$ffff8800
PSG_WRITE	equ	$ffff8802
DMASND_CONTROL	equ	$ffff8901

; --- Entry points in bliplib.bin ---
BLIPLIB_INIT	equ	0
BLIPLIB_REPLAY	equ	16

; --- The .TUN file ---
TUNE_SIZE	equ	$a8e0
TUNE_MAGIC	equ	$456c6f66	; "Elof"
TUNE_VERSION	equ	$0089
SONG_VERSION	equ	4
SONG_SOUNDS	equ	$a
SONG_PATTERNS	equ	$1e
SONG_STATE	equ	$22
ST_POSITION	equ	0
ST_SPEED	equ	3
ST_TICKS	equ	4
ST_ROW	equ	5
ROW_SIZE	equ	13
ROW_SAMPLE	equ	12		; sample number for channel 4
ALL_ROWS	equ	11*64		; the file has room for 11 patterns

; --- AES calls: opcode, words in intin, words in intout, addresses in addrin ---
APPL_INIT	equ	$0a000100
APPL_EXIT	equ	$13000100
EVNT_MULTI	equ	$19100701
OBJC_DRAW	equ	$2a060101
OBJC_FIND	equ	$2b040101
FORM_ALERT	equ	$34010101
GRAF_WATCHBOX	equ	$4b040101
GRAF_MOUSE	equ	$4e010101
FSEL_INPUT	equ	$5a000202
FSEL_EXINPUT	equ	$5b000203	; from AES version $0140
WIND_CREATE	equ	$64050100
WIND_OPEN	equ	$65050100
WIND_CLOSE	equ	$66010100
WIND_DELETE	equ	$67010100
WIND_GET	equ	$68020500
WIND_SET	equ	$69060100
WIND_UPDATE	equ	$6b010100
WIND_CALC	equ	$6c060500
RSRC_OBFIX	equ	$72010101

; --- AES constants ---
MU_KEYBD	equ	1
MU_BUTTON	equ	2
MU_MESAG	equ	$10
WM_REDRAW	equ	20
WM_TOPPED	equ	21
WM_CLOSED	equ	22
WM_MOVED	equ	28
AP_TERM	equ	50
WF_NAME	equ	2
WF_WORKXYWH	equ	4
WF_CURRXYWH	equ	5
WF_TOP	equ	10
WF_FIRSTXYWH	equ	11
WF_NEXTXYWH	equ	12
WINDOW_KIND	equ	$0b		; NAME, CLOSER and MOVER
MOUSE_ARROW	equ	0
MOUSE_BEE	equ	2
MOUSE_OFF	equ	256
MOUSE_ON	equ	257

; --- Object tree ---
OBJECT_SIZE	equ	24
OB_STATE	equ	10
OB_SPEC	equ	12
OB_X	equ	16
G_BOX	equ	20
G_BUTTON	equ	26
G_STRING	equ	28
FL_BUTTON	equ	5		; SELECTABLE and EXIT
SELECTED	equ	1
DISABLED	equ	8

OBJ_STATUS	equ	4
OBJ_LOAD	equ	5
OBJ_PLAY	equ	6
OBJ_PAUSE	equ	7
OBJ_STOP	equ	8
OBJ_COUNT	equ	9

; --- tune_state ---
TUNE_NONE	equ	0
TUNE_STOPPED	equ	1
TUNE_PLAYING	equ	2
TUNE_PAUSED	equ	3

NAME_MAX	equ	24		; characters of the tune name that fit
PATH_SIZE	equ	256

;======================================================================
; START AND EXIT
;======================================================================

start:
	move.l	4(sp),a5		; basepage
	lea	stack_end,sp
	move.l	$c(a5),d0		; size of TEXT
	add.l	$14(a5),d0		; DATA
	add.l	$1c(a5),d0		; BSS
	addi.l	#$100,d0
	move.l	d0,-(sp)
	move.l	a5,-(sp)
	clr.w	-(sp)
	move.w	#$4a,-(sp)		; Mshrink
	trap	#1
	lea	12(sp),sp

	move.l	#APPL_INIT,d0
	bsr	aes
	tst.w	d0
	bmi	exit_program

	bsr	get_default_path
	bsr	measure_screen
	lea	detect_dma_sound,a0
	bsr	supexec
	lea	install_vbl,a0
	bsr	supexec
	tst.w	vbl_installed
	bne.s	.installed
	lea	alert_no_vbl_slot,a0
	bsr	alert
	bra.s	exit_gem
.installed:
	bsr	open_window
	tst.w	window
	bmi.s	exit_vbl
	bsr	main_loop

	bsr	silence
	move.w	window,intin
	move.l	#WIND_CLOSE,d0
	bsr	aes
	move.w	window,intin
	move.l	#WIND_DELETE,d0
	bsr	aes

exit_vbl:
	lea	remove_vbl,a0
	bsr	supexec
exit_gem:
	move.l	#APPL_EXIT,d0
	bsr	aes
exit_program:
	clr.w	-(sp)			; Pterm0
	trap	#1

;======================================================================
; EVENTS
;======================================================================

; Returns when the program should end.
main_loop:
	lea	intin,a0
	moveq	#16-1,d0
.clear:
	clr.w	(a0)+
	dbra	d0,.clear
	move.w	#MU_KEYBD+MU_BUTTON+MU_MESAG,intin
	move.w	#1,intin+2		; one click
	move.w	#1,intin+4		; left button
	move.w	#1,intin+6		; pressed
	move.l	#message,addrin
	move.l	#EVNT_MULTI,d0
	bsr	aes
	move.w	d0,d7			; what happened
	move.w	intout+2,d5		; mouse x
	move.w	intout+4,d6		; mouse y
	move.w	intout+10,d4		; key

	btst	#4,d7			; MU_MESAG
	beq.s	.no_message
	bsr	handle_message
	tst.w	d0
	bne.s	.quit
.no_message:
	btst	#0,d7			; MU_KEYBD
	beq.s	.no_key
	bsr	handle_key
	tst.w	d0
	bne.s	.quit
.no_key:
	btst	#1,d7			; MU_BUTTON
	beq.s	main_loop
	bsr	handle_click
	bra.s	main_loop
.quit:
	rts

; Out: d0 = 1 to end the program
handle_message:
	move.w	message,d0
	cmpi.w	#AP_TERM,d0
	beq	.quit
	move.w	message+6,d1
	cmp.w	window,d1
	bne	.done
	cmpi.w	#WM_CLOSED,d0
	beq	.quit
	cmpi.w	#WM_REDRAW,d0
	beq.s	.redraw
	cmpi.w	#WM_TOPPED,d0
	beq.s	.topped
	cmpi.w	#WM_MOVED,d0
	bne	.done

	move.w	window,intin
	move.w	#WF_CURRXYWH,intin+2
	move.l	message+8,intin+4
	move.l	message+12,intin+8
	move.l	#WIND_SET,d0
	bsr	aes
	bsr	place_tree
	bra.s	.done
.topped:
	move.w	window,intin
	move.w	#WF_TOP,intin+2
	move.l	#WIND_SET,d0
	bsr	aes
	bra.s	.done
.redraw:
	move.l	message+8,redraw_area
	move.l	message+12,redraw_area+4
	bsr	redraw
.done:
	moveq	#0,d0
	rts
.quit:
	moveq	#1,d0
	rts

; In: d4 = key from evnt_multi. Out: d0 = 1 to end the program
handle_key:
	cmpi.b	#$11,d4			; Ctrl Q
	beq.s	.quit
	cmpi.b	#"a",d4
	blo.s	.upper
	cmpi.b	#"z",d4
	bhi.s	.upper
	subi.b	#$20,d4
.upper:
	cmpi.b	#"Q",d4
	beq.s	.quit
	moveq	#OBJ_LOAD,d3
	cmpi.b	#"L",d4
	beq.s	.command
	moveq	#OBJ_PLAY,d3
	cmpi.b	#"P",d4
	beq.s	.command
	moveq	#OBJ_PAUSE,d3
	cmpi.b	#" ",d4
	beq.s	.command
	moveq	#OBJ_STOP,d3
	cmpi.b	#"S",d4
	bne.s	.done
.command:
	bsr	object_address
	btst	#3,OB_STATE+1(a0)	; DISABLED
	bne.s	.done
	bsr	do_command
.done:
	moveq	#0,d0
	rts
.quit:
	moveq	#1,d0
	rts

; In: d5/d6 = mouse position
handle_click:
	clr.w	intin			; from the root
	move.w	#1,intin+2		; and its children
	move.w	d5,intin+4
	move.w	d6,intin+6
	move.l	#tree,addrin
	move.l	#OBJC_FIND,d0
	bsr	aes
	move.w	d0,d3
	cmpi.w	#OBJ_LOAD,d3
	blt.s	.done
	bsr	object_address
	btst	#3,OB_STATE+1(a0)	; DISABLED
	bne.s	.done
	clr.w	intin
	move.w	d3,intin+2
	move.w	#SELECTED,intin+4	; inside the button
	clr.w	intin+6			; outside
	move.l	#tree,addrin
	move.l	#GRAF_WATCHBOX,d0
	bsr	aes
	tst.w	d0
	beq.s	.done			; released outside the button
	bsr	object_address
	clr.w	OB_STATE(a0)
	bsr	redraw_all
	bsr	do_command
.done:
	rts

; In: d3 = object number of the button
do_command:
	cmpi.w	#OBJ_LOAD,d3
	beq	load_tune
	cmpi.w	#OBJ_PLAY,d3
	beq.s	cmd_play
	cmpi.w	#OBJ_PAUSE,d3
	beq.s	cmd_pause

cmd_stop:
	bsr	silence
	move.w	#TUNE_STOPPED,tune_state
	bra	show_state

; Play from the beginning, or go on after a pause.
cmd_play:
	cmpi.w	#TUNE_PAUSED,tune_state
	beq.s	resume
	lea	bliplib_backup,a0
	lea	bliplib,a1
	move.w	#(bliplib_end-bliplib)/2-1,d0
.copy_bliplib:
	move.w	(a0)+,(a1)+
	dbra	d0,.copy_bliplib
	move.l	song_state,a0
	clr.b	ST_POSITION(a0)
	clr.b	ST_ROW(a0)
	move.b	song_speed,ST_SPEED(a0)
	lea	bliplib+BLIPLIB_INIT,a0
	bsr	supexec
resume:
	lea	start_replay,a0
	bsr	supexec
	move.w	#TUNE_PLAYING,tune_state
	bra	show_state

cmd_pause:
	cmpi.w	#TUNE_PAUSED,tune_state
	beq.s	resume
	bsr	silence
	move.w	#TUNE_PAUSED,tune_state
	bra	show_state

;======================================================================
; LOAD
;======================================================================

; The tune that is playing goes on until the new one has been read and checked.
load_tune:
	clr.b	file_name
	move.l	#path,addrin
	move.l	#file_name,addrin+4
	move.l	#txt_select,addrin+8
	move.l	#FSEL_INPUT,d0
	cmpi.w	#$0140,global		; AES version
	blo.s	.old_aes
	move.l	#FSEL_EXINPUT,d0
.old_aes:
	bsr	aes
	tst.w	d0
	beq	.exit
	tst.w	intout+2		; 0 = Cancel
	beq	.exit
	tst.b	file_name
	beq	.exit

	; Full name = the path up to the last backslash, and the file name
	lea	path,a0
	lea	full_name,a1
	move.l	a1,a2			; where the file name goes
.copy_path:
	move.b	(a0)+,d0
	move.b	d0,(a1)+
	beq.s	.path_done
	cmpi.b	#$5c,d0			; backslash
	bne.s	.copy_path
	move.l	a1,a2
	bra.s	.copy_path
.path_done:
	lea	file_name,a0
.copy_name:
	move.b	(a0)+,(a2)+
	bne.s	.copy_name

	moveq	#MOUSE_BEE,d0
	bsr	set_mouse
	bsr	read_file
	move.w	d0,d3
	moveq	#MOUSE_ARROW,d0
	bsr	set_mouse
	lea	alert_read_error,a0
	tst.w	d3
	bne	alert
	bsr	check_tune
	lea	alert_not_a_tune,a0
	tst.w	d0
	bne	alert

	bsr	silence
	lea	load_buffer,a0
	lea	tune,a1
	move.w	#TUNE_SIZE/4-1,d0
.copy_tune:
	move.l	(a0)+,(a1)+
	dbra	d0,.copy_tune
	lea	tune,a0
	adda.l	SONG_STATE(a0),a0
	move.l	a0,song_state
	move.b	ST_SPEED(a0),song_speed

	; The tune has no name inside the file. Show the file name without .TUN,
	; like the tracker does.
	lea	file_name,a0
	lea	tune_name,a1
	moveq	#NAME_MAX-1,d0
.name:
	move.b	(a0)+,d1
	beq.s	.name_done
	cmpi.b	#".",d1
	beq.s	.name_done
	move.b	d1,(a1)+
	dbra	d0,.name
.name_done:
	clr.b	(a1)
	move.w	#TUNE_STOPPED,tune_state
	bsr	show_state

	tst.w	has_dma_sound
	bne.s	.exit
	bsr	remove_samples
	tst.w	d0
	beq.s	.exit
	lea	alert_no_samples,a0
	bra	alert
.exit:
	rts

; Read full_name to load_buffer. Out: d0 = 0 if all of it could be read
read_file:
	clr.w	-(sp)
	pea	full_name
	move.w	#$3d,-(sp)		; Fopen
	trap	#1
	addq.l	#8,sp
	tst.l	d0
	bmi.s	.error
	move.w	d0,d3
	pea	load_buffer
	move.l	#TUNE_SIZE,-(sp)
	move.w	d3,-(sp)
	move.w	#$3f,-(sp)		; Fread
	trap	#1
	lea	12(sp),sp
	move.l	d0,d4
	move.w	d3,-(sp)
	move.w	#$3e,-(sp)		; Fclose
	trap	#1
	addq.l	#4,sp
	tst.l	d4
	bmi.s	.error
	; A file that is too short is no tune: make sure check_tune says so
	cmpi.l	#TUNE_SIZE,d4
	beq.s	.ok
	clr.l	load_buffer
.ok:
	moveq	#0,d0
	rts
.error:
	moveq	#1,d0
	rts

; Check the header, because a bad offset would crash bliplib.
; Out: d0 = 0 if load_buffer has a tune for bliplib
check_tune:
	lea	load_buffer,a0
	cmpi.l	#TUNE_MAGIC,(a0)
	bne.s	.bad
	cmpi.w	#TUNE_VERSION,SONG_VERSION(a0)
	bne.s	.bad
	lea	SONG_SOUNDS(a0),a1
	moveq	#7-1,d1			; all offsets, $0a to $22
.loop:
	move.l	(a1)+,d0
	btst	#0,d0
	bne.s	.bad
	cmpi.l	#TUNE_SIZE-6,d0
	bhi.s	.bad
	dbra	d1,.loop
	cmpi.l	#TUNE_SIZE-ALL_ROWS*ROW_SIZE,SONG_PATTERNS(a0)
	bhi.s	.bad
	moveq	#0,d0
	rts
.bad:
	moveq	#1,d0
	rts

; Without DMA sound, bliplib gives a bus error at the first sample.
; Out: d0 = 0 if there were no samples
remove_samples:
	lea	tune,a0
	adda.l	SONG_PATTERNS(a0),a0
	moveq	#0,d0
	move.w	#ALL_ROWS-1,d1
.loop:
	or.b	ROW_SAMPLE(a0),d0
	clr.b	ROW_SAMPLE(a0)
	lea	ROW_SIZE(a0),a0
	dbra	d1,.loop
	rts

; path = the current drive and folder, and *.TUN
get_default_path:
	move.w	#$19,-(sp)		; Dgetdrv
	trap	#1
	addq.l	#2,sp
	lea	path,a3
	addi.b	#"A",d0
	move.b	d0,(a3)+
	move.b	#":",(a3)+
	clr.w	-(sp)			; the current drive
	move.l	a3,-(sp)
	move.w	#$47,-(sp)		; Dgetpath
	trap	#1
	addq.l	#8,sp
.find_end:
	tst.b	(a3)+
	bne.s	.find_end
	subq.l	#1,a3
	lea	txt_mask,a0
.copy:
	move.b	(a0)+,(a3)+
	bne.s	.copy
	rts

;======================================================================
; WINDOW
;======================================================================

open_window:
	moveq	#0,d3
.fix:
	move.w	d3,intin		; characters to pixels
	move.l	#tree,addrin
	move.l	#RSRC_OBFIX,d0
	bsr	aes
	addq.w	#1,d3
	cmpi.w	#OBJ_COUNT,d3
	blo.s	.fix
	bsr	update_objects

	clr.w	intin			; the desktop
	move.w	#WF_WORKXYWH,intin+2
	move.l	#WIND_GET,d0
	bsr	aes
	movem.w	intout+2,d4-d7		; x, y, w, h

	clr.w	intin			; size of the window around the tree
	move.w	#WINDOW_KIND,intin+2
	move.l	tree+OB_X,intin+4
	move.l	tree+OB_X+4,intin+8
	move.l	#WIND_CALC,d0
	bsr	aes
	move.w	intout+6,d2		; w
	move.w	intout+8,d3		; h
	sub.w	d2,d6			; centre it
	asr.w	#1,d6
	add.w	d6,d4
	sub.w	d3,d7
	asr.w	#1,d7
	add.w	d7,d5
	movem.w	d2-d5,window_size

	move.w	#WINDOW_KIND,intin
	bsr.s	.set_area
	move.l	#WIND_CREATE,d0
	bsr	aes
	move.w	d0,window
	bmi.s	.exit

	move.w	d0,intin
	move.w	#WF_NAME,intin+2
	move.l	#txt_title,intin+4
	move.l	#WIND_SET,d0
	bsr	aes

	moveq	#MOUSE_ARROW,d0
	bsr	set_mouse
	move.w	window,intin
	bsr.s	.set_area
	move.l	#WIND_OPEN,d0
	bsr	aes
	bsr	place_tree
.exit:
	rts
.set_area:
	move.l	window_position,intin+2
	move.l	window_size,intin+6
	rts

; Put the object tree in the work area of the window.
place_tree:
	move.w	window,intin
	move.w	#WF_WORKXYWH,intin+2
	move.l	#WIND_GET,d0
	bsr	aes
	move.l	intout+2,tree+OB_X
	move.l	intout+6,tree+OB_X+4
	rts

; Show tune_state in the window.
show_state:
	bsr	update_objects
redraw_all:
	move.l	tree+OB_X,redraw_area
	move.l	tree+OB_X+4,redraw_area+4

; Draw the part of the tree that is inside both redraw_area and the visible
; parts of the window. Changes d0-d2/a0-a2.
redraw:
	movem.l	d3-d7,-(sp)
	move.w	#1,intin		; BEG_UPDATE
	move.l	#WIND_UPDATE,d0
	bsr	aes
	move.w	#MOUSE_OFF,d0
	bsr	set_mouse
	moveq	#WF_FIRSTXYWH,d3
.loop:
	move.w	window,intin
	move.w	d3,intin+2
	move.l	#WIND_GET,d0
	bsr	aes
	movem.w	intout+2,d4-d7
	move.w	d6,d0
	or.w	d7,d0
	beq.s	.done			; no more rectangles

	add.w	d4,d6			; right and bottom edge
	add.w	d5,d7
	movem.w	redraw_area,d0-d2/a0
	add.w	d0,d2
	move.w	a0,a1
	add.w	d1,a1
	cmp.w	d0,d4
	bge.s	.left
	move.w	d0,d4
.left:
	cmp.w	d1,d5
	bge.s	.top
	move.w	d1,d5
.top:
	cmp.w	d2,d6
	ble.s	.right
	move.w	d2,d6
.right:
	move.w	a1,d0
	cmp.w	d0,d7
	ble.s	.bottom
	move.w	d0,d7
.bottom:
	sub.w	d4,d6
	ble.s	.next
	sub.w	d5,d7
	ble.s	.next
	clr.w	intin			; from the root
	move.w	#1,intin+2		; and its children
	movem.w	d4-d7,intin+4
	move.l	#tree,addrin
	move.l	#OBJC_DRAW,d0
	bsr	aes
.next:
	moveq	#WF_NEXTXYWH,d3
	bra	.loop
.done:
	move.w	#MOUSE_ON,d0
	bsr	set_mouse
	clr.w	intin			; END_UPDATE
	move.l	#WIND_UPDATE,d0
	bsr	aes
	movem.l	(sp)+,d3-d7
	rts

; Set the status text, and disable the buttons that do nothing now.
update_objects:
	move.w	tune_state,d0
	lsl.w	#4,d0
	lea	state_table,a0
	adda.w	d0,a0
	move.l	(a0)+,tree+OBJ_STATUS*OBJECT_SIZE+OB_SPEC
	move.w	(a0)+,tree+OBJ_LOAD*OBJECT_SIZE+OB_STATE
	move.w	(a0)+,tree+OBJ_PLAY*OBJECT_SIZE+OB_STATE
	move.w	(a0)+,tree+OBJ_PAUSE*OBJECT_SIZE+OB_STATE
	move.w	(a0)+,tree+OBJ_STOP*OBJECT_SIZE+OB_STATE
	rts

; In: d3 = object number. Out: a0
object_address:
	move.w	d3,d0
	mulu.w	#OBJECT_SIZE,d0
	lea	tree,a0
	adda.l	d0,a0
	rts

;======================================================================
; SOUND
;======================================================================

; Called by the system on every VBL.
vbl_replay:
	tst.w	replay_on
	beq.s	.exit
	movem.l	d0-d7/a0-a6,-(sp)
	tst.w	screen_50hz
	bne.s	.play

	; Not 50 Hz: use the 200 Hz counter to play 50 times a second. This is also right
	; for the 71 Hz of a monochrome monitor, which bliplib itself cannot handle.
	move.l	sysvar_hz_200.w,d0
	move.l	d0,d1
	sub.l	last_hz_200,d0
	move.l	d1,last_hz_200
	add.w	replay_time,d0
	cmpi.w	#4,d0
	blo.s	.not_yet
	cmpi.w	#8,d0
	bls.s	.in_time
	moveq	#8,d0			; no more than one call behind
.in_time:
	subq.w	#4,d0
	move.w	d0,replay_time

	; bliplib skips every sixth call if it thinks this is 60 Hz. Then neither the
	; tick counter nor the row has changed, and it needs one more call.
.play:
	move.l	song_state,a5
	move.w	ST_TICKS(a5),-(sp)
	jsr	bliplib+BLIPLIB_REPLAY
	move.w	(sp)+,d0
	cmp.w	ST_TICKS(a5),d0
	bne.s	.done
	jsr	bliplib+BLIPLIB_REPLAY
	bra.s	.done
.not_yet:
	move.w	d0,replay_time
.done:
	movem.l	(sp)+,d0-d7/a0-a6
.exit:
	rts

; Supervisor mode
start_replay:
	move.l	sysvar_hz_200.w,last_hz_200
	clr.w	replay_time
	move.w	#1,replay_on
	rts

; Stop calling bliplib and turn off the sound. The entry at +28 in bliplib
; does not write to the sound chip.
silence:
	lea	.supervisor,a0
	bra	supexec
.supervisor:
	clr.w	replay_on
	move.w	sr,-(sp)
	ori.w	#$700,sr		; no interrupt may select another register in between
	moveq	#8,d0			; volume of channel 1-3
.loop:
	move.b	d0,PSG_SELECT.w
	move.b	#0,PSG_WRITE.w
	addq.w	#1,d0
	cmpi.w	#11,d0
	blo.s	.loop
	move.w	(sp)+,sr
	tst.w	has_dma_sound
	beq.s	.exit
	move.b	#0,DMASND_CONTROL.w
.exit:
	rts

; Put vbl_replay in a free slot in the VBL queue. The first one belongs to GEM.
; Supervisor mode
install_vbl:
	move.w	sysvar_nvbls.w,d0
	subq.w	#2,d0
	bmi.s	.exit
	move.l	sysvar_vblqueue.w,a0
.loop:
	addq.l	#4,a0
	tst.l	(a0)
	beq.s	.found
	dbra	d0,.loop
.exit:
	rts
.found:
	move.l	#vbl_replay,(a0)
	move.l	a0,vbl_slot
	move.w	#1,vbl_installed
	rts

; Supervisor mode
remove_vbl:
	clr.w	replay_on
	move.l	vbl_slot,a0
	cmpi.l	#vbl_replay,(a0)
	bne.s	.exit
	clr.l	(a0)
.exit:
	rts

; Bit 1 in the _SND cookie = DMA sound. Without cookies, it is an old ST.
; Supervisor mode
detect_dma_sound:
	move.l	p_cookies.w,d0
	beq.s	.exit
	move.l	d0,a0
.next:
	move.l	(a0)+,d0
	beq.s	.exit
	move.l	(a0)+,d1
	cmpi.l	#$5f534e44,d0		; "_SND"
	bne.s	.next
	btst	#1,d1
	beq.s	.exit
	move.w	#1,has_dma_sound
.exit:
	rts

; Set screen_50hz if there are about 50 VBLs a second.
measure_screen:
	bsr.s	.vsync
	lea	.read_timer,a0
	bsr	supexec
	move.l	last_hz_200,d4
	moveq	#20-1,d3
.loop:
	bsr.s	.vsync
	dbra	d3,.loop
	lea	.read_timer,a0
	bsr	supexec
	move.l	last_hz_200,d0
	sub.l	d4,d0			; 80 at 50 Hz, 67 at 60 Hz, 56 at 71 Hz
	cmpi.l	#74,d0
	blo.s	.exit
	move.w	#1,screen_50hz
.exit:
	rts
.vsync:
	move.w	#37,-(sp)		; Vsync
	trap	#14
	addq.l	#2,sp
	rts
.read_timer:
	move.l	sysvar_hz_200.w,last_hz_200
	rts

;======================================================================
; SYSTEM CALLS
;======================================================================

; Call the routine a0 in supervisor mode. bliplib's init changes a4 and a6 too.
supexec:
	movem.l	d3-d7/a3-a6,-(sp)
	move.l	a0,-(sp)
	move.w	#38,-(sp)		; Supexec
	trap	#14
	addq.l	#6,sp
	movem.l	(sp)+,d3-d7/a3-a6
	rts

; In: d0 = mouse form
set_mouse:
	move.w	d0,intin
	clr.l	addrin
	move.l	#GRAF_MOUSE,d0
	bra.s	aes

; In: a0 = text
alert:
	move.w	#1,intin		; default button
	move.l	a0,addrin
	move.l	#FORM_ALERT,d0

; In: d0 = one of the AES calls above. Out: d0 = intout. Changes d0-d2/a0-a2.
aes:
	lea	aes_control+10,a0
	clr.w	-(a0)
	moveq	#4-1,d1
.loop:
	moveq	#0,d2
	move.b	d0,d2
	move.w	d2,-(a0)
	lsr.l	#8,d0
	dbra	d1,.loop
	move.l	#aes_parameters,d1
	move.w	#200,d0
	trap	#2
	move.w	intout,d0
	rts

;======================================================================
; DATA
;======================================================================

aes_parameters:
	dc.l	aes_control,global,intin,intout,addrin,addrout

; Positions and sizes are in characters. The high byte is extra pixels.
; Next, first child, last child, type, flags, state, spec, x, y, w, h
tree:
	dc.w	-1,1,8,G_BOX,0,0
	dc.l	$1100
	dc.w	0,0,35,$0407
	dc.w	2,-1,-1,G_STRING,0,0
	dc.l	txt_tune
	dc.w	2,1,7,1
	dc.w	3,-1,-1,G_STRING,0,0
	dc.l	tune_name
	dc.w	10,1,NAME_MAX,1
	dc.w	4,-1,-1,G_STRING,0,0
	dc.l	txt_status
	dc.w	2,$0402,7,1
	dc.w	5,-1,-1,G_STRING,0,0
	dc.l	txt_no_tune
	dc.w	10,$0402,NAME_MAX,1
	dc.w	6,-1,-1,G_BUTTON,FL_BUTTON,0
	dc.l	txt_load
	dc.w	2,5,7,$0401
	dc.w	7,-1,-1,G_BUTTON,FL_BUTTON,0
	dc.l	txt_play
	dc.w	10,5,7,$0401
	dc.w	8,-1,-1,G_BUTTON,FL_BUTTON,0
	dc.l	txt_pause
	dc.w	18,5,7,$0401
	dc.w	0,-1,-1,G_BUTTON,FL_BUTTON+$20,0	; $20 = LASTOB
	dc.l	txt_stop
	dc.w	26,5,7,$0401

; For each tune_state: status text, and the state of Load, Play, Pause and Stop.
state_table:
	dc.l	txt_no_tune
	dc.w	0,DISABLED,DISABLED,DISABLED,0,0
	dc.l	txt_stopped
	dc.w	0,0,DISABLED,DISABLED,0,0
	dc.l	txt_playing
	dc.w	0,DISABLED,0,0,0,0
	dc.l	txt_paused
	dc.w	0,0,0,0,0,0

tune_state:
	dc.w	TUNE_NONE

txt_title:
	dc.b	" Blipp Blopper Player 0.101 ",0
txt_select:
	dc.b	"Load a tune",0
txt_tune:
	dc.b	"Tune:",0
txt_status:
	dc.b	"Status:",0
txt_load:
	dc.b	"Load",0
txt_play:
	dc.b	"Play",0
txt_pause:
	dc.b	"Pause",0
txt_stop:
	dc.b	"Stop",0
txt_no_tune:
	dc.b	"No tune loaded",0
txt_stopped:
	dc.b	"Stopped",0
txt_playing:
	dc.b	"Playing",0
txt_paused:
	dc.b	"Paused",0
txt_mask:
	dc.b	$5c,"*.TUN",0		; $5c = backslash

alert_read_error:
	dc.b	"[1][The file could not be read.][ OK ]",0
alert_not_a_tune:
	dc.b	"[1][This is no tune from|The Blipp Blopper 0.89|or later.][ OK ]",0
alert_no_samples:
	dc.b	"[1][This tune has samples, but|this computer has no DMA|sound. Only the sound chip|will be heard.][ OK ]",0
alert_no_vbl_slot:
	dc.b	"[3][Another program uses all|slots in the VBL queue.|blipplay cannot start.][ Quit ]",0
	even

; An untouched copy of bliplib. It is copied over the one that plays when a tune
; starts from the beginning, because init does not reset all of bliplib's variables.
bliplib_backup:
	incbin	"..\bin\bliplib.bin"

; The tune must come directly after bliplib.
bliplib:
	incbin	"..\bin\bliplib.bin"
bliplib_end:
tune:
	ds.b	TUNE_SIZE

;======================================================================
	section	bss,bss
;======================================================================

aes_control:
	ds.w	5
global:
	ds.w	15
intin:
	ds.w	16
intout:
	ds.w	7
addrin:
	ds.l	3
addrout:
	ds.l	1
message:
	ds.w	8

window:
	ds.w	1
window_size:
	ds.w	2
window_position:
	ds.w	2
redraw_area:
	ds.w	4

has_dma_sound:
	ds.w	1
screen_50hz:
	ds.w	1
replay_on:				; 1 = vbl_replay calls bliplib
	ds.w	1
replay_time:				; 200 Hz ticks since the last call
	ds.w	1
last_hz_200:
	ds.l	1
vbl_slot:
	ds.l	1
vbl_installed:
	ds.w	1

song_state:				; address of the playback state in the tune
	ds.l	1
song_speed:				; the speed stored in the file
	ds.b	1
tune_name:
	ds.b	NAME_MAX+1
path:
	ds.b	PATH_SIZE
file_name:
	ds.b	PATH_SIZE
full_name:
	ds.b	PATH_SIZE*2
	even
load_buffer:
	ds.b	TUNE_SIZE
	ds.b	4096
stack_end:

	end
