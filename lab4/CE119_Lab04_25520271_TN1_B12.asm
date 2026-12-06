#================================================================
# CE119 - LAB 04 - TN1 Buoc 1.2: so sanh addu va add
# MSSV: 25520271
# Cap 1: 0x7FFFFFFF + 0x00000001 ; Cap 2: 0xFFFFFFFF + 0x00000001
# Chay tung buoc (Step) de quan sat $t2. Lenh add cua cap 1 gay
# ngoai le tran so (arithmetic overflow) nen dat cuoi chuong trinh.
#================================================================
        .text
        .globl main
main:
        # addu, cap 1
        li    $t0, 0x7FFFFFFF
        li    $t1, 0x00000001
        addu  $t2, $t0, $t1             # $t2 = 0x80000000
        move  $a0, $t2
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall

        # addu, cap 2
        li    $t0, 0xFFFFFFFF
        li    $t1, 0x00000001
        addu  $t2, $t0, $t1             # $t2 = 0x00000000
        move  $a0, $t2
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall

        # add, cap 2 (-1 + 1 = 0, khong tran co dau)
        li    $t0, 0xFFFFFFFF
        li    $t1, 0x00000001
        add   $t2, $t0, $t1             # $t2 = 0x00000000
        move  $a0, $t2
        li    $v0, 34
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall

        # add, cap 1 (duong + duong ra am -> tran, MARS bao loi)
        li    $t0, 0x7FFFFFFF
        li    $t1, 0x00000001
        add   $t2, $t0, $t1             # arithmetic overflow, $t2 khong doi
        move  $a0, $t2
        li    $v0, 34
        syscall

        li    $v0, 10
        syscall
