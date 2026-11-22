# CE119 - Lab 03 - TN2: Dao thu tu tu tai cho (reverse words in-place)
# MSSV: 25521672   d = 2   S(d) = "con tro sp luon chia het cho bon"

        .data
t1:     .asciiz "kien truc may tinh"
t2:     .asciiz "mips"
t3:     .asciiz ""
t4:     .asciiz "a bc def"
t5:     .asciiz "con tro sp luon chia het cho bon"
        .align 2
tests:  .word   t1, t2, t3, t4, t5
bar:    .asciiz "|"
nl:     .asciiz "|\n"

        .text
        .globl main
# main: goi reverse_words cho tung chuoi kiem thu, in ket qua giua hai dau |
# Thanh ghi: $s0 = con tro bang tests, $s1 = so chuoi con lai
main:
        la    $s0, tests
        li    $s1, 5
main_loop:
        beq   $s1, $zero, main_exit
        lw    $a0, 0($s0)          # a0 = dia chi chuoi hien tai
        jal   reverse_words

        li    $v0, 4               # in "|"
        la    $a0, bar
        syscall
        li    $v0, 4               # in chuoi da dao
        lw    $a0, 0($s0)
        syscall
        li    $v0, 4               # in "|\n"
        la    $a0, nl
        syscall

        addi  $s0, $s0, 4
        addi  $s1, $s1, -1
        j     main_loop
main_exit:
        li    $v0, 10
        syscall

# ------------------------------------------------------------------
# strlen: dem so ky tu truoc byte 0
# Tham so : $a0 = dia chi chuoi .asciiz
# Tra ve  : $v0 = do dai
# Thanh ghi: $t0, $t1 (thu tuc la, khong dung ngan xep)
strlen:
        move  $v0, $zero
        move  $t1, $a0
strlen_loop:
        lb    $t0, 0($t1)
        beq   $t0, $zero, strlen_done
        addi  $v0, $v0, 1
        addi  $t1, $t1, 1
        j     strlen_loop
strlen_done:
        jr    $ra

# ------------------------------------------------------------------
# rev_range: dao tai cho doan [$a0, $a1] (tinh ca hai dau)
# Tham so : $a0 = dia chi ky tu dau, $a1 = dia chi ky tu cuoi
# Tra ve  : khong
# Thanh ghi: $a0, $a1, $t0, $t1, $t2 (thu tuc la, khong dung ngan xep)
# Doan rong ($a0 >= $a1, so sanh KHONG DAU) thi khong lam gi.
rev_range:
        sltu  $t2, $a0, $a1        # lenh dau: chi chay 1 lan moi loi goi
        beq   $t2, $zero, rev_done # doan rong -> ve ngay
rev_loop:
        lb    $t0, 0($a0)
        lb    $t1, 0($a1)
        sb    $t1, 0($a0)
        sb    $t0, 0($a1)
        addi  $a0, $a0, 1
        addi  $a1, $a1, -1
        sltu  $t2, $a0, $a1        # con a0 < a1 (khong dau) thi lap tiep
        bne   $t2, $zero, rev_loop
rev_done:
        jr    $ra

# ------------------------------------------------------------------
# reverse_words: dao thu tu cac tu tai cho (dao ca chuoi, roi dao tung tu)
# Tham so : $a0 = dia chi chuoi
# Tra ve  : khong
# Thanh ghi: $s0 = con tro duyet p, $s1 = dau tu hien tai,
#            $s2 = dia chi byte 0 (cuoi chuoi), $ra -> cat vao khung 16 byte
# Khung:   12($sp)=$ra  8($sp)=$s0  4($sp)=$s1  0($sp)=$s2
reverse_words:
        addi  $sp, $sp, -16        # mo dau
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        move  $s0, $a0             # s0 = dau chuoi (sau dung lam con tro p)
        jal   strlen               # v0 = len
        addu  $s2, $s0, $v0        # s2 = dia chi byte 0
        beq   $s0, $s2, rw_exit    # chuoi rong: khong lam gi

        move  $a0, $s0             # buoc 1: dao ca chuoi
        addi  $a1, $s2, -1
        jal   rev_range

        move  $s1, $s0             # buoc 2: dao tung tu, s1 = dau tu
rw_loop:
        beq   $s0, $s2, rw_word    # het chuoi -> dao tu cuoi
        lb    $t0, 0($s0)
        li    $t1, ' '
        bne   $t0, $t1, rw_next
rw_word:
        move  $a0, $s1             # dao tu [s1, p-1]
        addi  $a1, $s0, -1
        jal   rev_range
        beq   $s0, $s2, rw_exit    # vua dao tu cuoi -> xong
        addi  $s1, $s0, 1          # tu ke tiep bat dau sau dau cach
rw_next:
        addi  $s0, $s0, 1
        j     rw_loop

rw_exit:
        lw    $s2, 0($sp)          # ket thuc: moi duong thoat deu qua day
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addi  $sp, $sp, 16
        jr    $ra