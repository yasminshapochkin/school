#ifndef _EX3_ 
#define _EX3_

#define PRIO_PHILS 120 // Philosother priority 

#define NUM_OF_PHILS 5 // NumberOf Philosophers 

#define ITER 5

#define STACK_SIZE 2000

#define EAT 2 

#define THINK 2 

void philEntryPoint (int num);               // Procedure for each philosopher ( think, take forks, eat) 

void philInit (void);            // Create philosopher tasks and create semaphors 

void displayPhilosophers (int num);        // Monitoring task to display the current system state 

void tookLeft(int num);

void tookRight(int num);
void monitorTask(void);

#endif 
