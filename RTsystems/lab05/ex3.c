#include "ex3.h"
#include "vxWorks.h"
#include "taskLib.h"
#include "semLib.h"
#include "stdio.h"

int globalCounter = 0;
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
        tookLeft(num);

        taskDelay(5);

        semTake(Forks[(num + 1) % NUM_OF_PHILS], WAIT_FOREVER);
        tookRight(num);

        gotTwoForks++;
        semTake(semB, WAIT_FOREVER);
        globalCounter++;
       // displayPhilosophers(globalCounter);
        semGive(semB);
        taskDelay(EAT);

        semTake(semB, WAIT_FOREVER);
        semGive(Forks[num]);
        globalCounter--;
        displayPhilosophers(globalCounter);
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
        int task = taskSpawn("t", PRIO_PHILS, 0x100, STACK_SIZE,(FUNCPTR)philEntryPoint, i, 0, 0, 0, 0, 0, 0, 0, 0, 0);
    }
   taskSpawn("monitor", 119, 0x100, STACK_SIZE,(FUNCPTR)monitorTask, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

}


void monitorTask(void){
	int i ;
	for(i=0;i<30;i++){
		taskDelay(4);
		 semTake(semB, WAIT_FOREVER);
		 displayPhilosophers(globalCounter);
		 semGive(semB);
	     

	}
	
}


void displayPhilosophers(int num){
    printf("currently eating: %d\n", num);
}

void tookLeft(int num)
{
    printf("took left fork: %d\n", num);
}

void tookRight(int num)
{
    printf("took Right fork: %d\n", num);
}
