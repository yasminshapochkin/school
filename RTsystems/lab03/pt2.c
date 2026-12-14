/*Part 2*/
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
SEM_ID semT4;
int VAR = 0;


void increase(int i, int ticks);
void task3();
void task4();


void AllTasks()
{
   int taskIdOne, taskIdTwo, taskIdThree, taskIdFour;
   semBinary = semBCreate(SEM_Q_FIFO, SEM_FULL);
   semT4 = semBCreate(SEM_Q_FIFO, SEM_EMPTY);
   semTake(semBinary, WAIT_FOREVER);
   VAR++;
   semGive(semBinary);


   taskIdOne = taskSpawn("t1", 105, 0x100, STACK_SIZE, (FUNCPTR)increase, 3,
                         15, 0, 0, 0, 0, 0, 0, 0, 0);
   taskIdTwo = taskSpawn("t2", 105, 0x100, STACK_SIZE, (FUNCPTR)increase, 5,
                         15, 0, 0, 0, 0, 0, 0, 0, 0);
   taskIdThree = taskSpawn("t2", 102, 0x100, STACK_SIZE, (FUNCPTR)task3, 0, 0,
                           0, 0, 0, 0, 0, 0, 0, 0);
   taskIdFour = taskSpawn("t2", 101, 0x100, STACK_SIZE, (FUNCPTR)task4, 0, 0,
                          0, 0, 0, 0, 0, 0, 0, 0);
}


void increase(int i, int ticks)
{
   int j;
   for (j = 0; j < ITER; j++)
   {
       semTake(semBinary, WAIT_FOREVER);
       VAR += i;
       semGive(semBinary);
       taskDelay(ticks);
   }
}


void task3()
{
   int i;
   for (i = 0; i < ITER; i++)
   {
       semTake(semBinary, WAIT_FOREVER);
       if (VAR % 5 == 0 || VAR % 3 == 0)
       {
           semGive(semBinary);
           semGive(semT4);
       }
       else
       {
           semGive(semBinary);
       }
       taskDelay(20);
   }
}


void task4()
{


   int i;
   while (1)
   {
       semTake(semT4, WAIT_FOREVER);
       semTake(semBinary, WAIT_FOREVER);
       if (VAR % 5 == 0)
       {
           printf("VAR is divided by 5\n");
       }
       else if (VAR % 3 == 0)
       {
           printf("VAR is divided by 3\n");
       }


       semGive(semBinary);
   }
}
