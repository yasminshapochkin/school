#include "ex4.h"
#include "vxWorks.h"
#include "taskLib.h"
#include "semLib.h"
#include "stdio.h"

int globalCounter = 0;
int eating[NUM_OF_PHILS] = {0};
SEM_ID semB;
SEM_ID Forks[NUM_OF_PHILS];
SEM_ID cntSem;

void philEntryPoint(int num)
{
    int t;
    int gotTwoForks = 0;
    for (t = 0; t <= ITER; t++)
    {
        taskDelay(THINK);

        semTake(cntSem, WAIT_FOREVER);
        semTake(Forks[num], WAIT_FOREVER);

        taskDelay(20);

        semTake(Forks[(num + 1) % NUM_OF_PHILS], WAIT_FOREVER);

        
        semTake(semB, WAIT_FOREVER);
        globalCounter++;
        eating[num]++;
        displayPhilosophers(globalCounter, eating[num], num);
        semGive(semB);
        taskDelay(EAT);

        semTake(semB, WAIT_FOREVER);
        semGive(Forks[num]);
        globalCounter--;
        semGive(semB);
        semGive(Forks[(num + 1) % NUM_OF_PHILS]);
        semGive(cntSem);
    }
}

void philInit(void)
{
    semB = semBCreate(SEM_Q_FIFO, SEM_FULL);
    cntSem = semCCreate(SEM_Q_FIFO, NUM_OF_PHILS-1);
    int i;
    for (i = 0; i < NUM_OF_PHILS; i++)
    {
        Forks[i] = semMCreate(SEM_Q_FIFO);
        int task = taskSpawn("t", PRIO_PHILS, 0x100, STACK_SIZE,
                             (FUNCPTR)philEntryPoint, i, 0, 0, 0, 0, 0, 0, 0, 0, 0);
    }
}

void displayPhilosophers(int num, int eating, int i)
{
    printf("now eating: %d\n", num);
    printf("%d ate already %d times\n", i, eating);
}

void tookLeft(int num)
{
    printf("took left fork: %d\n", num);
}

void tookRight(int num)
{
    printf("took Right fork: %d\n", num);
}
