# Public Infrastructure Asset Management

Smart contract platform for public infrastructure asset managers to handle condition assessment, maintenance planning, capital budgeting, and work order management across municipal and government facilities.

## What This Does

The infrastructure-manager contract provides comprehensive asset lifecycle management for public infrastructure. Asset managers can register infrastructure with replacement costs, track condition scores through regular inspections, and create work orders for maintenance activities. The system automatically calculates maintenance schedules and manages work order workflows.

## Core Features

- Infrastructure asset registration with condition tracking
- Work order creation and management system
- Maintenance record keeping with cost tracking  
- Capital budget planning and allocation
- Condition assessment with scoring validation
- Optional assignment system for technician coordination

## Architecture Details

Built with scalable data structures supporting maintenance records, work orders, and capital budgets as separate entities. The create-work-order function uses tuple parameters for efficient data handling while maintaining Clarity's parameter constraints. Condition updates require manager authorization to ensure data integrity across the asset management workflow.
