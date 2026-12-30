;======================================================================
; bliplib - The Blipp Blopper Muzak Routine 0.78a, written by Niclas Pennskog
;
; Extracted from the disassembly of The Blipp Blopper v0.89 (tracker.s).
; Plays .TUN files saved by v0.89 (version word $0089).
; Tunes for the older 0.74 player ($0070) must be converted first.
;
; The code is position independent: no relocation is needed.
;
; Build the replay file:
;	vasmm68k_mot -m68000 -no-opt -Fbin -o bliplib.bin bliplib.s
;
; Usage, in supervisor mode, with the tune directly after bliplib:
;	jsr	muzak			; init
;	move.l	#muzak+16,$4d2		; replay from the VBL queue
; muzak
;	incbin	"bliplib.bin"
;	incbin	"tune.tun"
;
; Offsets: +0 init, +16 replay, +20 play row (used by the tracker), +28 silence
; The number after each label is its offset in the file.
;======================================================================

; 1 = correct the 60 Hz timing, 0 = identical to the player in v0.89
FIX_60HZ	equ	1

; --- System variables ---
p_cookies	equ	$5a0

; --- Machine, the high word of the _MCH cookie ---
MACHINE_TT	equ	2
MACHINE_FALCON	equ	3

; --- Hardware registers ---
FALCON_MONITOR	equ	$ffff8006
SHIFTER_SYNC	equ	$ffff820a
PALETTE_0	equ	$ffff8240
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
MFP_TCDCR	equ	$fffffa1d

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

; --- Sizes ---
PATTERN_SIZE	equ	$340
ROW_SIZE	equ	13

;======================================================================
; ENTRY POINTS
;======================================================================

; +0: Start the tune from its stored position. Call in supervisor mode.
player_entry_init:			; $0000
	bra.w	player_init

player_entry_init_2:			; $0004
	bra.w	player_init

player_entry_init_3:			; $0008
	bra.w	player_init

player_entry_init_4:			; $000c
	bra.w	player_init

; +16: Play the tune. Call once per VBL, at 50 or 60 Hz.
player_entry_replay:			; $0010
	bra.w	player_replay

; +20: Play one row, used by the tracker. Call once per VBL.
; In: d0 = channel mask (bits 0-3), a0 = song, a1 = row (13 bytes, is cleared)
; Out: a0-a3 = voice_1 to voice_4
player_entry_play_row:			; $0014
	bra.w	player_play_row

player_entry_init_5:			; $0018
	bra.w	player_init

; +28: Clear the volumes in psg_registers.
; NOTE: does not write to the sound chip, and the next replay call sets the volumes
; again. To stop the sound, write 0 to PSG registers 8, 9 and 10 yourself.
player_entry_silence:			; $001c
	bra.w	player_silence

player_entry_init_6:			; $0020
	bra.w	player_init

txt_player_version:			; $0024
	dc.b	"The Blipp Blopper Muzak Routine 0.78a, written by Niclas Pennskog.",0,0
	dc.b	$ff,$ff

;======================================================================
; INIT AND REPLAY
;======================================================================

; Reset the three voices. The position, row and tempo stored in the tune are kept.
player_init:			; $006a
	bsr.w	player_detect_machine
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

; Find out how to write to the PSG and if the screen always runs at 60 Hz, from the high word of the _MCH cookie: 0 = ST, 1 = STE,
; 2 = TT, 3 = Falcon. Higher values are clones, where writing one by one is always safe.
; The top two bits of FALCON_MONITOR: 0 = mono, 1 = RGB, 2 = VGA, 3 = TV.
; Needs supervisor mode. Changes no registers.
player_detect_machine:			; $00fc
	movem.l	d0-d1/a0-a1,-(sp)
	lea	player_always_60hz(pc),a1
	move.w	#0,(a1)
	lea	player_psg_loop(pc),a1
	move.w	#0,(a1)
	move.l	p_cookies.w,d0
	beq.s	.exit		; no cookies: an ST or STE with an old TOS
	move.l	d0,a0
.next:
	move.l	(a0)+,d0
	beq.s	.exit		; end of the list
	move.l	(a0)+,d1
	cmpi.l	#$5f4d4348,d0	; "_MCH"
	bne.s	.next
	swap	d1
	cmpi.w	#MACHINE_TT,d1
	blo.s	.exit
	beq.s	.is_60hz
	move.w	#1,(a1)
	cmpi.w	#MACHINE_FALCON,d1
	bne.s	.exit		; a clone may not have FALCON_MONITOR
	move.b	FALCON_MONITOR.w,d0
	andi.b	#$c0,d0
	cmpi.b	#$80,d0
	bne.s	.exit
.is_60hz:
	lea	player_always_60hz(pc),a1
	move.w	#1,(a1)
.exit:
	movem.l	(sp)+,d0-d1/a0-a1
	rts

; Play one VBL of the tune. At 60 Hz, every sixth call is skipped to keep the tempo.
; Changes d0-d7/a0-a6.
player_replay:			; $0156
	move.w	player_always_60hz(pc),d0
	bne.s	.is_60hz
	btst	#1,SHIFTER_SYNC.w
	bne.s	player_replay_tick
.is_60hz:
	ifne	FIX_60HZ
	lea	player_60hz_counter(pc),a0
	addi.w	#$d555,(a0)
	endc
	ifeq	FIX_60HZ
	addi.w	#$d555,$12989e.l	; BUG: absolute address left from the original assembly
	endc
	bcs.s	player_replay_tick
	rts

player_60hz_counter:			; $0170
	dc.w	0

; Reads a new row when the tick counter reaches 0.
player_replay_tick:			; $0172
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

; Update the voices and write all PSG registers.
player_replay_update:			; $01f6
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
player_write_psg:			; $0218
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

; Same, but the row comes from the caller instead of the tune.
player_play_row:			; $024c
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

player_row_ptr:			; $032e
	dc.l	0

player_channel_mask:			; $0332
	dc.w	0

;======================================================================
; READ THE PATTERN
;======================================================================

; Read one channel event. In: a0 = song, a1 = event, a6 = voice
player_read_channel:			; $0334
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

; Velocity is in the high 4 bits ($F = full volume, 0 = no change), fx in the low 4.
player_read_velocity_fx:			; $03a6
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

; Start a sample on channel 4 with STE DMA sound (12.5 kHz mono).
; In: a0 = song, a1 = sample number, a6 = voice_4
; NOTE: no check for STE. These registers give a bus error on a plain ST.
player_start_sample:			; $040a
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

unused_player_get_period:			; $0466
	lea	note_period_table(pc),a3
	lsl.w	#1,d0
	move.w	0(a3,d0.w),d1
	move.w	d1,V_PERIOD(a6)
	rts

; Set the period from V_NOTE.
player_set_note_period:			; $0476
	moveq	#0,d0
	move.b	V_NOTE(a6),d0
	lea	note_period_table(pc),a3
	lsl.w	#1,d0
	move.w	0(a3,d0.w),d1
	move.w	d1,V_PERIOD(a6)
	rts

; Set the period from V_CURRENT_NOTE (after arpeggio and double note).
player_set_current_period:			; $048c
	moveq	#0,d0
	move.b	V_CURRENT_NOTE(a6),d0
	lea	note_period_table(pc),a3
	lsl.w	#1,d0
	move.w	0(a3,d0.w),d1
	move.w	d1,V_PERIOD(a6)
	rts

;======================================================================
; EFFECTS
;======================================================================

; Fx 0: arpeggio. Data = two intervals in semitones
fx0_arpeggio:			; $04a2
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

unused_fx_set_volume:			; $04c8
	move.b	(a1)+,V_VELOCITY(a6)
	rts

; Fx 1: raise the pitch. Data = amount
fx1_portamento_up:			; $04ce
	moveq	#0,d0
	move.b	(a1)+,d0
	sub.w	d0,V_PORTAMENTO(a6)
	rts

; Fx 2: lower the pitch. Data = amount
fx2_portamento_down:			; $04d8
	moveq	#0,d0
	move.b	(a1)+,d0
	add.w	d0,V_PORTAMENTO(a6)
	rts

; Fx 5: play one octave higher. Data = number of VBLs
fx5_double_note:			; $04e2
	move.b	(a1)+,V_DOUBLE_NOTE(a6)
	rts

; Fx 7: PSG hardware envelope as a bass sound. Data = envelope period
fx7_buzz_bass_1:			; $04e8
	move.b	#$b,PSG_SELECT.w
	move.b	(a1)+,PSG_WRITE.w
	move.b	#$c,PSG_SELECT.w
	move.b	#0,PSG_WRITE.w
	move.b	#$d,PSG_SELECT.w
	move.b	#$a,PSG_WRITE.w
	rts

; Fx 8: meant to play without the tone, but the pitch envelope turns it on again.
fx8_buzz_bass_2:			; $050c
	move.b	#$b,PSG_SELECT.w
	move.b	(a1)+,PSG_WRITE.w
	move.b	#$c,PSG_SELECT.w
	move.b	#0,PSG_WRITE.w
	move.b	#$d,PSG_SELECT.w
	move.b	#$a,PSG_WRITE.w
	move.b	#0,V_MIXER(a6)
	rts

unused_fx_set_pitch_env:			; $0536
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

; Fx 4: vibrato. Data = speed, depth
fx4_vibrato:			; $055a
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

; Fx F: tempo. Data = VBLs per row
fxf_tempo:			; $057e
	move.b	(a1),ST_SPEED(a4)
	move.b	(a1)+,ST_TICKS(a4)
	rts

; Fx A: unfinished glide. The step doubles on every VBL and is never stopped.
fxa_glide:			; $0588
	move.b	(a1)+,d0
	move.b	d0,d1
	andi.b	#$f0,d0
	andi.w	#$f,d1
	lsr.b	#4,d0
	move.b	d0,V_GLIDE_ON(a6)
	move.w	d0,V_GLIDE(a6)
	rts

;======================================================================
; SOUND OUTPUT AND ENVELOPES
;======================================================================

player_silence:			; $05a0
	lea	psg_registers(pc),a1
	move.b	#0,$22(a1)
	move.b	#0,$26(a1)
	move.b	#0,$2a(a1)
	rts

; Combine period, volume and noise from the three voices into the PSG registers.
player_build_psg_registers:			; $05b8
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
player_update_voice:			; $069c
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

;======================================================================
; DIGIDRUMS (UNFINISHED)
;======================================================================

; Digidrum replay for a plain ST, driven by a timer. Not referenced.
; USP = sample data. Plays on PSG channel C.
digidrum_timer_handler:			; $07a8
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

;======================================================================
; DATA
;======================================================================

; 1 = write the PSG registers one by one (Falcon), 0 = with movem.
player_psg_loop:			; $07da
	dc.w	0

; 1 = TT, or Falcon with a VGA monitor. They run at 60 Hz whatever SHIFTER_SYNC says.
player_always_60hz:			; $07dc
	dc.w	0

digidrum_samples_left:			; $07de
	dc.w	0

; Written by player_write_psg: a register number word, then a word with the value
; in its high byte. Only the first 11 registers (44 bytes) are used.
psg_registers:			; $07e0
	dc.w	$0000,$0000,$0101,$0000,$0202,$0000,$0303,$0000
	dc.w	$0404,$0000,$0505,$0000,$0606,$0000,$0707,$f8ff
	dc.w	$0808,$0000,$0909,$0000,$0a0a,$0000,$0000,$0000
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000

; PSG period for each note.
note_period_table:			; $0820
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

; Voice data, see the V_ constants.
voice_1:			; $08e0
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$00ff,$0100,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$00fd,$0000,$0000,$0000

voice_2:			; $090c
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$00ff,$0100,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$00fd,$0000,$0000,$0000

voice_3:			; $0938
	dc.w	$0000,$0000,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$00ff,$0100,$0000,$0000,$0000,$0000,$0000,$0000
	dc.w	$0000,$0000,$00fd,$0000,$0000,$0000

; Channel 4 only uses the first 10 bytes.
voice_4:			; $0964
	dc.w	$0000,$0000,$0000,$0000,$0000

; The .TUN file must be placed here, directly after bliplib.
song_data:			; $096e
