# Greenhouse Automation and Crop Monitoring System

A comprehensive blockchain-based greenhouse management system built with Clarity smart contracts for the Stacks blockchain.

## Overview

This system provides automated greenhouse operations through five interconnected smart contracts that handle environmental monitoring, irrigation, pest management, harvest optimization, and energy consumption tracking.

## System Architecture

### Core Contracts

1. **Environmental Monitor** (`environmental-monitor.clar`)
    - Temperature, humidity, light, and CO2 monitoring
    - Automated alerts and threshold management
    - Historical data tracking

2. **Irrigation Controller** (`irrigation-controller.clar`)
    - Automated watering schedules
    - Soil moisture monitoring
    - Fertilization management
    - Water usage optimization

3. **Pest Management** (`pest-management.clar`)
    - Pest detection and identification
    - Treatment scheduling and tracking
    - Disease monitoring and prevention
    - Integrated pest management protocols

4. **Harvest Optimizer** (`harvest-optimizer.clar`)
    - Crop maturity tracking
    - Optimal harvest timing predictions
    - Quality assessment and grading
    - Yield forecasting

5. **Energy Monitor** (`energy-monitor.clar`)
    - Power consumption tracking
    - Equipment efficiency monitoring
    - Cost optimization
    - Renewable energy integration

## Features

### Environmental Control
- Real-time sensor data collection
- Automated climate control responses
- Customizable threshold settings
- Historical trend analysis

### Smart Irrigation
- Soil moisture-based watering
- Nutrient delivery scheduling
- Water conservation optimization
- Multi-zone management

### Pest & Disease Management
- Early detection systems
- Treatment protocol automation
- Organic and chemical treatment tracking
- Prevention strategy implementation

### Harvest Intelligence
- Maturity assessment algorithms
- Quality prediction models
- Optimal timing recommendations
- Yield optimization strategies

### Energy Efficiency
- Real-time consumption monitoring
- Equipment performance tracking
- Cost analysis and optimization
- Sustainability metrics

## Data Structures

### Environmental Data
- Temperature (°C)
- Humidity (%)
- Light intensity (lux)
- CO2 levels (ppm)
- Soil pH and moisture

### Irrigation Data
- Water flow rates
- Nutrient concentrations
- Application schedules
- System pressure monitoring

### Pest Management Data
- Pest identification and counts
- Treatment applications
- Effectiveness tracking
- Prevention measures

### Harvest Data
- Crop maturity indicators
- Quality assessments
- Yield measurements
- Market timing data

### Energy Data
- Power consumption (kWh)
- Equipment efficiency ratings
- Cost per operation
- Carbon footprint metrics

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation
\`\`\`bash
npm install
clarinet check
clarinet test
\`\`\`

### Testing
\`\`\`bash
npm test
\`\`\`

### Deployment
\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Setting Environmental Thresholds
```clarity
(contract-call? .environmental-monitor set-thresholds u2200 u2800 u40 u70 u30000 u50000 u600 u800)
