;    ; ==========================================================
;    ; 8086 WORKBENCH - Main Menu + University GPA Calculator
;    ; emu8086-web COM template
;    ; ==========================================================
;    org 100h
;    JMP main_menu
;    ; --- متغيرات وثوابت حاسبة المعدل (كما هي تماماً) ---
;    currentCoef DB 4
;    
;    ASDCoef  EQU 4
;    ARCHCoef EQU 3
;    MNCoef   EQU 2
;    PetSCoef EQU 2
;    SICoef   EQU 2
;    OOPCoef  EQU 4
;    PMCoef   EQU 1
;    ; --- نصوص الشاشة الرئيسية (Main Menu) ---
;    menuTitle   DB '8086 WORKBENCH$'
;    menuSub     DB 'ASSEMBLY TOOLKIT & GPA CALCULATOR$'
;    
;    opt1Title   DB '01  Assembly Toolkit$'
;    opt1Desc    DB '    Number conversions and utilities$'
;    
;    opt2Title   DB '02  University GPA Calculator$'
;    opt2Desc    DB '    Calculate weighted academic averages$'
;    
;    opt3Title   DB '03  Exit$'
;    opt3Desc    DB '    Close the application$'
;    
;    footerStr   DB '8086 WORKBENCH  *  VERSION 1.0$'
;    promptStr   DB 'Select an option [1-3]: _$'
;    
;    toolkitMsg  DB 'Assembly Toolkit - Coming Soon!$'
;    pressKeyMsg DB 'Press any key to return to Main Menu...$'
;    
;    mLineTop    DB 0C9h, 52 DUP(0CDh), 0BBh, '$'
;    mLineBot    DB 0C8h, 52 DUP(0CDh), 0BCh, '$'
;    mLineThin   DB 0C7h, 52 DUP(0C4h), 0B6h, '$'
;    mSideBar    DB 0BAh, '$'
;    
;    ; --- متغيرات ونصوص واجهة حاسبة المعدل (Dark TUI) ---
;    curRow    DB 0
;    curCol    DB 0
;    EXAM_COL  EQU 37
;    TD_COL    EQU 48
;    TP_COL    EQU 59
;    
;    lineTop   DB 0C9h, 50 DUP(0CDh), 0BBh, '$'
;    lineMid   DB 0CCh, 50 DUP(0CDh), 0B9h, '$'
;    lineThin  DB 0C7h, 50 DUP(0C4h), 0B6h, '$'
;    lineBot   DB 0C8h, 50 DUP(0CDh), 0BCh, '$'
;    sideBar   DB 0BAh, '$'
;    
;    titleStr  DB '           UNIVERSITY GPA CALCULATOR              $'
;    headerStr DB '  SUBJECT (COEF)     EXAM       TD         TP     $'
;    
;    lblASD    DB 'ASD   (x4)$'
;    lblOOP    DB 'OOP   (x4)$'
;    lblARCH   DB 'ARCH  (x3)$'
;    lblPROB   DB 'PROB  (x2)$'
;    lblMN     DB 'MN    (x2)$'
;    lblSI     DB 'SI    (x2)$'
;    lblPM     DB 'PM    (x1)$'
;    
;    bracketL  DB '[ $'
;    bracketR  DB ' ]$'
;    naStr     DB '  --  $'
;    
;    initGpa   DB 'FINAL GPA :   --.-- / 20$'
;    resultLbl DB 'FINAL GPA :   $'
;    outOfLbl  DB ' / 20$'
;    hintStr   DB 'Input: 2 digits (00-20)  |  >20 clears field$'
;    
;    ; ==========================================================
;    ; 1) الإجراءات المشتركة للرسم والشاشة
;    ; ==========================================================
;    SetCursor PROC
;        PUSH AX
;        PUSH BX
;        MOV AH, 02h
;        MOV BH, 00h
;        INT 10h
;        POP BX
;        POP AX
;        RET
;    SetCursor ENDP
;    
;    ; DrawRect: CH=row1, CL=col1, DH=row2, DL=col2, BH=attr
;    DrawRect PROC
;        PUSH AX
;        MOV AX, 0600h
;        INT 10h
;        POP AX
;        RET
;    DrawRect ENDP
;    
;    ; PrintStrAt: DH=row, DL=col, SI=string offset
;    PrintStrAt PROC
;        PUSH AX
;        PUSH DX
;        CALL SetCursor
;        MOV DX, SI
;        MOV AH, 09h
;        INT 21h
;        POP DX
;        POP AX
;        RET
;    PrintStrAt ENDP
;    
;    ; ==========================================================
;    ; 2) إجراءات القائمة الرئيسية
;    ; ==========================================================
;    DrawMenuBorders PROC
;        PUSH CX
;        PUSH DX
;        PUSH SI
;        MOV SI, OFFSET mSideBar
;        MOV DH, 2
;    m_side_loop:
;        CMP DH, 23
;        JE m_side_done
;        MOV DL, 13
;        CALL PrintStrAt
;        MOV DL, 66
;        CALL PrintStrAt
;        INC DH
;        JMP m_side_loop
;    m_side_done:
;        POP SI
;        POP DX
;        POP CX
;        RET
;    DrawMenuBorders ENDP
;    
;    DrawCard PROC
;        MOV CL, 16
;        MOV DL, 63
;        CALL DrawRect
;        RET
;    DrawCard ENDP
;    
;    DrawMainMenu PROC
;        MOV CX, 0000h
;        MOV DX, 184Fh
;        MOV BH, 07h
;        CALL DrawRect
;    
;        MOV CH, 1
;        MOV CL, 13
;        MOV DH, 23
;        MOV DL, 66
;        MOV BH, 0Bh
;        CALL DrawRect
;    
;        MOV DH, 1
;        MOV DL, 13
;        MOV SI, OFFSET mLineTop
;        CALL PrintStrAt
;    
;        MOV DH, 5
;        MOV DL, 13
;        MOV SI, OFFSET mLineThin
;        CALL PrintStrAt
;    
;        MOV DH, 19
;        MOV DL, 13
;        MOV SI, OFFSET mLineThin
;        CALL PrintStrAt
;    
;        MOV DH, 23
;        MOV DL, 13
;        MOV SI, OFFSET mLineBot
;        CALL PrintStrAt
;    
;        CALL DrawMenuBorders
;    
;        MOV DH, 2
;        MOV DL, 33
;        MOV SI, OFFSET menuTitle
;        CALL PrintStrAt
;    
;        MOV DH, 4
;        MOV DL, 23
;        MOV SI, OFFSET menuSub
;        CALL PrintStrAt
;    
;        ; Option 01
;        MOV CH, 7
;        MOV DH, 9
;        MOV BH, 1Fh
;        CALL DrawCard
;        MOV DH, 7
;        MOV DL, 19
;        MOV SI, OFFSET opt1Title
;        CALL PrintStrAt
;        MOV DH, 9
;        MOV DL, 19
;        MOV SI, OFFSET opt1Desc
;        CALL PrintStrAt
;    
;        ; Option 02 (Highlighted)
;        MOV CH, 11
;        MOV DH, 13
;        MOV BH, 3Fh
;        CALL DrawCard
;        MOV DH, 11
;        MOV DL, 19
;        MOV SI, OFFSET opt2Title
;        CALL PrintStrAt
;        MOV DH, 13
;        MOV DL, 19
;        MOV SI, OFFSET opt2Desc
;        CALL PrintStrAt
;    
;        ; Option 03
;        MOV CH, 15
;        MOV DH, 17
;        MOV BH, 1Fh
;        CALL DrawCard
;        MOV DH, 15
;        MOV DL, 19
;        MOV SI, OFFSET opt3Title
;        CALL PrintStrAt
;        MOV DH, 17
;        MOV DL, 19
;        MOV SI, OFFSET opt3Desc
;        CALL PrintStrAt
;    
;        MOV DH, 20
;        MOV DL, 25
;        MOV SI, OFFSET footerStr
;        CALL PrintStrAt
;    
;        MOV DH, 22
;        MOV DL, 27
;        MOV SI, OFFSET promptStr
;        CALL PrintStrAt
;        RET
;    DrawMainMenu ENDP
;    
;    ; ==========================================================
;    ; 3) إجراءاتك الأصلية الثلاثة (مع مسح الخانة عند > 20)
;    ; ==========================================================
;    CumulativeExamAdd PROC
;    retry_exam:
;        CALL ClearField
;        MOV DH, curRow
;        MOV DL, curCol
;        CALL SetCursor
;    
;    read_exam_t:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_exam_t
;        CMP AL, '9'
;        JA read_exam_t
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;        MOV BL, 10
;        MUL BL
;        MOV BL, AL
;        XOR AL, AL
;    
;    read_exam_u:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_exam_u
;        CMP AL, '9'
;        JA read_exam_u
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;    
;        ADD AL, BL
;        CMP AL, 20
;        JA retry_exam
;    
;        XOR BL, BL
;        MOV BL, currentCoef
;        MUL BL
;        ADD SI, AX
;        XOR AX, AX
;        XOR BX, BX
;        RET
;    CumulativeExamAdd ENDP
;    
;    TDandTP PROC
;    ; TD
;        MOV curCol, TD_COL
;    retry_tdtp1:
;        CALL ClearField
;        MOV DH, curRow
;        MOV DL, curCol
;        CALL SetCursor
;    
;    read_tdtp1_t:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_tdtp1_t
;        CMP AL, '9'
;        JA read_tdtp1_t
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;        MOV BL, 10
;        MUL BL
;        MOV BL, AL
;        XOR AL, AL
;    
;    read_tdtp1_u:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_tdtp1_u
;        CMP AL, '9'
;        JA read_tdtp1_u
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;    
;        ADD AL, BL
;        CMP AL, 20
;        JA retry_tdtp1
;    
;        XOR BL, BL
;        MOV BL, currentCoef
;        MUL BL
;        ADD CX, AX
;        XOR AX, AX
;    
;    ; TP
;        MOV curCol, TP_COL
;    retry_tdtp2:
;        CALL ClearField
;        MOV DH, curRow
;        MOV DL, curCol
;        CALL SetCursor
;    
;    read_tdtp2_t:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_tdtp2_t
;        CMP AL, '9'
;        JA read_tdtp2_t
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;        MOV BL, 10
;        MUL BL
;        MOV BL, AL
;        XOR AL, AL
;    
;    read_tdtp2_u:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_tdtp2_u
;        CMP AL, '9'
;        JA read_tdtp2_u
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;    
;        ADD AL, BL
;        CMP AL, 20
;        JA retry_tdtp2
;    
;        XOR BL, BL
;        MOV BL, currentCoef
;        MUL BL
;        ADD CX, AX
;        XOR AX, AX
;        RET
;    TDandTP ENDP
;    
;    TD PROC
;        MOV curCol, TD_COL
;    retry_td:
;        CALL ClearField
;        MOV DH, curRow
;        MOV DL, curCol
;        CALL SetCursor
;    
;    read_td_t:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_td_t
;        CMP AL, '9'
;        JA read_td_t
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;        MOV BL, 10
;        MUL BL
;        MOV BL, AL
;        XOR AL, AL
;    
;    read_td_u:
;        MOV AH, 00h
;        INT 16h
;        CMP AL, '0'
;        JB read_td_u
;        CMP AL, '9'
;        JA read_td_u
;        MOV AH, 0Eh
;        INT 10h
;        SUB AL, '0'
;    
;        ADD AL, BL
;        CMP AL, 20
;        JA retry_td
;    
;        XOR BL, BL
;        MOV BL, currentCoef
;        MUL BL
;        ADD DI, AX
;        XOR AX, AX
;        XOR BX, BX
;        RET
;    TD ENDP
;    
;    ; ==========================================================
;    ; 4) إجراءات واجهة حاسبة المعدل (تحمي SI و DI و CX)
;    ; ==========================================================
;    ClearField PROC
;        PUSH AX
;        PUSH BX
;        PUSH CX
;        PUSH DX
;        MOV DH, curRow
;        MOV DL, curCol
;        CALL SetCursor
;        MOV AH, 09h
;        MOV AL, '_'
;        MOV BH, 00h
;        MOV BL, 1Eh
;        MOV CX, 2
;        INT 10h
;        POP DX
;        POP CX
;        POP BX
;        POP AX
;        RET
;    ClearField ENDP
;    
;    DrawSideBars PROC
;        PUSH CX
;        PUSH DX
;        PUSH SI
;        MOV SI, OFFSET sideBar
;        MOV DH, 2
;    side_loop:
;        CMP DH, 21
;        JE side_done
;        MOV DL, 14
;        CALL PrintStrAt
;        MOV DL, 65
;        CALL PrintStrAt
;        INC DH
;        JMP side_loop
;    side_done:
;        POP SI
;        POP DX
;        POP CX
;        RET
;    DrawSideBars ENDP
;    
;    DrawInputBox PROC
;        PUSH AX
;        PUSH CX
;        PUSH DX
;        PUSH SI
;        MOV SI, OFFSET bracketL
;        CALL PrintStrAt
;        ADD DL, 2
;        CALL SetCursor
;        MOV AH, 09h
;        MOV AL, '_'
;        MOV BH, 00h
;        MOV BL, 0Bh
;        MOV CX, 2
;        INT 10h
;        ADD DL, 2
;        MOV SI, OFFSET bracketR
;        CALL PrintStrAt
;        POP SI
;        POP DX
;        POP CX
;        POP AX
;        RET
;    DrawInputBox ENDP
;    
;    DrawSubjectRow PROC
;        PUSH AX
;        PUSH DX
;        PUSH SI
;        MOV DL, 17
;        CALL PrintStrAt
;    
;        MOV DL, 35
;        CALL DrawInputBox
;        MOV DL, 46
;        CALL DrawInputBox
;    
;        CMP BL, 1
;        JNE no_tp_box
;        MOV DL, 57
;        CALL DrawInputBox
;        JMP row_done
;    no_tp_box:
;        MOV DL, 57
;        MOV SI, OFFSET naStr
;        CALL PrintStrAt
;    row_done:
;        POP SI
;        POP DX
;        POP AX
;        RET
;    DrawSubjectRow ENDP
;    
;    DrawUI PROC
;        PUSH AX
;        PUSH BX
;        PUSH CX
;        PUSH DX
;        PUSH SI
;    
;        MOV CX, 0000h
;        MOV DX, 184Fh
;        MOV BH, 0Bh
;        CALL DrawRect
;    
;        MOV DH, 1
;        MOV DL, 14
;        MOV SI, OFFSET lineTop
;        CALL PrintStrAt
;    
;        MOV DH, 3
;        MOV DL, 14
;        MOV SI, OFFSET lineMid
;        CALL PrintStrAt
;    
;        MOV DH, 5
;        MOV DL, 14
;        MOV SI, OFFSET lineThin
;        CALL PrintStrAt
;    
;        MOV DH, 19
;        MOV DL, 14
;        MOV SI, OFFSET lineMid
;        CALL PrintStrAt
;    
;        MOV DH, 21
;        MOV DL, 14
;        MOV SI, OFFSET lineBot
;        CALL PrintStrAt
;    
;        CALL DrawSideBars
;    
;        MOV CH, 2
;        MOV CL, 15
;        MOV DH, 2
;        MOV DL, 64
;        MOV BH, 1Fh
;        CALL DrawRect
;        MOV DH, 2
;        MOV DL, 15
;        MOV SI, OFFSET titleStr
;        CALL PrintStrAt
;    
;        MOV DH, 4
;        MOV DL, 15
;        MOV SI, OFFSET headerStr
;        CALL PrintStrAt
;    
;        MOV DH, 6
;        MOV SI, OFFSET lblASD
;        MOV BL, 1
;        CALL DrawSubjectRow
;    
;        MOV DH, 8
;        MOV SI, OFFSET lblOOP
;        MOV BL, 0
;        CALL DrawSubjectRow
;    
;        MOV DH, 10
;        MOV SI, OFFSET lblARCH
;        MOV BL, 1
;        CALL DrawSubjectRow
;    
;        MOV DH, 12
;        MOV SI, OFFSET lblPROB
;        MOV BL, 0
;        CALL DrawSubjectRow
;    
;        MOV DH, 14
;        MOV SI, OFFSET lblMN
;        MOV BL, 0
;        CALL DrawSubjectRow
;    
;        MOV DH, 16
;        MOV SI, OFFSET lblSI
;        MOV BL, 0
;        CALL DrawSubjectRow
;    
;        MOV DH, 18
;        MOV SI, OFFSET lblPM
;        MOV BL, 0
;        CALL DrawSubjectRow
;    
;        MOV CH, 20
;        MOV CL, 15
;        MOV DH, 20
;        MOV DL, 64
;        MOV BH, 0Fh
;        CALL DrawRect
;        MOV DH, 20
;        MOV DL, 28
;        MOV SI, OFFSET initGpa
;        CALL PrintStrAt
;    
;        MOV CH, 22
;        MOV CL, 14
;        MOV DH, 22
;        MOV DL, 65
;        MOV BH, 07h
;        CALL DrawRect
;        MOV DH, 22
;        MOV DL, 18
;        MOV SI, OFFSET hintStr
;        CALL PrintStrAt
;    
;        POP SI
;        POP DX
;        POP CX
;        POP BX
;        POP AX
;        RET
;    DrawUI ENDP
;    
;    Print2Digits PROC
;        PUSH AX
;        PUSH BX
;        PUSH DX
;        XOR AH, AH
;        MOV BL, 10
;        DIV BL
;        MOV BX, AX
;        MOV DL, BL
;        ADD DL, '0'
;        MOV AH, 02h
;        INT 21h
;        MOV DL, BH
;        ADD DL, '0'
;        MOV AH, 02h
;        INT 21h
;        POP DX
;        POP BX
;        POP AX
;        RET
;    Print2Digits ENDP
;    
;    ; ==========================================================
;    ; 5) منطق التشغيل والربط بين الشاشتين
;    ; ==========================================================
;    main_menu:
;        CALL DrawMainMenu
;    
;    read_choice:
;        MOV DH, 22
;        MOV DL, 51
;        CALL SetCursor
;    
;        MOV AH, 00h
;        INT 16h
;    
;        CMP AL, '1'
;        JE open_toolkit
;    
;        CMP AL, '2'
;        JE gpa_start
;    
;        CMP AL, '3'
;        JE exit_program
;    
;        JMP read_choice
;    
;    ; --- شاشة الاختيار 01 (مؤقتة) ---
;    open_toolkit:
;        MOV CX, 0000h
;        MOV DX, 184Fh
;        MOV BH, 0Fh
;        CALL DrawRect
;    
;        MOV DH, 10
;        MOV DL, 24
;        MOV SI, OFFSET toolkitMsg
;        CALL PrintStrAt
;    
;        MOV DH, 12
;        MOV DL, 20
;        MOV SI, OFFSET pressKeyMsg
;        CALL PrintStrAt
;    
;        MOV AH, 00h
;        INT 16h
;        JMP main_menu
;    
;    ; --- شاشة الاختيار 02: حاسبة المعدل ---
;    gpa_start:
;        CALL DrawUI
;    
;        ; قراءة الامتحانات في SI
;        XOR SI, SI
;        MOV curCol, EXAM_COL
;    
;        MOV curRow, 6
;        MOV currentCoef, ASDCoef
;        CALL CumulativeExamAdd
;    
;        MOV curRow, 8
;        MOV currentCoef, OOPCoef
;        CALL CumulativeExamAdd
;    
;        MOV curRow, 10
;        MOV currentCoef, ARCHCoef
;        CALL CumulativeExamAdd
;    
;        MOV curRow, 12
;        MOV currentCoef, PetSCoef
;        CALL CumulativeExamAdd
;    
;        MOV curRow, 14
;        MOV currentCoef, MNCoef
;        CALL CumulativeExamAdd
;    
;        MOV curRow, 16
;        MOV currentCoef, SICoef
;        CALL CumulativeExamAdd
;    
;        MOV curRow, 18
;        MOV currentCoef, PMCoef
;        CALL CumulativeExamAdd
;    
;        ; SI = SI * 6
;        XOR BX, BX
;        XOR AX, AX
;        MOV AX, SI
;        MOV BX, 6
;        MUL BX
;        MOV SI, AX
;    
;        ; قراءة TD و TP في DI و CX
;        XOR DI, DI
;        XOR CX, CX
;    
;        MOV curRow, 6
;        MOV currentCoef, ASDCoef
;        CALL TDandTP
;    
;        MOV curRow, 8
;        MOV currentCoef, OOPCoef
;        CALL TD
;    
;        MOV curRow, 10
;        MOV currentCoef, ARCHCoef
;        CALL TDandTP
;    
;        MOV curRow, 12
;        MOV currentCoef, PetSCoef
;        CALL TD
;    
;        MOV curRow, 14
;        MOV currentCoef, MNCoef
;        CALL TD
;    
;        MOV curRow, 16
;        MOV currentCoef, SICoef
;        CALL TD
;    
;        MOV curRow, 18
;        MOV currentCoef, PMCoef
;        CALL TD
;    
;        ; DI = DI * 4
;        XOR BX, BX
;        XOR AX, AX
;        MOV AX, DI
;        MOV BX, 4
;        MUL BX
;        MOV DI, AX
;    
;        ; CX = CX * 2
;        XOR BX, BX
;        XOR AX, AX
;        MOV AX, CX
;        MOV BX, 2
;        MUL BX
;        MOV CX, AX
;    
;        ; الحساب الفوري والقسمة مرة واحدة على 180
;        MOV AX, SI
;        ADD AX, DI
;        ADD AX, CX
;        XOR DX, DX
;        MOV BX, 180
;        DIV BX
;    
;        ; عرض المعدل النهائي مباشرة
;        PUSH AX
;        PUSH DX
;        MOV CH, 20
;        MOV CL, 15
;        MOV DH, 20
;        MOV DL, 64
;        MOV BH, 0Ah
;        CALL DrawRect
;    
;        MOV DH, 20
;        MOV DL, 28
;        MOV SI, OFFSET resultLbl
;        CALL PrintStrAt
;        POP DX
;        POP AX
;    
;        CALL Print2Digits
;    
;        PUSH DX
;        MOV DL, '.'
;        MOV AH, 02h
;        INT 21h
;        POP DX
;    
;        MOV AX, DX
;        MOV BX, 100
;        MUL BX
;        MOV BX, 180
;        DIV BX
;        CALL Print2Digits
;    
;        MOV SI, OFFSET outOfLbl
;        MOV DH, 20
;        MOV DL, 47
;        CALL PrintStrAt
;    
;        ; رسالة العودة للقائمة الرئيسية بعد رؤية المعدل
;        MOV CH, 22
;        MOV CL, 14
;        MOV DH, 22
;        MOV DL, 65
;        MOV BH, 07h
;        CALL DrawRect
;        MOV DH, 22
;        MOV DL, 20
;        MOV SI, OFFSET pressKeyMsg
;        CALL PrintStrAt
;    
;        MOV AH, 00h
;        INT 16h
;        JMP main_menu
;    
;    ; --- الخروج ---
;    exit_program:
;        MOV AX, 4C00h
;        INT 21h
;    
;    END
;    
;    
;    
;    ;UTILitiES
;    
;    ;1) Couversion
;    
;    ImmediateASCIIToInteger PROC
;        MOV AH, 01h
;        INT 21h
;    
;        CMP AL, 0Dh
;        JE ImmediateDone
;    
;        CMP AL, '0'
;        JB ImmediateNext
;    
;        CMP AL, '9'
;        JA ImmediateNext
;    
;        MOV DL, AL
;        SUB DL, '0'
;        ADD DL, '0'
;    
;        MOV AH, 02h
;        INT 21h
;    
;    ImmediateNext:
;        JMP ImmediateASCIIToInteger
;    
;    ImmediateDone:
;        MOV DL, '|'
;        MOV AH, 02h
;        INT 21h
;        RET
;    ImmediateASCIIToInteger ENDP
;    
;    
;    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;    ASCIIToInteger PROC
;        XOR AX, AX
;    
;    ASCII_Loop:
;        MOV BL, [SI]
;    
;        CMP BL, 0
;        JE ASCII_Done
;    
;        CMP BL, '0'
;        JB ASCII_Next
;    
;        CMP BL, '9'
;        JA ASCII_Next
;    
;        SUB BL, '0'
;    
;        MOV BH, 10
;        MUL BH
;    
;        XOR BH, BH
;        ADD AX, BX
;    
;    ASCII_Next:
;        INC SI
;        JMP ASCII_Loop
;    
;    ASCII_Done:
;        RET
;    ASCIIToInteger ENDP
;    
;    BinaryToGray PROC
;        MOV AX, BX
;        SHR BX, 1
;        XOR AX, BX
;        RET
;    BinaryToGray ENDP
;    
;    
;    ComplementA2 PROC
;        NOT AX
;        INC AX
;        RET
;    ComplementA2 ENDP
;    
;    
;    AND_Operation PROC
;        AND AL, BL
;        RET
;    AND_Operation ENDP
;    
;    
;    OR_Operation PROC
;        OR AL, BL
;        RET
;    OR_Operation ENDP
;    
;    XOR_Operation PROC
;        XOR AL, BL
;        RET
;    XOR_Operation ENDP
;    
;    XNOR_Operation PROC
;        XOR AL, BL
;        NOT AL
;        RET
;    XNOR_Operation ENDP
;    
;    NAND_Operation PROC
;        AND AL, BL
;        NOT AL
;        RET
;    NAND_Operation ENDP
;    
;    NOT_Operation PROC
;        NOT AL
;        RET
;    NOT_Operation ENDP
;    
;    ADD_Operation PROC
;        ADD AL, BL
;        RET
;    ADD_Operation ENDP
;    
;    SUB_Operation PROC
;        SUB AL, BL
;        RET
;    SUB_Operation ENDP
;    
;    MUL_Operation PROC
;        MUL BL
;        RET
;    MUL_Operation ENDP
;    
;    DIV_Operation PROC
;        CMP BL, 0
;        JE DivisionError
;    
;        MOV AH, 0
;        DIV BL
;        RET
;    
;    DivisionError:
;        RET
;    DIV_Operation ENDP


; ==========================================================
; 8086 WORKBENCH - Main Menu + GPA Calculator + Assembly Toolkit
; emu8086 / emu8086-web COM template
; ==========================================================
org 100h
JMP main_menu

; --- متغيرات وثوابت حاسبة المعدل (كما هي تماماً) ---
currentCoef DB 4

ASDCoef  EQU 4
ARCHCoef EQU 3
MNCoef   EQU 2
PetSCoef EQU 2
SICoef   EQU 2
OOPCoef  EQU 4
PMCoef   EQU 1

; --- نصوص الشاشة الرئيسية (Main Menu) ---
menuTitle   DB '8086 WORKBENCH$'
menuSub     DB 'ASSEMBLY TOOLKIT & GPA CALCULATOR$'

opt1Title   DB '01  Assembly Toolkit$'
opt1Desc    DB '    Number conversions and utilities$'

opt2Title   DB '02  University GPA Calculator$'
opt2Desc    DB '    Calculate weighted academic averages$'

opt3Title   DB '03  Exit$'
opt3Desc    DB '    Close the application$'

footerStr   DB '8086 WORKBENCH  *  VERSION 1.0$'
promptStr   DB 'Select an option [1-3]: _$'

toolkitMsg  DB 'Assembly Toolkit - Coming Soon!$'
pressKeyMsg DB 'Press any key to return to Main Menu...$'

mLineTop    DB 0C9h, 52 DUP(0CDh), 0BBh, '$'
mLineBot    DB 0C8h, 52 DUP(0CDh), 0BCh, '$'
mLineThin   DB 0C7h, 52 DUP(0C4h), 0B6h, '$'
mSideBar    DB 0BAh, '$'

; --- متغيرات ونصوص واجهة حاسبة المعدل (Dark TUI) ---
curRow    DB 0
curCol    DB 0
EXAM_COL  EQU 37
TD_COL    EQU 48
TP_COL    EQU 59

lineTop   DB 0C9h, 50 DUP(0CDh), 0BBh, '$'
lineMid   DB 0CCh, 50 DUP(0CDh), 0B9h, '$'
lineThin  DB 0C7h, 50 DUP(0C4h), 0B6h, '$'
lineBot   DB 0C8h, 50 DUP(0CDh), 0BCh, '$'
sideBar   DB 0BAh, '$'

titleStr  DB '           UNIVERSITY GPA CALCULATOR              $'
headerStr DB '  SUBJECT (COEF)     EXAM       TD         TP     $'

lblASD    DB 'ASD   (x4)$'
lblOOP    DB 'OOP   (x4)$'
lblARCH   DB 'ARCH  (x3)$'
lblPROB   DB 'PROB  (x2)$'
lblMN     DB 'MN    (x2)$'
lblSI     DB 'SI    (x2)$'
lblPM     DB 'PM    (x1)$'

bracketL  DB '[ $'
bracketR  DB ' ]$'
naStr     DB '  --  $'

initGpa   DB 'FINAL GPA :   --.-- / 20$'
resultLbl DB 'FINAL GPA :   $'
outOfLbl  DB ' / 20$'
hintStr   DB 'Input: 2 digits (00-20)  |  >20 clears field$'

; --- نصوص ومتغيرات واجهة Assembly Toolkit ---
tkTitle     DB '           ASSEMBLY TOOLKIT & LOGIC LAB           $'
tkSec1      DB '  [ CONVERSIONS ]$'
tkOpt1      DB '  1. Binary -> Gray Code      (BinaryToGray)$'
tkOpt2      DB '  2. Two', 27h, 's Complement         (ComplementA2)$'
tkOpt3      DB '  3. ASCII Stream Filter      (ImmediateASCII)$'
tkOpt4      DB '  4. ASCII String -> Integer  (ASCIIToInteger)$'

tkSec2      DB '  [ LOGIC & ARITHMETIC ]$'
tkOpt5      DB '  5. Logic Gates Lab          (AND/OR/XOR/XNOR/NAND/NOR/NOT)$'
tkOpt6      DB '  6. Arithmetic Lab           (ADD / SUB / MUL / DIV)$'
tkOpt0      DB '  0. Back to Main Menu$'
tkPrompt    DB 'Select tool [0-6]: _$'

tkBackMsg   DB 'Press any key to return to Toolkit Menu...$'
tkInNumA    DB 'Enter A (0-255, Enter to confirm): $'
tkInNumB    DB 'Enter B (0-255, Enter to confirm): $'
tkInStrLbl  DB 'Enter digits string (Enter): $'
tkStreamLbl DB 'Type chars (digits echoed, Enter ends): $'

tkResDec    DB 'DEC : $'
tkResHex    DB 'HEX : $'
tkResBin    DB 'BIN : $'
tkResQ      DB 'QUOT: $'
tkResR      DB 'REM : $'
tkErrDiv    DB 'ERROR: Division by zero!$'

tkGateMenu  DB '1:AND  2:OR  3:XOR  4:XNOR  5:NAND  6:NOR  7:NOT$'
tkGateSel   DB 'Select gate [1-7]: _$'
tkArithMenu DB '1:ADD   2:SUB   3:MUL   4:DIV$'
tkArithSel  DB 'Select operation [1-4]: _$'

tkStrBuf    DB 12 DUP(0)
tkValA      DB 0
tkValB      DB 0
tkOpChoice  DB 0

; ==========================================================
; 1) الإجراءات المشتركة للرسم والشاشة
; ==========================================================
SetCursor PROC
    PUSH AX
    PUSH BX
    MOV AH, 02h
    MOV BH, 00h
    INT 10h
    POP BX
    POP AX
    RET
SetCursor ENDP

; DrawRect: CH=row1, CL=col1, DH=row2, DL=col2, BH=attr
DrawRect PROC
    PUSH AX
    MOV AX, 0600h
    INT 10h
    POP AX
    RET
DrawRect ENDP

; PrintStrAt: DH=row, DL=col, SI=string offset
PrintStrAt PROC
    PUSH AX
    PUSH DX
    CALL SetCursor
    MOV DX, SI
    MOV AH, 09h
    INT 21h
    POP DX
    POP AX
    RET
PrintStrAt ENDP

; ==========================================================
; 2) إجراءات القائمة الرئيسية
; ==========================================================
DrawMenuBorders PROC
    PUSH CX
    PUSH DX
    PUSH SI
    MOV SI, OFFSET mSideBar
    MOV DH, 2
m_side_loop:
    CMP DH, 23
    JE m_side_done
    MOV DL, 13
    CALL PrintStrAt
    MOV DL, 66
    CALL PrintStrAt
    INC DH
    JMP m_side_loop
m_side_done:
    POP SI
    POP DX
    POP CX
    RET
DrawMenuBorders ENDP

DrawCard PROC
    MOV CL, 16
    MOV DL, 63
    CALL DrawRect
    RET
DrawCard ENDP

DrawMainMenu PROC
    MOV CX, 0000h
    MOV DX, 184Fh
    MOV BH, 07h
    CALL DrawRect

    MOV CH, 1
    MOV CL, 13
    MOV DH, 23
    MOV DL, 66
    MOV BH, 0Bh
    CALL DrawRect

    MOV DH, 1
    MOV DL, 13
    MOV SI, OFFSET mLineTop
    CALL PrintStrAt

    MOV DH, 5
    MOV DL, 13
    MOV SI, OFFSET mLineThin
    CALL PrintStrAt

    MOV DH, 19
    MOV DL, 13
    MOV SI, OFFSET mLineThin
    CALL PrintStrAt

    MOV DH, 23
    MOV DL, 13
    MOV SI, OFFSET mLineBot
    CALL PrintStrAt

    CALL DrawMenuBorders

    MOV DH, 2
    MOV DL, 33
    MOV SI, OFFSET menuTitle
    CALL PrintStrAt

    MOV DH, 4
    MOV DL, 23
    MOV SI, OFFSET menuSub
    CALL PrintStrAt

    ; Option 01
    MOV CH, 7
    MOV DH, 9
    MOV BH, 1Fh
    CALL DrawCard
    MOV DH, 7
    MOV DL, 19
    MOV SI, OFFSET opt1Title
    CALL PrintStrAt
    MOV DH, 9
    MOV DL, 19
    MOV SI, OFFSET opt1Desc
    CALL PrintStrAt

    ; Option 02 (Highlighted)
    MOV CH, 11
    MOV DH, 13
    MOV BH, 3Fh
    CALL DrawCard
    MOV DH, 11
    MOV DL, 19
    MOV SI, OFFSET opt2Title
    CALL PrintStrAt
    MOV DH, 13
    MOV DL, 19
    MOV SI, OFFSET opt2Desc
    CALL PrintStrAt

    ; Option 03
    MOV CH, 15
    MOV DH, 17
    MOV BH, 1Fh
    CALL DrawCard
    MOV DH, 15
    MOV DL, 19
    MOV SI, OFFSET opt3Title
    CALL PrintStrAt
    MOV DH, 17
    MOV DL, 19
    MOV SI, OFFSET opt3Desc
    CALL PrintStrAt

    MOV DH, 20
    MOV DL, 25
    MOV SI, OFFSET footerStr
    CALL PrintStrAt

    MOV DH, 22
    MOV DL, 27
    MOV SI, OFFSET promptStr
    CALL PrintStrAt
    RET
DrawMainMenu ENDP

; ==========================================================
; 3) إجراءاتك الأصلية الثلاثة (مع مسح الخانة عند > 20)
; ==========================================================
CumulativeExamAdd PROC
retry_exam:
    CALL ClearField
    MOV DH, curRow
    MOV DL, curCol
    CALL SetCursor

read_exam_t:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_exam_t
    CMP AL, '9'
    JA read_exam_t
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'
    MOV BL, 10
    MUL BL
    MOV BL, AL
    XOR AL, AL

read_exam_u:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_exam_u
    CMP AL, '9'
    JA read_exam_u
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'

    ADD AL, BL
    CMP AL, 20
    JA retry_exam

    XOR BL, BL
    MOV BL, currentCoef
    MUL BL
    ADD SI, AX
    XOR AX, AX
    XOR BX, BX
    RET
CumulativeExamAdd ENDP

TDandTP PROC
; TD
    MOV curCol, TD_COL
retry_tdtp1:
    CALL ClearField
    MOV DH, curRow
    MOV DL, curCol
    CALL SetCursor

read_tdtp1_t:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_tdtp1_t
    CMP AL, '9'
    JA read_tdtp1_t
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'
    MOV BL, 10
    MUL BL
    MOV BL, AL
    XOR AL, AL

read_tdtp1_u:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_tdtp1_u
    CMP AL, '9'
    JA read_tdtp1_u
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'

    ADD AL, BL
    CMP AL, 20
    JA retry_tdtp1

    XOR BL, BL
    MOV BL, currentCoef
    MUL BL
    ADD CX, AX
    XOR AX, AX

; TP
    MOV curCol, TP_COL
retry_tdtp2:
    CALL ClearField
    MOV DH, curRow
    MOV DL, curCol
    CALL SetCursor

read_tdtp2_t:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_tdtp2_t
    CMP AL, '9'
    JA read_tdtp2_t
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'
    MOV BL, 10
    MUL BL
    MOV BL, AL
    XOR AL, AL

read_tdtp2_u:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_tdtp2_u
    CMP AL, '9'
    JA read_tdtp2_u
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'

    ADD AL, BL
    CMP AL, 20
    JA retry_tdtp2

    XOR BL, BL
    MOV BL, currentCoef
    MUL BL
    ADD CX, AX
    XOR AX, AX
    RET
TDandTP ENDP

TD PROC
    MOV curCol, TD_COL
retry_td:
    CALL ClearField
    MOV DH, curRow
    MOV DL, curCol
    CALL SetCursor

read_td_t:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_td_t
    CMP AL, '9'
    JA read_td_t
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'
    MOV BL, 10
    MUL BL
    MOV BL, AL
    XOR AL, AL

read_td_u:
    MOV AH, 00h
    INT 16h
    CMP AL, '0'
    JB read_td_u
    CMP AL, '9'
    JA read_td_u
    MOV AH, 0Eh
    INT 10h
    SUB AL, '0'

    ADD AL, BL
    CMP AL, 20
    JA retry_td

    XOR BL, BL
    MOV BL, currentCoef
    MUL BL
    ADD DI, AX
    XOR AX, AX
    XOR BX, BX
    RET
TD ENDP

; ==========================================================
; 4) إجراءات واجهة حاسبة المعدل (تحمي SI و DI و CX)
; ==========================================================
ClearField PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV DH, curRow
    MOV DL, curCol
    CALL SetCursor
    MOV AH, 09h
    MOV AL, '_'
    MOV BH, 00h
    MOV BL, 1Eh
    MOV CX, 2
    INT 10h
    POP DX
    POP CX
    POP BX
    POP AX
    RET
ClearField ENDP

DrawSideBars PROC
    PUSH CX
    PUSH DX
    PUSH SI
    MOV SI, OFFSET sideBar
    MOV DH, 2
side_loop:
    CMP DH, 21
    JE side_done
    MOV DL, 14
    CALL PrintStrAt
    MOV DL, 65
    CALL PrintStrAt
    INC DH
    JMP side_loop
side_done:
    POP SI
    POP DX
    POP CX
    RET
DrawSideBars ENDP

DrawInputBox PROC
    PUSH AX
    PUSH CX
    PUSH DX
    PUSH SI
    MOV SI, OFFSET bracketL
    CALL PrintStrAt
    ADD DL, 2
    CALL SetCursor
    MOV AH, 09h
    MOV AL, '_'
    MOV BH, 00h
    MOV BL, 0Bh
    MOV CX, 2
    INT 10h
    ADD DL, 2
    MOV SI, OFFSET bracketR
    CALL PrintStrAt
    POP SI
    POP DX
    POP CX
    POP AX
    RET
DrawInputBox ENDP

DrawSubjectRow PROC
    PUSH AX
    PUSH DX
    PUSH SI
    MOV DL, 17
    CALL PrintStrAt

    MOV DL, 35
    CALL DrawInputBox
    MOV DL, 46
    CALL DrawInputBox

    CMP BL, 1
    JNE no_tp_box
    MOV DL, 57
    CALL DrawInputBox
    JMP row_done
no_tp_box:
    MOV DL, 57
    MOV SI, OFFSET naStr
    CALL PrintStrAt
row_done:
    POP SI
    POP DX
    POP AX
    RET
DrawSubjectRow ENDP

DrawUI PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV CX, 0000h
    MOV DX, 184Fh
    MOV BH, 0Bh
    CALL DrawRect

    MOV DH, 1
    MOV DL, 14
    MOV SI, OFFSET lineTop
    CALL PrintStrAt

    MOV DH, 3
    MOV DL, 14
    MOV SI, OFFSET lineMid
    CALL PrintStrAt

    MOV DH, 5
    MOV DL, 14
    MOV SI, OFFSET lineThin
    CALL PrintStrAt

    MOV DH, 19
    MOV DL, 14
    MOV SI, OFFSET lineMid
    CALL PrintStrAt

    MOV DH, 21
    MOV DL, 14
    MOV SI, OFFSET lineBot
    CALL PrintStrAt

    CALL DrawSideBars

    MOV CH, 2
    MOV CL, 15
    MOV DH, 2
    MOV DL, 64
    MOV BH, 1Fh
    CALL DrawRect
    MOV DH, 2
    MOV DL, 15
    MOV SI, OFFSET titleStr
    CALL PrintStrAt

    MOV DH, 4
    MOV DL, 15
    MOV SI, OFFSET headerStr
    CALL PrintStrAt

    MOV DH, 6
    MOV SI, OFFSET lblASD
    MOV BL, 1
    CALL DrawSubjectRow

    MOV DH, 8
    MOV SI, OFFSET lblOOP
    MOV BL, 0
    CALL DrawSubjectRow

    MOV DH, 10
    MOV SI, OFFSET lblARCH
    MOV BL, 1
    CALL DrawSubjectRow

    MOV DH, 12
    MOV SI, OFFSET lblPROB
    MOV BL, 0
    CALL DrawSubjectRow

    MOV DH, 14
    MOV SI, OFFSET lblMN
    MOV BL, 0
    CALL DrawSubjectRow

    MOV DH, 16
    MOV SI, OFFSET lblSI
    MOV BL, 0
    CALL DrawSubjectRow

    MOV DH, 18
    MOV SI, OFFSET lblPM
    MOV BL, 0
    CALL DrawSubjectRow

    MOV CH, 20
    MOV CL, 15
    MOV DH, 20
    MOV DL, 64
    MOV BH, 0Fh
    CALL DrawRect
    MOV DH, 20
    MOV DL, 28
    MOV SI, OFFSET initGpa
    CALL PrintStrAt

    MOV CH, 22
    MOV CL, 14
    MOV DH, 22
    MOV DL, 65
    MOV BH, 07h
    CALL DrawRect
    MOV DH, 22
    MOV DL, 18
    MOV SI, OFFSET hintStr
    CALL PrintStrAt

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawUI ENDP

Print2Digits PROC
    PUSH AX
    PUSH BX
    PUSH DX
    XOR AH, AH
    MOV BL, 10
    DIV BL
    MOV BX, AX
    MOV DL, BL
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    MOV DL, BH
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    POP DX
    POP BX
    POP AX
    RET
Print2Digits ENDP

; ==========================================================
; 5) منطق التشغيل والربط بين الشاشتين
; ==========================================================
main_menu:
    CALL DrawMainMenu

read_choice:
    MOV DH, 22
    MOV DL, 51
    CALL SetCursor

    MOV AH, 00h
    INT 16h

    CMP AL, '1'
    JE go_open_toolkit

    CMP AL, '2'
    JE go_gpa_start

    CMP AL, '3'
    JE go_exit_program

    JMP read_choice

go_open_toolkit:
    JMP open_toolkit

go_gpa_start:
    JMP gpa_start

go_exit_program:
    JMP exit_program

; --- شاشة الاختيار 02: حاسبة المعدل ---
gpa_start:
    CALL DrawUI

    ; قراءة الامتحانات في SI
    XOR SI, SI
    MOV curCol, EXAM_COL

    MOV curRow, 6
    MOV currentCoef, ASDCoef
    CALL CumulativeExamAdd

    MOV curRow, 8
    MOV currentCoef, OOPCoef
    CALL CumulativeExamAdd

    MOV curRow, 10
    MOV currentCoef, ARCHCoef
    CALL CumulativeExamAdd

    MOV curRow, 12
    MOV currentCoef, PetSCoef
    CALL CumulativeExamAdd

    MOV curRow, 14
    MOV currentCoef, MNCoef
    CALL CumulativeExamAdd

    MOV curRow, 16
    MOV currentCoef, SICoef
    CALL CumulativeExamAdd

    MOV curRow, 18
    MOV currentCoef, PMCoef
    CALL CumulativeExamAdd

    ; SI = SI * 6
    XOR BX, BX
    XOR AX, AX
    MOV AX, SI
    MOV BX, 6
    MUL BX
    MOV SI, AX

    ; قراءة TD و TP في DI و CX
    XOR DI, DI
    XOR CX, CX

    MOV curRow, 6
    MOV currentCoef, ASDCoef
    CALL TDandTP

    MOV curRow, 8
    MOV currentCoef, OOPCoef
    CALL TD

    MOV curRow, 10
    MOV currentCoef, ARCHCoef
    CALL TDandTP

    MOV curRow, 12
    MOV currentCoef, PetSCoef
    CALL TD

    MOV curRow, 14
    MOV currentCoef, MNCoef
    CALL TD

    MOV curRow, 16
    MOV currentCoef, SICoef
    CALL TD

    MOV curRow, 18
    MOV currentCoef, PMCoef
    CALL TD

    ; DI = DI * 4
    XOR BX, BX
    XOR AX, AX
    MOV AX, DI
    MOV BX, 4
    MUL BX
    MOV DI, AX

    ; CX = CX * 2
    XOR BX, BX
    XOR AX, AX
    MOV AX, CX
    MOV BX, 2
    MUL BX
    MOV CX, AX

    ; الحساب الفوري والقسمة مرة واحدة على 180
    MOV AX, SI
    ADD AX, DI
    ADD AX, CX
    XOR DX, DX
    MOV BX, 180
    DIV BX

    ; عرض المعدل النهائي مباشرة
    PUSH AX
    PUSH DX
    MOV CH, 20
    MOV CL, 15
    MOV DH, 20
    MOV DL, 64
    MOV BH, 0Ah
    CALL DrawRect

    MOV DH, 20
    MOV DL, 28
    MOV SI, OFFSET resultLbl
    CALL PrintStrAt
    POP DX
    POP AX

    CALL Print2Digits

    PUSH DX
    MOV DL, '.'
    MOV AH, 02h
    INT 21h
    POP DX

    MOV AX, DX
    MOV BX, 100
    MUL BX
    MOV BX, 180
    DIV BX
    CALL Print2Digits

    MOV SI, OFFSET outOfLbl
    MOV DH, 20
    MOV DL, 47
    CALL PrintStrAt

    ; رسالة العودة للقائمة الرئيسية بعد رؤية المعدل
    MOV CH, 22
    MOV CL, 14
    MOV DH, 22
    MOV DL, 65
    MOV BH, 07h
    CALL DrawRect
    MOV DH, 22
    MOV DL, 20
    MOV SI, OFFSET pressKeyMsg
    CALL PrintStrAt

    MOV AH, 00h
    INT 16h
    JMP main_menu

; ==========================================================
; 6) واجهة ومنطق Assembly Toolkit & Logic Lab
; ==========================================================
DrawToolkitFrame PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    PUSH SI

    MOV CX, 0000h
    MOV DX, 184Fh
    MOV BH, 0Bh
    CALL DrawRect

    MOV DH, 1
    MOV DL, 14
    MOV SI, OFFSET lineTop
    CALL PrintStrAt

    MOV DH, 3
    MOV DL, 14
    MOV SI, OFFSET lineMid
    CALL PrintStrAt

    MOV DH, 19
    MOV DL, 14
    MOV SI, OFFSET lineMid
    CALL PrintStrAt

    MOV DH, 21
    MOV DL, 14
    MOV SI, OFFSET lineBot
    CALL PrintStrAt

    CALL DrawSideBars

    MOV CH, 2
    MOV CL, 15
    MOV DH, 2
    MOV DL, 64
    MOV BH, 1Fh
    CALL DrawRect
    MOV DH, 2
    MOV DL, 15
    MOV SI, OFFSET tkTitle
    CALL PrintStrAt

    POP SI
    POP DX
    POP CX
    POP BX
    POP AX
    RET
DrawToolkitFrame ENDP

; قراءة رقم عشري (0-255) في AL (حتى Enter)
TK_ReadDecByte PROC
    PUSH BX
    PUSH CX
    PUSH DX
    XOR BL, BL
tk_rdb_loop:
    MOV AH, 00h
    INT 16h
    CMP AL, 0Dh
    JE tk_rdb_done
    CMP AL, '0'
    JB tk_rdb_loop
    CMP AL, '9'
    JA tk_rdb_loop
    PUSH AX
    MOV AH, 0Eh
    INT 10h
    POP AX
    SUB AL, '0'
    MOV CL, AL
    MOV AL, BL
    MOV BH, 10
    MUL BH
    ADD AL, CL
    MOV BL, AL
    JMP tk_rdb_loop
tk_rdb_done:
    MOV AL, BL
    POP DX
    POP CX
    POP BX
    RET
TK_ReadDecByte ENDP

; طباعة AL كرقم عشري (0-255)
TK_PrintDecByte PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    XOR AH, AH
    MOV BL, 100
    DIV BL
    MOV CL, AH
    CMP AL, 0
    JE tk_pdb_tens
    MOV DL, AL
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
tk_pdb_tens:
    MOV AL, CL
    XOR AH, AH
    MOV BL, 10
    DIV BL
    MOV CL, AH
    MOV DL, AL
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    MOV DL, CL
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    POP DX
    POP CX
    POP BX
    POP AX
    RET
TK_PrintDecByte ENDP

; طباعة AX كرقم عشري غير سالب (للـ MUL)
TK_PrintDecWord PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    XOR CX, CX
    MOV BX, 10
tk_pdw_push:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE tk_pdw_push
tk_pdw_pop:
    POP DX
    ADD DL, '0'
    MOV AH, 02h
    INT 21h
    LOOP tk_pdw_pop
    POP DX
    POP CX
    POP BX
    POP AX
    RET
TK_PrintDecWord ENDP

; طباعة AL بالنظام الست عشري (2 خانات + h)
TK_PrintHexByte PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV BL, AL
    MOV CL, 4
    SHR AL, CL
    CALL tk_nibble
    MOV AL, BL
    AND AL, 0Fh
    CALL tk_nibble
    MOV DL, 'h'
    MOV AH, 02h
    INT 21h
    POP DX
    POP CX
    POP BX
    POP AX
    RET
tk_nibble:
    CMP AL, 9
    JBE tk_nib_dig
    ADD AL, 7
tk_nib_dig:
    ADD AL, '0'
    MOV DL, AL
    MOV AH, 02h
    INT 21h
    RET
TK_PrintHexByte ENDP

; طباعة AL بالنظام الثنائي (8 بت + b)
TK_PrintBinByte PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV BL, AL
    MOV CX, 8
tk_bin_loop:
    SHL BL, 1
    MOV DL, '0'
    ADC DL, 0
    MOV AH, 02h
    INT 21h
    LOOP tk_bin_loop
    MOV DL, 'b'
    MOV AH, 02h
    INT 21h
    POP DX
    POP CX
    POP BX
    POP AX
    RET
TK_PrintBinByte ENDP

; عرض نتيجة 8-بت في AL بصندوق أخضر أنيق (DEC + HEX + BIN)
TK_ShowResult8 PROC
    PUSH AX
    MOV CH, 14
    MOV CL, 17
    MOV DH, 17
    MOV DL, 62
    MOV BH, 0Ah
    CALL DrawRect

    POP AX
    PUSH AX
    MOV DH, 14
    MOV DL, 20
    MOV SI, OFFSET tkResDec
    CALL PrintStrAt
    CALL TK_PrintDecByte

    POP AX
    PUSH AX
    MOV DH, 15
    MOV DL, 20
    MOV SI, OFFSET tkResHex
    CALL PrintStrAt
    CALL TK_PrintHexByte

    POP AX
    MOV DH, 16
    MOV DL, 20
    MOV SI, OFFSET tkResBin
    CALL PrintStrAt
    CALL TK_PrintBinByte
    RET
TK_ShowResult8 ENDP

TK_WaitBack PROC
    MOV DH, 20
    MOV DL, 19
    MOV SI, OFFSET tkBackMsg
    CALL PrintStrAt
    MOV AH, 00h
    INT 16h
    RET
TK_WaitBack ENDP

; --- شاشة قائمة أدوات الـ Toolkit ---
open_toolkit:
    CALL DrawToolkitFrame

    MOV CH, 5
    MOV CL, 16
    MOV DH, 5
    MOV DL, 63
    MOV BH, 3Fh
    CALL DrawRect
    MOV DH, 5
    MOV DL, 16
    MOV SI, OFFSET tkSec1
    CALL PrintStrAt

    MOV DH, 7
    MOV DL, 16
    MOV SI, OFFSET tkOpt1
    CALL PrintStrAt
    MOV DH, 8
    MOV DL, 16
    MOV SI, OFFSET tkOpt2
    CALL PrintStrAt
    MOV DH, 9
    MOV DL, 16
    MOV SI, OFFSET tkOpt3
    CALL PrintStrAt
    MOV DH, 10
    MOV DL, 16
    MOV SI, OFFSET tkOpt4
    CALL PrintStrAt

    MOV CH, 12
    MOV CL, 16
    MOV DH, 12
    MOV DL, 63
    MOV BH, 3Fh
    CALL DrawRect
    MOV DH, 12
    MOV DL, 16
    MOV SI, OFFSET tkSec2
    CALL PrintStrAt

    MOV DH, 14
    MOV DL, 16
    MOV SI, OFFSET tkOpt5
    CALL PrintStrAt
    MOV DH, 15
    MOV DL, 16
    MOV SI, OFFSET tkOpt6
    CALL PrintStrAt
    MOV DH, 17
    MOV DL, 16
    MOV SI, OFFSET tkOpt0
    CALL PrintStrAt

    MOV DH, 20
    MOV DL, 30
    MOV SI, OFFSET tkPrompt
    CALL PrintStrAt

tk_menu_read:
    MOV DH, 20
    MOV DL, 49
    CALL SetCursor
    MOV AH, 00h
    INT 16h

    CMP AL, '0'
    JE tk_go_main
    CMP AL, '1'
    JE tk_go_gray
    CMP AL, '2'
    JE tk_go_c2
    CMP AL, '3'
    JE tk_go_imm
    CMP AL, '4'
    JE tk_go_atoi
    CMP AL, '5'
    JE tk_go_logic
    CMP AL, '6'
    JE tk_go_arith
    JMP tk_menu_read

tk_go_main:  JMP main_menu
tk_go_gray:  JMP tk_do_gray
tk_go_c2:    JMP tk_do_c2
tk_go_imm:   JMP tk_do_imm
tk_go_atoi:  JMP tk_do_atoi
tk_go_logic: JMP tk_do_logic
tk_go_arith: JMP tk_do_arith

; [1] Binary -> Gray Code
tk_do_gray:
    CALL DrawToolkitFrame
    MOV DH, 7
    MOV DL, 17
    MOV SI, OFFSET tkInNumA
    CALL PrintStrAt
    CALL TK_ReadDecByte
    XOR AH, AH
    MOV BX, AX
    CALL BinaryToGray
    CALL TK_ShowResult8
    CALL TK_WaitBack
    JMP open_toolkit

; [2] Two's Complement (8-bit view)
tk_do_c2:
    CALL DrawToolkitFrame
    MOV DH, 7
    MOV DL, 17
    MOV SI, OFFSET tkInNumA
    CALL PrintStrAt
    CALL TK_ReadDecByte
    XOR AH, AH
    CALL ComplementA2
    CALL TK_ShowResult8
    CALL TK_WaitBack
    JMP open_toolkit

; [3] Immediate ASCII Stream
tk_do_imm:
    CALL DrawToolkitFrame
    MOV DH, 7
    MOV DL, 17
    MOV SI, OFFSET tkStreamLbl
    CALL PrintStrAt
    MOV DH, 10
    MOV DL, 17
    CALL SetCursor
    CALL ImmediateASCIIToInteger
    CALL TK_WaitBack
    JMP open_toolkit

; [4] ASCII String -> Integer
tk_do_atoi:
    CALL DrawToolkitFrame
    MOV DH, 7
    MOV DL, 17
    MOV SI, OFFSET tkInStrLbl
    CALL PrintStrAt
    MOV SI, OFFSET tkStrBuf
    XOR CX, CX
tk_read_str:
    MOV AH, 00h
    INT 16h
    CMP AL, 0Dh
    JE tk_read_str_done
    CMP CX, 10
    JE tk_read_str_done
    PUSH AX
    MOV AH, 0Eh
    INT 10h
    POP AX
    MOV [SI], AL
    INC SI
    INC CX
    JMP tk_read_str
tk_read_str_done:
    MOV BYTE PTR [SI], 0
    MOV SI, OFFSET tkStrBuf
    CALL ASCIIToInteger
    PUSH AX
    MOV CH, 14
    MOV CL, 17
    MOV DH, 16
    MOV DL, 62
    MOV BH, 0Ah
    CALL DrawRect
    POP AX
    PUSH AX
    MOV DH, 14
    MOV DL, 20
    MOV SI, OFFSET tkResDec
    CALL PrintStrAt
    CALL TK_PrintDecWord
    POP AX
    MOV DH, 15
    MOV DL, 20
    MOV SI, OFFSET tkResHex
    CALL PrintStrAt
    CALL TK_PrintHexByte
    CALL TK_WaitBack
    JMP open_toolkit

; [5] Logic Gates Lab (1-7)
tk_do_logic:
    CALL DrawToolkitFrame
    MOV DH, 5
    MOV DL, 16
    MOV SI, OFFSET tkGateMenu
    CALL PrintStrAt
    MOV DH, 7
    MOV DL, 17
    MOV SI, OFFSET tkGateSel
    CALL PrintStrAt

tk_lg_pick:
    MOV DH, 7
    MOV DL, 36
    CALL SetCursor
    MOV AH, 00h
    INT 16h
    CMP AL, '1'
    JB tk_lg_pick
    CMP AL, '7'
    JA tk_lg_pick
    MOV tkOpChoice, AL
    MOV AH, 0Eh
    INT 10h

    MOV DH, 9
    MOV DL, 17
    MOV SI, OFFSET tkInNumA
    CALL PrintStrAt
    CALL TK_ReadDecByte
    MOV tkValA, AL

    CMP tkOpChoice, '7'
    JE tk_lg_exec

    MOV DH, 11
    MOV DL, 17
    MOV SI, OFFSET tkInNumB
    CALL PrintStrAt
    CALL TK_ReadDecByte
    MOV tkValB, AL

tk_lg_exec:
    MOV AL, tkValA
    MOV BL, tkValB
    CMP tkOpChoice, '1'
    JE tk_l_and
    CMP tkOpChoice, '2'
    JE tk_l_or
    CMP tkOpChoice, '3'
    JE tk_l_xor
    CMP tkOpChoice, '4'
    JE tk_l_xnor
    CMP tkOpChoice, '5'
    JE tk_l_nand
    CMP tkOpChoice, '6'
    JE tk_l_nor
    CALL NOT_Operation
    JMP tk_lg_show
tk_l_and:  CALL AND_Operation
           JMP tk_lg_show
tk_l_or:   CALL OR_Operation
           JMP tk_lg_show
tk_l_xor:  CALL XOR_Operation
           JMP tk_lg_show
tk_l_xnor: CALL XNOR_Operation
           JMP tk_lg_show
tk_l_nand: CALL NAND_Operation
           JMP tk_lg_show
tk_l_nor:  CALL NOR_Operation
tk_lg_show:
    CALL TK_ShowResult8
    CALL TK_WaitBack
    JMP open_toolkit

; [6] Arithmetic Lab (1-4)
tk_do_arith:
    CALL DrawToolkitFrame
    MOV DH, 5
    MOV DL, 24
    MOV SI, OFFSET tkArithMenu
    CALL PrintStrAt
    MOV DH, 7
    MOV DL, 17
    MOV SI, OFFSET tkArithSel
    CALL PrintStrAt

tk_ar_pick:
    MOV DH, 7
    MOV DL, 41
    CALL SetCursor
    MOV AH, 00h
    INT 16h
    CMP AL, '1'
    JB tk_ar_pick
    CMP AL, '4'
    JA tk_ar_pick
    MOV tkOpChoice, AL
    MOV AH, 0Eh
    INT 10h

    MOV DH, 9
    MOV DL, 17
    MOV SI, OFFSET tkInNumA
    CALL PrintStrAt
    CALL TK_ReadDecByte
    MOV tkValA, AL

    MOV DH, 11
    MOV DL, 17
    MOV SI, OFFSET tkInNumB
    CALL PrintStrAt
    CALL TK_ReadDecByte
    MOV tkValB, AL

    MOV AL, tkValA
    MOV BL, tkValB
    CMP tkOpChoice, '1'
    JE tk_a_add
    CMP tkOpChoice, '2'
    JE tk_a_sub
    CMP tkOpChoice, '3'
    JE tk_a_mul
    JMP tk_a_div

tk_a_add:
    CALL ADD_Operation
    CALL TK_ShowResult8
    JMP tk_ar_done
tk_a_sub:
    CALL SUB_Operation
    CALL TK_ShowResult8
    JMP tk_ar_done
tk_a_mul:
    CALL MUL_Operation
    PUSH AX
    MOV CH, 14
    MOV CL, 17
    MOV DH, 16
    MOV DL, 62
    MOV BH, 0Ah
    CALL DrawRect
    POP AX
    MOV DH, 15
    MOV DL, 20
    MOV SI, OFFSET tkResDec
    CALL PrintStrAt
    CALL TK_PrintDecWord
    JMP tk_ar_done
tk_a_div:
    CMP BL, 0
    JE tk_a_div0
    CALL DIV_Operation
    PUSH AX
    MOV CH, 14
    MOV CL, 17
    MOV DH, 16
    MOV DL, 62
    MOV BH, 0Ah
    CALL DrawRect
    POP AX
    PUSH AX
    MOV DH, 14
    MOV DL, 20
    MOV SI, OFFSET tkResQ
    CALL PrintStrAt
    CALL TK_PrintDecByte
    POP AX
    MOV DH, 15
    MOV DL, 20
    MOV SI, OFFSET tkResR
    CALL PrintStrAt
    MOV AL, AH
    CALL TK_PrintDecByte
    JMP tk_ar_done
tk_a_div0:
    MOV CH, 14
    MOV CL, 17
    MOV DH, 16
    MOV DL, 62
    MOV BH, 0Ch
    CALL DrawRect
    MOV DH, 15
    MOV DL, 24
    MOV SI, OFFSET tkErrDiv
    CALL PrintStrAt
tk_ar_done:
    CALL TK_WaitBack
    JMP open_toolkit

; --- الخروج ---
exit_program:
    MOV AX, 4C00h
    INT 21h

; ==========================================
; 1. ImmediateASCIIToInteger
; ==========================================
ImmediateASCIIToInteger PROC
    MOV AH, 01h

ImmediateLoop:
    INT 21h

    CMP AL, 0Dh
    JE ImmediateDone

    CMP AL, '0'
    JB ImmediateLoop

    CMP AL, '9'
    JA ImmediateLoop

    MOV DL, AL
    SUB DL, '0'
    ADD DL, '0'

    MOV AH, 02h
    INT 21h

    MOV AH, 01h
    JMP ImmediateLoop

ImmediateDone:
    MOV DL, '|'
    MOV AH, 02h
    INT 21h
    RET
ImmediateASCIIToInteger ENDP

; ==========================================
; 2. ASCIIToInteger
; Input: SI = string address
; Output: AX = integer
; ==========================================
ASCIIToInteger PROC
    XOR AX, AX

ASCII_Loop:
    MOV BL, [SI]

    CMP BL, 0
    JE ASCII_Done

    CMP BL, '0'
    JB ASCII_Next

    CMP BL, '9'
    JA ASCII_Next

    SUB BL, '0'

    MOV BH, 10
    MUL BH

    XOR BH, BH
    ADD AX, BX

ASCII_Next:
    INC SI
    JMP ASCII_Loop

ASCII_Done:
    RET
ASCIIToInteger ENDP

; ==========================================
; 3. BinaryToGray
; Input: BX
; Output: AX
; ==========================================
BinaryToGray PROC
    MOV AX, BX
    SHR BX, 1
    XOR AX, BX
    RET
BinaryToGray ENDP

; ==========================================
; 4. ComplementA2
; Input/Output: AX
; ==========================================
ComplementA2 PROC
    NOT AX
    INC AX
    RET
ComplementA2 ENDP

; ==========================================
; 5. AND
; ==========================================
AND_Operation PROC
    AND AL, BL
    RET
AND_Operation ENDP

; ==========================================
; 6. OR
; ==========================================
OR_Operation PROC
    OR AL, BL
    RET
OR_Operation ENDP

; ==========================================
; 7. XOR
; ==========================================
XOR_Operation PROC
    XOR AL, BL
    RET
XOR_Operation ENDP

; ==========================================
; 8. XNOR
; ==========================================
XNOR_Operation PROC
    XOR AL, BL
    NOT AL
    RET
XNOR_Operation ENDP

; ==========================================
; 9. NAND
; ==========================================
NAND_Operation PROC
    AND AL, BL
    NOT AL
    RET
NAND_Operation ENDP

; ==========================================
; 10. NOR
; ==========================================
NOR_Operation PROC
    OR AL, BL
    NOT AL
    RET
NOR_Operation ENDP

; ==========================================
; 11. NOT
; ==========================================
NOT_Operation PROC
    NOT AL
    RET
NOT_Operation ENDP

; ==========================================
; 12. ADD
; ==========================================
ADD_Operation PROC
    ADD AL, BL
    RET
ADD_Operation ENDP

; ==========================================
; 13. SUB
; ==========================================
SUB_Operation PROC
    SUB AL, BL
    RET
SUB_Operation ENDP

; ==========================================
; 14. MUL
; AL * BL = AX
; ==========================================
MUL_Operation PROC
    MUL BL
    RET
MUL_Operation ENDP

; ==========================================
; 15. DIV
; AX / BL
; Quotient: AL
; Remainder: AH
; ==========================================
DIV_Operation PROC
    CMP BL, 0
    JE DivisionError

    MOV AH, 0
    DIV BL
    RET

DivisionError:
    RET
DIV_Operation ENDP

END