NAME = philo
CC = cc
CFLAGS = -Wall -Wextra -Werror -pthread 

SRCS = main.c health_monitor.c init_simulation.c libft.c parse_args.c philo_actions.c philo_states.c philo_threads.c print_status.c utils.c validate_args.c

OBJS := $(SRCS:.c=.o)

all: $(NAME)

$(NAME): $(OBJS) 
	$(CC) $(CFLAGS) $(OBJS) -o $@

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -rf $(OBJS)

fclean: clean
	rm -f $(NAME)
	rm -rf $(OBJS)

re: fclean all

.PHONY: all clean fclean re
