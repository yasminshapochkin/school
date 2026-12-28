#ifndef _EX4_ 
#define _EX4_

#define PRIO_PHILS 120 // Philosother priority 

#define NUM_OF_PHILS 5 // NumberOf Philosophers 

#define ITER 5

#define STACK_SIZE 2000

#define EAT 1 

#define THINK 1 

void philEntryPoint (int num);               // Procedure for each philosopher ( think, take forks, eat) 

void philInit (void);            // Create philosopher tasks and create semaphors 

void displayPhilosophers (int num,int eating, int i);        // Monitoring task to display the current system state 

void tookLeft(int num);

void tookRight(int num);
#endif 