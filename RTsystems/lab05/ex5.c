#include "ex5.h"
#include "vxWorks.h"
#include "taskLib.h"
#include "semLib.h"
#include "stdio.h"


/*globals lab 03*/
SEM_ID semBinary;
SEM_ID semT4;
int VAR = 0;

/*globals lab 05*/
int globalCounter = 0; // eatingCurrently
int eating[NUM_OF_PHILS] = {0};
SEM_ID semB;
SEM_ID semC;
SEM_ID Forks[NUM_OF_PHILS];

void increase(int i, int ticks)
{
   int j;
   for (j = 0; j < ITER; j++){
       semTake(semBinary, WAIT_FOREVER);
       VAR += i;
       semGive(semBinary);
       taskDelay(ticks);
   }
}


void task3(){
   int i;
   for (i = 0; i < ITER; i++){
       semTake(semBinary, WAIT_FOREVER);
       if (VAR % 5 == 0 || VAR % 3 == 0){
           semGive(semBinary);
           semGive(semT4);
       }
       else{ semGive(semBinary); }
       taskDelay(20);
   }
}


void task4(){
   int i;
   while (1) {
       semTake(semT4, WAIT_FOREVER);
       semTake(semBinary, WAIT_FOREVER);
       if (VAR % 5 == 0){printf("VAR is divided by 5\n");}
       else if (VAR % 3 == 0){ printf("VAR is divided by 3\n"); }
       semGive(semBinary);
   }
}



void printLab02(int i , int tick){
	int j;
	for(j= 0 ; j < ITER ; j++){
		printf("Hello - I am task%d %d\n" ,i , taskIdSelf());
		taskDelay(tick);
	}

}



void philEntryPoint(int num){
	int t;
	//int gotTwoForks=0;
	
	for (t=0;t<=ITER;t++){
		taskDelay(THINK);
		
		semTake(semC,WAIT_FOREVER);
		semTake(Forks[num],WAIT_FOREVER);
		//printf("%d got left fork\n",num);
		taskDelay(5);
		semTake(Forks[(num+1)%NUM_OF_PHILS],WAIT_FOREVER);
		//printf("%d got right fork\n",num);

		//gotTwoForks++;
		semTake(semB,WAIT_FOREVER);
		eating[num]++;
		globalCounter++; //currentlyEating 
		displayPhilosophers(globalCounter ,eating[num] , num);
		semGive(semB);
		
		taskDelay(EAT);

		semTake(semB,WAIT_FOREVER);
		semGive(Forks[num]);
		globalCounter--;
		//displayPhilosophers(globalCounter,eating[num],num);
		semGive(semB);
		semGive(Forks[(num+1)%NUM_OF_PHILS]);
		semGive(semC);

	}
}


void monitorTask(void){
	
	int i ;
	for(i=0;i<30;i++){
		taskDelay(4);
		 semTake(semB, WAIT_FOREVER);
		 printf("currently eating %d\n", globalCounter);
		 semGive(semB);
	}
}
void displayPhilosophers(int num , int eats, int phil){
	printf("currently eating: %d philosofers, phil %d ate %d times\n ",num,phil , eats);
}

void mainFunc(void){
	//lab 02 tasks // 20 40
	taskSpawn("task1",119,0x100,STACK_SIZE,printLab02,1,5,0,0,0,0,0,0,0,0);
	taskSpawn("task2",119,0x100,STACK_SIZE,printLab02,2,7,0,0,0,0,0,0,0,0);
	
	//lab03 tasks 
	int taskIdOne, taskIdTwo, taskIdThree, taskIdFour;
	semBinary = semBCreate(SEM_Q_FIFO, SEM_FULL);
	semT4 = semBCreate(SEM_Q_FIFO, SEM_EMPTY);
	   
	semTake(semBinary, WAIT_FOREVER);
	VAR++;
	semGive(semBinary);
	taskIdOne = taskSpawn("t1", 118, 0x100, STACK_SIZE, (FUNCPTR)increase, 3, 3, 0, 0, 0, 0, 0, 0, 0, 0);
	taskIdTwo = taskSpawn("t2", 118, 0x100, STACK_SIZE, (FUNCPTR)increase, 5, 3, 0, 0, 0, 0, 0, 0, 0, 0);
	taskIdThree = taskSpawn("t3", 117, 0x100, STACK_SIZE, (FUNCPTR)task3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
	taskIdFour = taskSpawn("t4", 116, 0x100, STACK_SIZE, (FUNCPTR)task4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);
	//lab 04 tasks
	semB=semBCreate(SEM_Q_FIFO, SEM_FULL);
	semC=semCCreate(SEM_Q_FIFO, NUM_OF_PHILS-1);
	int i;
	for(i=0;i<NUM_OF_PHILS;i++){
		Forks[i] = semMCreate(SEM_Q_FIFO);
		int task= taskSpawn("t",PRIO_PHILS,0x100,STACK_SIZE,(FUNCPTR)philEntryPoint,i,0,0,0,0,0,0,0,0,0);

	}
	taskSpawn("monitor", 115, 0x100, STACK_SIZE,(FUNCPTR)monitorTask, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0);

}
