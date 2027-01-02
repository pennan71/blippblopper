* Play a .TUN file

	clr.l	-(a7)
	move.w	#$20,-(a7)
	trap	#1
	addq.l	#6,a7
	move.l	d0,save_sp

	move.l	#1,d0
	jsr	muzak

	move.l	#muzak+16,$4d2

	move.w	#7,-(a7)
	trap	#1
	addq.l	#2,a7

	move.l	#0,$4d2
	bsr	stop_sound

	move.l	save_sp,-(a7)
	move.w	#$20,-(a7)
	trap	#1
	addq.l	#6,a7

	clr.w	-(a7)
	trap	#1

* Turn off the three chip voices and the sample. bliplib+28 does not do it.
* Call in supervisor mode, when bliplib is no longer in the VBL queue.
stop_sound
	move.w	sr,-(a7)
	ori.w	#$700,sr		; no interrupt may select another register
	lea	$ffff8800.w,a0
	move.b	#8,(a0)			; volume, channel 1
	move.b	#0,2(a0)
	move.b	#9,(a0)			; volume, channel 2
	move.b	#0,2(a0)
	move.b	#10,(a0)		; volume, channel 3
	move.b	#0,2(a0)
	move.w	(a7)+,sr

* An ST has no DMA sound, and writing to it gives a bus error there.
* Bit 1 in the _SND cookie = DMA sound. No cookies = an old ST.
	move.l	$5a0.w,d0
	beq.s	stop_done
	move.l	d0,a0
next_cookie
	move.l	(a0)+,d0
	beq.s	stop_done
	move.l	(a0)+,d1
	cmp.l	#$5f534e44,d0		; "_SND"
	bne.s	next_cookie
	btst	#1,d1
	beq.s	stop_done
	move.b	#0,$ffff8901.w		; stop the sample
stop_done
	rts

save_sp	ds.l	1

muzak	incbin	"..\bin\bliplib.bin"
	incbin	"..\tunes\elof_mix.tun"
	even

	end
