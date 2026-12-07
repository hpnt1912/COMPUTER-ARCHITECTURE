#================================================================
# Do_utoa.asm - chuong trinh do Buoc 3.4 (chi dung de do, khong nop)
# Mac dinh: utoa(4294967295) -> ky vong 4460 lenh
# Doi gia tri / ham o 2 dong danh dau (*) de do cac truong hop khac:
#   utoa(7) = 432 ; utoa_hw(4294967295) = 175 ; utoa_hw(7) = 39
#================================================================
        .data
buf:    .space 16
        .text
        .globl main
main:
        li    $a0, 0xFFFFFFFF          # (*) gia tri: 0xFFFFFFFF hoac 7
        la    $a1, buf
        jal   utoa                     # (*) utoa hoac utoa_hw
        li    $v0, 10                  # thoat
        syscall

#----------------------------------------------------------------
# divu_sw: chia khong dau 32 bit theo giai thuat trong slide (33 buoc)
#   vao: $a0 = so bi chia, $a1 = so chia
#   ra : $v0 = thuong, $v1 = so du ; chia cho 0: $v0 = 0xFFFFFFFF, $v1 = $a0
#   so du 64 bit = ($t1:$t0), so chia 64 bit = ($t3:$t2), dem = $t4, tam = $t5
#   thu tuc la, khong dung div/divu
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, du_start     # kiem tra chia cho 0
        li    $v0, -1
        move  $v1, $a0
        jr    $ra
du_start:
        move  $t0, $a0                 # so du = so bi chia (nua cao = 0)
        move  $t1, $zero
        move  $t2, $zero               # so chia dat o nua cao
        move  $t3, $a1
        move  $v0, $zero               # thuong = 0
        li    $t4, 33
du_loop:
        sll   $v0, $v0, 1              # dich trai thuong
        sltu  $t5, $t1, $t3            # so sanh 64 bit: so du < so chia ?
        bne   $t5, $zero, du_next
        bne   $t1, $t3, du_sub
        sltu  $t5, $t0, $t2
        bne   $t5, $zero, du_next
du_sub:
        sltu  $t5, $t0, $t2            # muon tu nua thap
        subu  $t0, $t0, $t2            # so du = so du - so chia (64 bit)
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        ori   $v0, $v0, 1              # bit thuong = 1
du_next:
        sll   $t5, $t3, 31             # dich phai so chia 64 bit
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1
        addi  $t4, $t4, -1
        bne   $t4, $zero, du_loop
        move  $v1, $t0                 # so du (nua cao luon = 0)
        jr    $ra

#----------------------------------------------------------------
# utoa: doi so khong dau sang chuoi thap phan
#   vao: $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra : $v0 = so chu so ; chuoi ket thuc bang byte 0
#   goi: divu_sw, rev_range
#   khung 16 byte: $ra, $s0 (gia tri con lai), $s1 (vung dem), $s2 (so chu so)
#----------------------------------------------------------------
utoa:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
ut_loop:                               # do-while: gia tri 0 -> "0"
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        move  $s0, $v0                 # gia tri = thuong
        addi  $t0, $v1, 48             # '0' + so du
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, ut_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)            # ket thuc chuoi
        move  $a0, $s1                 # dao chuoi chu so
        move  $a1, $zero
        addi  $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# utoa_hw: nhu utoa, chi thay loi goi divu_sw bang divu, mflo, mfhi (de do)
#   vao: $a0 = gia tri, $a1 = vung dem ; ra: $v0 = so chu so
#   khung 16 byte: $ra, $s0, $s1, $s2
#----------------------------------------------------------------
utoa_hw:
        addi  $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)
        move  $s0, $a0
        move  $s1, $a1
        move  $s2, $zero
uh_loop:
        li    $t2, 10
        divu  $s0, $t2                 # lenh chia phan cung
        mflo  $s0                      # gia tri = thuong
        mfhi  $v1                      # so du
        addi  $t0, $v1, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addi  $s2, $s2, 1
        bne   $s0, $zero, uh_loop
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)
        move  $a0, $s1
        move  $a1, $zero
        addi  $a2, $s2, -1
        jal   rev_range
        move  $v0, $s2
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra

#----------------------------------------------------------------
# rev_range (LAB 03): dao nguoc cac byte trong doan [l, r] cua chuoi
#   vao: $a0 = dia chi chuoi, $a1 = l, $a2 = r ; khong tra ve gia tri
#   dung: $t0-$t4 ; thu tuc la
#----------------------------------------------------------------
rev_range:
rr_loop:
        slt   $t0, $a1, $a2            # con l < r ?
        beq   $t0, $zero, rr_done
        addu  $t1, $a0, $a1            # &s[l]
        addu  $t2, $a0, $a2            # &s[r]
        lb    $t3, 0($t1)
        lb    $t4, 0($t2)
        sb    $t4, 0($t1)              # hoan doi s[l], s[r]
        sb    $t3, 0($t2)
        addi  $a1, $a1, 1
        addi  $a2, $a2, -1
        j     rr_loop
rr_done:
        jr    $ra
