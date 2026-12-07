#================================================================
# CE119_Lab04_25521672_TN3.asm - TN3: phep chia va doi so sang chuoi thap phan
# MSSV: 25521672 (N = 25521672, d = 2) - CE119 LAB 04
#================================================================
        .data
dpairs: .word 100, 7                    # Bang 14
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25521672, 10              # N : 10
        .word 12345, 0                  # chia cho 0
vals:   .word 0, 7, 10, 0xFFFFFFFF, 25521672, 1000000002   # Buoc 3.3 (1000000000 + d)
cvals:  .word 0xFFFFFFFF, 25521672, 9   # Cau 3.3
buf:    .space 16
msg31:  .asciiz "--- Buoc 3.1: divu_sw(42, 5) (thuong so du)\n"
msg32:  .asciiz "--- Buoc 3.2: moi cap 2 dong: divu_sw, divu (thuong so du)\n"
msg33:  .asciiz "--- Buoc 3.3: utoa / syscall 36\n"
msg34:  .asciiz "--- utoa_hw(4294967295): "
msg35:  .asciiz "--- Cau 3.3: (x * 0xCCCCCCCD) >> 35\n"
slash:  .asciiz " / "

        .text
        .globl main
main:
        # ----- Buoc 3.1: a(d) : b(d) = 42 : 5 -----
        la    $a0, msg31
        li    $v0, 4
        syscall
        li    $a0, 42
        li    $a1, 5
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair               # 0x00000008 0x00000002

        # ----- Buoc 3.2: divu_sw va divu -----
        la    $a0, msg32
        li    $v0, 4
        syscall
        la    $s0, dpairs
        li    $s1, 5
d_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_pair
        divu  $s2, $s3                 # lenh phan cung (chia 0: hi, lo giu nguyen)
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, d_loop

        # ----- Buoc 3.3: utoa -----
        la    $a0, msg33
        li    $v0, 4
        syscall
        la    $s0, vals
        li    $s1, 6
u_loop:
        lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa
        la    $a0, buf                 # chuoi do utoa tao
        li    $v0, 4
        syscall
        la    $a0, slash
        li    $v0, 4
        syscall
        move  $a0, $s2                 # doi chieu bang syscall 36
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        bne   $s1, $zero, u_loop

        # ----- kiem tra utoa_hw -----
        la    $a0, msg34
        li    $v0, 4
        syscall
        li    $a0, 0xFFFFFFFF
        la    $a1, buf
        jal   utoa_hw
        la    $a0, buf
        li    $v0, 4
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall

        # ----- Cau 3.3: chia cho 10 bang nhan nghich dao -----
        la    $a0, msg35
        li    $v0, 4
        syscall
        la    $s0, cvals
        li    $s1, 3
        li    $s4, 0xCCCCCCCD
c_loop:
        lw    $s2, 0($s0)
        multu $s2, $s4
        mfhi  $t0
        srl   $a0, $t0, 3              # thuong = hi >> 3
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        bne   $s1, $zero, c_loop

        li    $v0, 10                  # thoat
        syscall

#----------------------------------------------------------------
# Buoc 3.4 - chuong trinh do (chep sang file rieng, thay main o tren):
#   main:   li    $a0, 0xFFFFFFFF      # hoac 7
#           la    $a1, buf
#           jal   utoa                 # hoac utoa_hw
#           li    $v0, 10
#           syscall
#----------------------------------------------------------------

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

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
print_pair:
        move  $t9, $a1
        li    $v0, 34                  # in so nguyen dang hex
        syscall
        li    $a0, 32                  # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10                  # xuong dong
        li    $v0, 11
        syscall
        jr    $ra
