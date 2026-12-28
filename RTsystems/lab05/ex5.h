
#ifndef _EX5_ 
#define _EX5_

#define PRIO_PHILS 120 // Philosother priority 
#define NUM_OF_PHILS 5 // NumberOf Philosophers 
#define TAKE_FOREVER 10 // Take Semaphore forever 
#define ITER 10
#define EAT 1 
#define THINK 1 
#define STACK_SIZE 2000

void mainFunc(void); 
void increase(int i, int ticks);
void task3();
void task4();
void taskOne(void);
void taskTwo(void);
//void philInit (void);             
void displayPhilosophers(int num , int eats, int phil);
void monitorTask(void);

#endif 

