/**
 * Intentionally messy JavaScript file for auto-fix testing.
 *
 * This file contains deliberate code quality issues that Harbook Bot
 * should detect and fix automatically.
 *
 * Issues included:
 * - Unused variables
 * - Missing semicolons
 * - Incorrect spacing
 * - Using var instead of const/let
 * - Double quotes instead of single (if configured)
 */

var unusedVariable = "I am never used"

const express = require("express")
const fs = require("fs")

function calculateSum(a,b) {
  return a+b
}

function formatName(first,last) {
  return first + " " + last
}

const result = calculateSum(1,2)
console.log("Result: " + result)

const name = formatName("John","Doe")
console.log("Name: " + name)

module.exports = { calculateSum, formatName }