/**
 * @file registers.h
 * @brief Hardware register definitions and global state.
 */

#ifndef REGISTERS_H
#define REGISTERS_H

#include <stdint.h>

/**
 * @brief Global hardware peripheral registers.
 *
 * Holds the current control, status, and data register values.
 * Initialized to zero at startup in registers.c.
 */
extern volatile uint32_t g_control_reg;

/** @brief Lookup table mapping 8-bit opcodes to instruction metadata. */
extern const int ISA_TABLE[256];

extern int g_error_count; /**< Running count of runtime errors (inline style). */

#endif /* REGISTERS_H */