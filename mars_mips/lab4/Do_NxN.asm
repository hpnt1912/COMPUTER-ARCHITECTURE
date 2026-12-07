#================================================================
# Do_NxN.asm - chuong trinh do Buoc 2.4 (chi dung de do, khong nop)
# Do so lenh multu_sw voi A = B = N = 25521672
#================================================================
        .text
        .globl main
main:
        li    $a0, 25521672            # A = N (li 32 bit -> lui + ori)
        li    $a1, 25521672            # B = N
        jal   multu_sw
        li    $v0, 10                  # thoat
        syscall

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
