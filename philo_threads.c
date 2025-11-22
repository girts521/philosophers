#include "philosopher.h"
#include <pthread.h>

void *philo_lifecycle(void *philo)
{
	t_philo *philosopher;

	philosopher = (t_philo *)philo;
	if (philosopher->num_philosophers == 1)
    {
        pthread_mutex_lock(&philosopher->fork_mutex[0]);
        print_status(philosopher, "has taken a fork");
        ft_sleep(philosopher->time_to_die);
        pthread_mutex_unlock(&philosopher->fork_mutex[0]);
        return (NULL);
    }
	if (philosopher->id % 2 == 0)
		ft_sleep(10);
	while (1)
	{
		pthread_mutex_lock(philosopher->dead_lock);
		if (*philosopher->dead == 1)
		{
			pthread_mutex_unlock(philosopher->dead_lock);
			break;
		}
		pthread_mutex_unlock(philosopher->dead_lock);
		get_fork(philosopher);
		start_eating(philosopher);
		release_forks(philosopher);
		start_sleeping(philosopher);
		start_thinking(philosopher);
	}
	return (NULL);
}

void start_philosopher_threads(t_philo *philosophers)
{
	int i;

	i = 0;
	while (i < philosophers->num_philosophers)
	{
		philosophers[i].start_time = ft_get_time();
		pthread_create(&philosophers[i].philo_thread, NULL, philo_lifecycle, &philosophers[i] );
		// pthread_detach(philosophers[i].philo_thread);
		i++;
	}
}
