/*EXPERIMENT 2*/
/* includes */
#include "vxWorks.h"
#include "taskLib.h"
#include "semLib.h"
#include "stdio.h"
#define ITER 10
#define STACK_SIZE 2000

/* function prototypes */
void taskOne(void);
void taskTwo(void);

/* globals */

SEM_ID semBinary;
int global = 0;

void binary(void)
{
    int taskIdOne, taskIdTwo;
    /* create semaphore with semaphore available and queue tasks on FIFO basis */
    semBinary = semBCreate(SEM_Q_FIFO, SEM_FULL);
    taskIdOne = taskSpawn("t1", 101, 0x100, STACK_SIZE, (FUNCPTR)taskOne, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0); // משימה ראשונה נוצרת עם עדיפות ראשונה ומפקיעה את בינארי

    // לאחר שהמשימה הראשונה סיימה חוזר לרוץ
    taskIdTwo = taskSpawn("t2", 101, 0x100, STACK_SIZE, (FUNCPTR)taskTwo, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
    // בינארי יוצר את שני הסמפורים, אין הפקעה כי עדיפותו גבוהה יותר. מסיים ומפנה את מקומו למשימה הבאה. נניח שהמעבד בוחר לפי fifo את המשימה הבאה.
    // משימה שניה נוצרת עם עדיפות ראשונה ומפקיעה את בינארי
}
void taskOne(void)
{
<<<<<<< HEAD
//רץ ראשון לפי fifo של המעבד (הנחה)
//רץ לאחר הפקעת משימת binary
int i;
for (i=0; i < ITER; i++)
{
semTake(semBinary,WAIT_FOREVER); /* wait indefinitely for semaphore */ //לוקח סמפור
//לוקח סמפור
printf("I am taskOne and global = %d......................\n", ++global);
semGive(semBinary); /* give up semaphore */ //משחרר את הסמפור
//משחרר את הסמפור
}
//ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
//ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה.
=======
    // רץ ראשון לפי fifo של המעבד (הנחה)
    // רץ לאחר הפקעת משימת binary
    int i;
    for (i = 0; i < ITER; i++)
    {
        semTake(semBinary, WAIT_FOREVER); /* wait indefinitely for semaphore */ // לוקח סמפור
        // לוקח סמפור
        printf("I am taskOne and global = %d......................\n", ++global);
        semGive(semBinary); /* give up semaphore */ // משחרר את הסמפור
        // משחרר את הסמפור
    }
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה.
>>>>>>> c23e34c1eba63a59cf00b042a69fc3b18f227129
}

void taskTwo(void)
{
    // רץ שני לפי fifo של המעבד (הנחה)
    // רץ לאחר הפקעת משימת binary

<<<<<<< HEAD
int i;
for (i=0; i < ITER; i++)
{
semTake(semBinary,WAIT_FOREVER); /* wait indefinitely for semaphore */ //לוקח סמפור
//לוקח סמפור
printf("I am taskTwo and global = %d----------------------\n", --global);
semGive(semBinary); /* give up semaphore */ //משחרר את הסמפור
//משחרר את הסמפור
}
//ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
//ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
=======
    int i;
    for (i = 0; i < ITER; i++)
    {
        semTake(semBinary, WAIT_FOREVER); /* wait indefinitely for semaphore */ // לוקח סמפור
        // לוקח סמפור
        printf("I am taskTwo and global = %d----------------------\n", --global);
        semGive(semBinary); /* give up semaphore */ // משחרר את הסמפור
        // משחרר את הסמפור
    }
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
}
/* includes */
#include "vxWorks.h"
#include "taskLib.h"
#include "semLib.h"
#include "stdio.h"
#define ITER 10
#define STACK_SIZE 2000

/* function prototypes */
void taskOne(void);
void taskTwo(void);

/* globals */

SEM_ID semBinary;
int global = 0;

void binary(void)
{
    int taskIdOne, taskIdTwo;
    /* create semaphore with semaphore available and queue tasks on FIFO basis */
    semBinary = semBCreate(SEM_Q_FIFO, SEM_FULL);
    taskIdOne = taskSpawn("t1", 101, 0x100, STACK_SIZE, (FUNCPTR)taskOne, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0); // משימה ראשונה נוצרת עם עדיפות ראשונה ומפקיעה את בינארי

    // לאחר שהמשימה הראשונה סיימה חוזר לרוץ
    taskIdTwo = taskSpawn("t2", 101, 0x100, STACK_SIZE, (FUNCPTR)taskTwo, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
    // בינארי יוצר את שני הסמפורים, אין הפקעה כי עדיפותו גבוהה יותר. מסיים ומפנה את מקומו למשימה הבאה. נניח שהמעבד בוחר לפי fifo את המשימה הבאה.
    // משימה שניה נוצרת עם עדיפות ראשונה ומפקיעה את בינארי
}
void taskOne(void)
{
    // רץ ראשון לפי fifo של המעבד (הנחה)
    // רץ לאחר הפקעת משימת binary
    int i;
    for (i = 0; i < ITER; i++)
    {
        semTake(semBinary, WAIT_FOREVER); /* wait indefinitely for semaphore */ // לוקח סמפור
        // לוקח סמפור
        printf("I am taskOne and global = %d......................\n", ++global);
        semGive(semBinary); /* give up semaphore */ // משחרר את הסמפור
        // משחרר את הסמפור
    }
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה.
}

void taskTwo(void)
{
    // רץ שני לפי fifo של המעבד (הנחה)
    // רץ לאחר הפקעת משימת binary

    int i;
    for (i = 0; i < ITER; i++)
    {
        semTake(semBinary, WAIT_FOREVER); /* wait indefinitely for semaphore */ // לוקח סמפור
        // לוקח סמפור
        printf("I am taskTwo and global = %d----------------------\n", --global);
        semGive(semBinary); /* give up semaphore */ // משחרר את הסמפור
        // משחרר את הסמפור
    }
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
    // ממשיך לרוץ עד שמסיים. אין הפקעות או השהייה
>>>>>>> c23e34c1eba63a59cf00b042a69fc3b18f227129
}
