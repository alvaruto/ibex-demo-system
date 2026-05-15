// Copyright lowRISC contributors.
// Licensed under the Apache License, Version 2.0, see LICENSE for details.
// SPDX-License-Identifier: Apache-2.0

#include <stdbool.h>

#include "demo_system.h"
#include "gpio.h"
#include "pwm.h"
#include "timer.h"

#define USE_GPIO_SHIFT_REG 0

static void uart_puts(uart_t uart, const char *str) {
  while (*str != '\0') {
    uart_out(uart, *str);
    ++str;
  }
}

int main(void) {
  // This indicates how often the timer gets updated.
  timer_init();
  timer_enable(3000000);

  uint64_t last_elapsed_time = get_elapsed_time();
  uart_t uart0 = UART_FROM_BASE_ADDR(UART0_BASE);
  uart_t uart1 = UART_FROM_BASE_ADDR(UART1_BASE);


  while (1) {
    uint64_t cur_time = get_elapsed_time();

    if (cur_time != last_elapsed_time) {
      last_elapsed_time = cur_time;

      // Disable interrupts whilst outputting to prevent output for RX IRQ
      // happening in the middle
      set_global_interrupt_enable(0);

      // Print to both UARTs
      uart_puts(uart0, "Hi from uart0\n");
      uart_puts(uart1, "Hi from uart1\n");
      // Re-enable interrupts with output complete
      set_global_interrupt_enable(1);
    }
    asm volatile("wfi");
  }
}
