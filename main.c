#include "philosopher.h"

int main(int argc, char **argv)
{
	t_philo *philosophers;
	t_philo	*health_monitor;
	int i; 

	philosophers = initialize_simulation(argc, argv);
	if (!philosophers)
	{
		printf(RED"Failed to initialize_simulation. \n"RESET);
		return (1);
	}
	health_monitor = setup_health_monitor(philosophers);
	if (!health_monitor)
	{
		printf(RED"Failed to setup monitor! \n"RESET);
		return (1);
	}
	link_philosophers_to_monitor(philosophers, health_monitor);
	start_philosopher_threads(philosophers);
	pthread_create(&health_monitor->philo_thread, NULL,
			check_philosopher_health, health_monitor);
	pthread_join(health_monitor->philo_thread, NULL);
	i = 0;
	while (i < philosophers->num_philosophers)
	{
		pthread_join(philosophers[i].philo_thread, NULL);
		i++;
	}
	return (clean_garbage(philosophers, health_monitor), 0);
}
