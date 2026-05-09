#pragma once

int getint(void);
int getch(void);
int getarray(int a[]);
void putint(int a);
void putch(int a);
void putarray(int n, int a[]);

float getfloat(void);
int getfarray(float a[]);
void putfloat(float a);
void putfarray(int n, float a[]);

void _sysy_starttime(int lineno);
void _sysy_stoptime(int lineno);

#define starttime() _sysy_starttime(__LINE__)
#define stoptime() _sysy_stoptime(__LINE__)
