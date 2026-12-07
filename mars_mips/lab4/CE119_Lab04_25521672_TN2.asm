#================================================================
# CE119_Lab04_25521672_TN2.asm - TN2: phep nhan dich-cong 32 x 32 -> 64 bit
# MSSV: 25521672 (N = 25521672, d = 2) - CE119 LAB 04
#================================================================
        .data
pairs:  .word 0xFFFFFFFF, 0xFFFFFFFF    # Bang 10
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25521672, 25521672        # N x N
        .word -25521672, 25521672       # (-N) x N
msg22:  .asciiz "--- Buoc 2.2: multu_sw(8, 11) (cao thap)\n"
msg23:  .asciiz "--- Buoc 2.3: moi cap 4 dong: multu_sw, multu, mult_sw, mult (cao thap)\n"

        .text
        .globl main
main:
        # ----- Buoc 2.2: x(d) x y(d) = 8 x 11 (dat breakpoint o mu_loop) -----
        la    $a0, msg22
        li    $v0, 4
        syscall
        li    $a0, 8                   # so bi nhan x = 8
        li    $a1, 11                  # so nhan   y = 11
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair               # 0x00000000 0x00000058 (= 88)

        # ----- Buoc 2.3: kiem thu 5 cap -----
        la    $a0, msg23
        li    $v0, 4
        syscall
        la    $s0, pairs
        li    $s1, 5
m_loop:
        lw    $s2, 0($s0)              # A
        lw    $s3, 4($s0)              # B
        move  $a0, $s2                 # 1) multu_sw
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair
        multu $s2, $s3                 # 2) multu (doi chieu)
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        move  $a0, $s2                 # 3) mult_sw
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair
        mult  $s2, $s3                 # 4) mult (doi chieu)
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, m_loop

        li    $v0, 10                  # thoat
        syscall

#----------------------------------------------------------------
# Buoc 2.4 - chuong trinh do (chep sang file rieng, thay main o tren):
#   main:   li    $a0, 0xFFFFFFFF      # A (do N x N: li $a0, 25521672)
#           li    $a1, 0               # B = 0 | 0xFFFFFFFF | 25521672
#           jal   multu_sw
#           li    $v0, 10
#           syscall
#   Cong thuc: so lenh = 299 + 4k (k = so bit 1 cua B);
#   N x N: + 2 lenh vi li cua N mo rong thanh lui + ori
#----------------------------------------------------------------

#----------------------------------------------------------------
# multu_sw: nhan khong dau 32 x 32 -> 64 bit theo giai thuat dich-cong (32 vong)
#   vao: $a0 = so bi nhan, $a1 = so nhan
#   ra : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
#   so bi nhan 64 bit = ($t1:$t0) ; dem vong = $t2 ; tam = $t3
#   thu tuc la, khong dung mult/multu/mul
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0                 # so bi nhan, nua thap
        move  $t1, $zero               # so bi nhan, nua cao
        move  $v0, $zero               # tich, nua thap
        move  $v1, $zero               # tich, nua cao
        li    $t2, 32
mu_loop:
        andi  $t3, $a1, 1              # buoc 1: bit 0 cua so nhan
        beq   $t3, $zero, mu_shift
        addu  $v0, $v0, $t0            # tich = tich + so bi nhan (64 bit)
        sltu  $t3, $v0, $t0            # nho tu nua thap (giong co C o TN1)
        addu  $v1, $v1, $t1
        addu  $v1, $v1, $t3
mu_shift:
        srl   $t3, $t0, 31             # buoc 2: dich trai so bi nhan 64 bit
        sll   $t1, $t1, 1
        or    $t1, $t1, $t3
        sll   $t0, $t0, 1
        srl   $a1, $a1, 1              # buoc 3: dich phai so nhan
        addi  $t2, $t2, -1
        bne   $t2, $zero, mu_loop
        jr    $ra

#----------------------------------------------------------------
# mult_sw: nhan co dau 32 x 32 -> 64 bit (tach dau, goi multu_sw)
#   vao: $a0, $a1 (bu 2) ; ra: $v0 = 32 bit thap, $v1 = 32 bit cao
#   khung 8 byte: 4($sp) = $ra, 0($sp) = $s0 (bit 31 = dau cua tich)
#----------------------------------------------------------------
mult_sw:
        addi  $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)
        xor   $s0, $a0, $a1            # dau cua tich = XOR hai bit dau
        bgez  $a0, ms_a
        subu  $a0, $zero, $a0          # |a| (subu: -2^31 van dung khi coi la khong dau)
ms_a:   bgez  $a1, ms_b
        subu  $a1, $zero, $a1          # |b|
ms_b:   jal   multu_sw
        bgez  $s0, ms_done
        nor   $v0, $v0, $zero          # doi dau tich 64 bit: dao bit roi cong 1
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        bne   $v0, $zero, ms_done      # chi nho sang nua cao khi nua thap thanh 0
        addiu $v1, $v1, 1
ms_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addi  $sp, $sp, 8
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
