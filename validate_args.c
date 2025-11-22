#include "philosopher.h"

bool	is_numeric(const char *str)
{
	while (*str)
	{
		if (!ft_isdigit(*str))
			return (false);
		str++;
	}
	return (true);
}

bool	validate_num_philosophers(const char *arg)
{
	if (!is_numeric(arg) || ft_atoi(arg) <= 0)
	{
		printf(RED"Error: Invalid number of philosophers\n"RESET);
		return (false);
	}
	return (true);
}

bool	validate_time_argument(const char *arg)
{
	if (!is_numeric(arg) || ft_atoi(arg) <= 0)
	{
		printf(RED"Error: Invalid time argument\n"RESET);
		return (false);
	}
	return (true);
}

bool	validate_num_must_eat(const char *arg)
{
	if (!is_numeric(arg) || ft_atoi(arg) <= 0)
	{
		printf(RED"Error: Invalid number of times to eat argument\n"RESET);
		return (false);
	}
	return (true);
}
