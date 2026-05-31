int cursor = 0;
char color = 0x07;

void putInMemory(int segment, int address, char character);
int getChar();

void printChar(char c)
{
    putInMemory(0xB800, cursor * 2,     c);
    putInMemory(0xB800, cursor * 2 + 1, color);
    cursor++;
}

void newline()
{
    int col = cursor - (cursor / 80) * 80;
    int spaces = 80 - col;
    int i;
    for (i = 0; i < spaces; i++) {
        putInMemory(0xB800, cursor * 2,     ' ');
        putInMemory(0xB800, cursor * 2 + 1, color);
        cursor++;
    }
}

void printString(char *str)
{
    int i = 0;
    while (str[i] != '\0') {
        printChar(str[i]);
        i++;
    }
}

void clearScreen()
{
    int i;
    color = 0x07;
    for (i = 0; i < 80 * 25; i++) {
        putInMemory(0xB800, i * 2,     ' ');
        putInMemory(0xB800, i * 2 + 1, 0x07);
    }
    cursor = 0;
}

int strcmp(char *a, char *b)
{
    int i = 0;
    while (a[i] != '\0' && b[i] != '\0') {
        if (a[i] != b[i]) return 0;
        i++;
    }
    return (a[i] == '\0' && b[i] == '\0');
}

int startsWith(char *str, char *prefix)
{
    int i = 0;
    while (prefix[i] != '\0') {
        if (str[i] != prefix[i]) return 0;
        i++;
    }
    return 1;
}

int atoi(char *str)
{
    int result = 0;
    int neg = 0;
    int i = 0;
    if (str[0] == '-') { neg = 1; i = 1; }
    while (str[i] >= '0' && str[i] <= '9') {
        result = result * 10 + (str[i] - '0');
        i++;
    }
    if (neg) return -result;
    return result;
}

void intToString(int n, char *buf)
{
    char tmp[12];
    int i = 0, j = 0, neg = 0;
    if (n == 0) { buf[0] = '0'; buf[1] = '\0'; return; }
    if (n < 0)  { neg = 1; n = -n; }
    while (n > 0) {
        tmp[i++] = '0' + (n - (n / 10) * 10);
        n = n / 10;
    }
    if (neg) buf[j++] = '-';
    while (i > 0) buf[j++] = tmp[--i];
    buf[j] = '\0';
}

void readString(char *buf)
{
    int i = 0;
    char c;
    while (1) {
        c = getChar();
        if (c == '\r' || c == '\n') break;
        if (c == '\b') {
            if (i > 0) {
                i--;
                cursor--;
                putInMemory(0xB800, cursor * 2,     ' ');
                putInMemory(0xB800, cursor * 2 + 1, color);
            }
            continue;
        }
        buf[i++] = c;
        printChar(c);
    }
    buf[i] = '\0';
}

int factorial(int n)
{
    int result = 1;
    int i;
    if (n < 0) return 0;
    for (i = 2; i <= n; i++) {
        result = result * i;
        if (result < 0) return -1;
    }
    return result;
}

char *skipSpaces(char *s)
{
    while (*s == ' ') s++;
    return s;
}

char *skipToken(char *s)
{
    while (*s != ' ' && *s != '\0') s++;
    return s;
}

void handleAdd(char *cmd)
{
    char *p = cmd + 3;
    int a, b;
    char buf[12];
    p = skipSpaces(p);
    a = atoi(p);
    p = skipToken(p);
    p = skipSpaces(p);
    b = atoi(p);
    intToString(a + b, buf);
    printString(buf);
}

void handleSub(char *cmd)
{
    char *p = cmd + 3;
    int a, b;
    char buf[12];
    p = skipSpaces(p);
    a = atoi(p);
    p = skipToken(p);
    p = skipSpaces(p);
    b = atoi(p);
    intToString(a - b, buf);
    printString(buf);
}

void handleFac(char *cmd)
{
    char *p = cmd + 3;
    int n, result;
    char buf[12];
    p = skipSpaces(p);
    n = atoi(p);
    result = factorial(n);
    if (result == -1) {
        printString("know your limit little bro.");
    } else {
        intToString(result, buf);
        printString(buf);
    }
}

void handleSeason(char *cmd)
{
    char *p = cmd + 6;
    p = skipSpaces(p);

    if (strcmp(p, "winter")) {
        color = 0x09;
        printString("winter mode");
    } else if (strcmp(p, "spring")) {
        color = 0x0A;
        printString("spring mode");
    } else if (strcmp(p, "summer")) {
        color = 0x0E;
        printString("summer mode");
    } else if (strcmp(p, "fall")) {
        color = 0x06;
        printString("fall mode");
    } else if (strcmp(p, "radiant")) {
        color = 0x0D;
        printString("radiant mode");
    } else {
        printString("unknown season");
    }
}

void handleTriangle(char *cmd)
{
    char *p = cmd + 8;
    int n, row, col;
    p = skipSpaces(p);
    n = atoi(p);
    for (row = 1; row <= n; row++) {
        for (col = 0; col < row; col++) {
            printChar('x');
        }
        newline();
    }
}

void handleHelp()
{
    printString("check add sub fac season triangle clear about");
}

void handleAbout()
{
    printString("Assistant's Last Gift OS v1.0");
}

void handleCheck()
{
    printString("ok");
}

void main()
{
    char cmd[64];

    clearScreen();

    printString("Welcome to Assistant's Last Gift");
    newline();

    printString("type 'help'");
    newline();
    newline();

    while (1) {
        printString("> ");
        readString(cmd);
        newline();

        if (strcmp(cmd, "check")) {
            handleCheck();
        } else if (strcmp(cmd, "clear")) {
            clearScreen();
            continue;
        } else if (strcmp(cmd, "about")) {
            handleAbout();
        } else if (strcmp(cmd, "help")) {
            handleHelp();
        } else if (startsWith(cmd, "add ")) {
            handleAdd(cmd);
        } else if (startsWith(cmd, "sub ")) {
            handleSub(cmd);
        } else if (startsWith(cmd, "fac ")) {
            handleFac(cmd);
        } else if (startsWith(cmd, "season ")) {
            handleSeason(cmd);
        } else if (startsWith(cmd, "triangle ")) {
            handleTriangle(cmd);
        } else {
            printString("unknown command. type 'help'");
        }

        newline();
    }
}