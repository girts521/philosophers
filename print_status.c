#include "philosopher.h"

void	print_status(t_philo *philo, char *action)
{
	char *color[] = {
    "\033[1;31m", // Red
    "\033[1;32m", // Green
    "\033[1;33m", // Yellow
    "\033[1;34m", // Blue
    "\033[1;35m", // Magenta
    "\033[1;36m"  // Cyan
	};
	pthread_mutex_lock(philo->dead_lock);
    if (*philo->dead == 1)
    {
        pthread_mutex_unlock(philo->dead_lock);
        return; 
    }
	printf("%s %lld   %d    %s \n"RESET, color[philo->id % 6], ft_get_time() - philo->start_time, philo->id, action);
	pthread_mutex_unlock(philo->dead_lock);
}

void rest_in_peace(int id, long long time)
{
	printf("%lld %d died\n", time, id);
}
