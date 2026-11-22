# CE119 - Lab 03 - TN3: De quy Fibonacci va chi phi thuc thi
# MSSV: 25521672   d = 2   n(d) = 13

        .data
n:      .word   19                 # doi gia tri n o day: 0, 1, 2, 10, 13, 15, 19, 20
msg:    .asciiz "F(n) = "

        .text
        .globl main
# main: doc n, goi thu tuc, in "F(n) = <gia tri>", thoat
# Thanh ghi: $s0 = ket qua
main:
        lw    $a0, n
        jal   fib_rec              # doi thanh fib_iter de do phien ban lap
        move  $s0, $v0

        li    $v0, 4
        la    $a0, msg
        syscall
        li    $v0, 1
        move  $a0, $s0
        syscall
        li    $v0, 10
        syscall

# ------------------------------------------------------------------
# fib_rec: tinh F(n) bang de quy
# Tham so : $a0 = n (n >= 0)
# Tra ve  : $v0 = F(n)
# Thanh ghi: $s0 = n, $s1 = F(n-1), $t0; $ra, $s0, $s1 cat vao khung 12 byte
# Khung:   8($sp)=$ra  4($sp)=$s0  0($sp)=$s1
fib_rec:
        addi  $sp, $sp, -12        # mo dau (cap khung o moi lan goi)
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)

        move  $s0, $a0             # giu n qua loi goi
        slti  $t0, $a0, 2
        beq   $t0, $zero, fr_rec
fr_base:
        move  $v0, $a0             # truong hop co so: F(0)=0, F(1)=1
        j     fr_exit
fr_rec:
        addi  $a0, $s0, -1
        jal   fib_rec              # v0 = F(n-1)
        move  $s1, $v0             # giu F(n-1) qua loi goi tiep theo
        addi  $a0, $s0, -2
        jal   fib_rec              # v0 = F(n-2)
        addu  $v0, $s1, $v0        # F(n) = F(n-1) + F(n-2)
fr_exit:
        lw    $s1, 0($sp)          # ket thuc: moi duong thoat deu qua day
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addi  $sp, $sp, 12
        jr    $ra

# ------------------------------------------------------------------
# fib_iter: tinh F(n) bang vong lap (cap san, chep nguyen)
# Tham so : $a0 = n   Tra ve : $v0 = F(n)
# Thanh ghi: $t0-$t3 (thu tuc la)
fib_iter:
        move  $v0, $zero           # a = F(0)
        li    $t0, 1               # b = F(1)
        move  $t1, $zero           # i = 0
fi_loop:
        slt   $t2, $t1, $a0
        beq   $t2, $zero, fi_done
        addu  $t3, $v0, $t0        # a + b
        move  $v0, $t0
        move  $t0, $t3
        addiu $t1, $t1, 1
        j     fi_loop
fi_done:
        jr    $ra