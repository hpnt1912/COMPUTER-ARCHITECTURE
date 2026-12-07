#================================================================
# CE119_Lab04_25521672_TN1.asm - TN1: phep cong, nho va tran
# MSSV: 25521672 (N = 25521672, d = 2) - CE119 LAB 04
#================================================================
        .data
pairs:  .word 0x7FFFFFFF, 0x00000001    # 4 cap chung cua Bang 5
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0x90000000, 0xA0000000    # cap ca nhan P(2)
msg12:  .asciiz "--- Buoc 1.2: addu cap 1, addu cap 2, add cap 2 ($t2)\n"
msg13:  .asciiz "--- Buoc 1.3: tong, co (C + 2V)\n"

        .text
        .globl main
main:
        # ----- Buoc 1.2: add va addu -----
        la    $a0, msg12
        li    $v0, 4
        syscall
        li    $t0, 0x7FFFFFFF          # cap 1
        li    $t1, 0x00000001
        addu  $t2, $t0, $t1            # 0x80000000, khong bao loi
        move  $a0, $t2
        move  $a1, $zero
        jal   print_pair
        li    $t0, 0xFFFFFFFF          # cap 2
        li    $t1, 0x00000001
        addu  $t2, $t0, $t1            # 0x00000000, khong bao loi
        move  $a0, $t2
        move  $a1, $zero
        jal   print_pair
        li    $t0, 0xFFFFFFFF          # cap 2 voi add
        li    $t1, 0x00000001
        add   $t2, $t0, $t1            # -1 + 1 = 0: khong tran co dau, khong ngoai le
        move  $a0, $t2
        move  $a1, $zero
        jal   print_pair
        # add cap 1: bo dau # o 3 dong duoi de quan sat ngoai le "arithmetic overflow"
         li    $t0, 0x7FFFFFFF
         li    $t1, 0x00000001
         add   $t2, $t0, $t1

        # ----- Buoc 1.3: goi add_flags cho 5 cap -----
        la    $a0, msg13
        li    $v0, 4
        syscall
        la    $s0, pairs
        li    $s1, 5
m_loop:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   add_flags
        move  $a0, $v0                 # tong
        move  $a1, $v1                 # ma co C + 2V
        jal   print_pair
        addi  $s0, $s0, 8
        addi  $s1, $s1, -1
        bne   $s1, $zero, m_loop

        li    $v0, 10                  # thoat
        syscall

#----------------------------------------------------------------
# add_flags: cong hai so 32 bit va tinh co C, V (khong dung lenh nhanh)
#   vao: $a0 = A, $a1 = B
#   ra : $v0 = A + B (32 bit thap), $v1 = C + 2*V
#   dung: $t0-$t2 ; thu tuc la, 9 lenh
#----------------------------------------------------------------
add_flags:
        addu  $v0, $a0, $a1            # tong 32 bit, khong bao loi
        sltu  $t0, $v0, $a0            # C = 1 khi tong (khong dau) nho hon A
        xor   $t1, $a0, $v0            # bit 31 = 1 khi dau A khac dau tong
        xor   $t2, $a1, $v0            # bit 31 = 1 khi dau B khac dau tong
        and   $t1, $t1, $t2            # ca hai khac dau tong -> tran co dau
        srl   $t1, $t1, 31             # V
        sll   $t1, $t1, 1              # 2V
        or    $v1, $t0, $t1            # C + 2V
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
