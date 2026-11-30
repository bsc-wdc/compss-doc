.. spelling:word-list::

   pre
   pre-computed
   pre-requisites
   PredefinedTS


|:scroll:| Schedulers
#####################

This documentation provides an in-depth overview of the COMPSs scheduling system.
It explains how tasks are managed and scheduled within the runtime. Additionally, COMPSs
offers a variety of scheduling strategies—each designed with a specific function and purpose—that
will be described in detail in later sections.

Purpose and objectives
**********************

The COMPSs schedulers are responsible for dynamically assigning tasks to available computational resources (workers) while respecting task dependencies, resource constraints, and user-defined priorities. This ensures that applications execute efficiently regardless of the underlying hardware or system load.

* Optimize Task Execution: Improve overall execution times by carefully balancing the load across multiple resources.
* Adapt to Changing Conditions: Dynamically reassign and reschedule tasks based on real-time resource availability and system state.
* Facilitate Extensibility: Provide a framework that allows for different scheduling strategies—each with its unique trade-offs—to be integrated and used according to specific execution scenarios.

Scheduling Architecture Overview
********************************

The COMPSs scheduling architecture is based on a two-level model that separates global task orchestration from local resource management:

* TaskScheduler:
    * Receiving new tasks (referred to as allocatable actions).
    * Determining the best candidate resources based on multiple scoring metrics (e.g., task priority, resource availability, data locality).
    * Coordinating with resource schedulers to ensure that tasks are executed when their dependencies are satisfied.

* ResourceScheduler:
    * Maintains a list of tasks currently running on the resource.
    * Manages a priority queue for tasks that are blocked (due to insufficient local resources or pending dependencies).
    * Calculates detailed scores for tasks based on current local conditions.

.. figure:: ./Figures/taskscheduler.gif
   :alt: Task scheduling example
   :align: center
   :width: 900px

Provided Schedulers and Strategies
**********************************

COMPSs provides a wide range of scheduler implementations, each made to be used in different execution scenarios and performance objectives. These schedulers are organized into three main families, each employing unique strategies to manage task dependencies and resource constraints. In this section, we detail these families, explain their characteristics, and discuss their typical use cases, so that a COMPSs user is able to select the one they want to use.

Order Strict Schedulers
=======================

Order strict schedulers enforce a strict execution order based on task priorities once a task becomes dependency-free. Only the dependency-free task with the higher priority (score) is eligible for execution, even if there are free resources available that could otherwise run lower-priority tasks.

**Key Characteristics:**
  * Strict Priority Enforcement: No task overtakes a higher-priority dependency-free task.
  * Predictable Execution Order: Tasks are generally scheduled in a First-In-First-Out (FIFO) manner, based on their generation order.

Flag to use it: ``--scheduler=es.bsc.compss.scheduler.orderstrict.fifo.FifoTS``

**Use Cases:**
This family is ideal when it is critical to maintain a strict task order, ensuring that high-priority tasks are executed as soon as they become eligible, regardless of resource availability.

Lookahead Schedulers
====================

Lookahead schedulers also assign priorities to tasks as they become dependency-free. However, they provide more flexibility by allowing tasks with a lower priority to be executed if resources are insufficient to run the highest-priority task immediately. This approach can improve resource utilization and overall throughput in certain conditions.

**Variants and Key Strategies:**

* FIFO and LIFO Variants:
    * FIFO (First-In, First-Out):
         * Tasks are scheduled in the order they are generated.
         * Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.fifo.FifoTS``
    * LIFO (Last-In, First-Out):
         * Tasks are scheduled in the inverse order of their arrival.
         * Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.lifo.LifoTS``
* Locality-Based Variant:
    * Prioritizes tasks based on data locality first, then uses FIFO order for tie-breaking.
    * Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.locality.LocalityTS``
    * *Commonly used as the default scheduler for runcompss executions, where data locality can significantly impact performance.*
* Successors-Based Variants:

  These variants give higher priority to tasks that become dependency-free as a result of predecessor tasks' completion. This "successor" approach is designed to accelerate the overall workflow by quickly unlocking subsequent tasks.

    * Locality-Enhanced Successors:
         * Prioritizes the successors of a completed task, then considers data locality, and finally the task generation order.
         * If there are no weights defined for the parameters, it takes into account the number of parameters in each node.
         * This scheduler does not take into account the size of the data nor the transfer speed.
         * Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.successors.locality.LocalityTS``
         * *Typically used for local disk executions on supercomputers (SCs).*
    * FIFO/LIFO Successors:
         * Variants that, after prioritizing successors, schedule tasks in either FIFO or LIFO order.
         * FIFO Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.successors.fifo.FifoTS``
         * LIFO Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.successors.lifo.LifoTS``
    * Multi-Threaded Successors Variants:
         * These versions (prefixed with ``mt``) are designed for multi-threaded scheduling, enhancing scheduling throughput:
         * Flags:
             *  ``--scheduler=es.bsc.compss.scheduler.lookahead.mt.successors.locality.LocalityTS``
             *  ``--scheduler=es.bsc.compss.scheduler.lookahead.mt.successors.fifo.FifoTS``
             *  ``--scheduler=es.bsc.compss.scheduler.lookahead.mt.successors.lifo.LifoTS``
    * Constraint-Aware Successors:
         * Prioritize successors, then consider the tasks based on its resource constraints (e.g., computing units), and finally apply FIFO order.
         * Default Flag: ``--scheduler=es.bsc.compss.scheduler.lookahead.successors.constraintsfifo.ConstraintsFifoTS``
         * Multi-Threaded: ``--scheduler=es.bsc.compss.scheduler.lookahead.mt.successors.constraintsfifo.ConstraintsFifoTS``

**Use Cases:**
Lookahead schedulers are beneficial when balancing strict prioritization with overall resource utilization. They are particularly useful in environments where resource availability can be a bottleneck, and allowing lower-priority tasks to run prevents idle resources and increases throughput.

Full Graph Schedulers
=====================

Full graph schedulers take a global view of the entire application's task graph. They not only consider data dependencies but also explicitly manage resource dependencies among tasks. These schedulers dynamically redefine resource dependencies to optimize execution based on multiple objectives.

**Key Characteristics:**
  * Global Optimization: Considers the complete task graph rather than only dependency-free tasks.
  * Multi-Objective Function: Often employs a multi-objective function that balances execution time, energy consumption, and cost.
  * Flag: ``scheduler=es.bsc.compss.scheduler.fullgraph.multiobjective.MOScheduler``

**Use Cases:**
Full graph schedulers are best suited for complex workflows where a global optimization can yield significant improvements. Their comprehensive approach is ideal in scenarios where trade-offs between execution time, energy, and cost are critical, although this may come at the expense of higher computational overhead during scheduling.

Predefined Scheduler
====================

The **Predefined Scheduler** is a specialized task scheduler for COMPSs that allows users to specify a predetermined execution plan for their tasks. Instead
of relying on dynamic scheduling decisions, this scheduler follows a predefined configuration that specifies exactly which tasks should run on which resources
and in what order.

**Key Characteristics**
  * Follow a predefined plan: Follows exactly the predefined plan set by the user at ``scheduler_config_file``.
  * Scheduling dependencies: A new type of dependency can be added in this scheduler.
  * Flag: ``scheduler=es.bsc.compss.scheduler.predefined.PredefinedTS scheduler_config_file=path/to/config.json``

**Use Cases**
  * **Reproducibility**: Ensure tasks execute in the exact same order across multiple runs.
  * **Performance Optimization**: Apply a pre-computed optimal scheduling plan.
  * **Testing and Debugging**: Validate specific execution scenarios.
  * **Resource-Constrained Environments**: Explicitly control task placement on specific resources.

.. Note::
    Only resource-level scheduling is supported, **NOT** thread-level scheduling, therefore the traces may vary between executions, but the execution pattern stays the same.
    To see extended information about this scheduler and how to use it check :ref:`predefined_scheduler_how_it_works` and subsequent sections.

.. include:: ./04_Scheduling/01_Predefined_Scheduler_inc.rst


Schedulers Summary
==================

Table with the provided schedulers within the COMPSs release:

.. table:: Schedulers
    :name: schedulers description

    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | **Class name**                                                                     | **Family**      | **Description**                                                     | **Comments**                              |
    +====================================================================================+=================+=====================================================================+===========================================+
    | es.bsc.compss.scheduler.orderstrict.fifo.FifoTS                                    | order-strict    | Prioritizes task generation order (FIFO).                           |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.fifo.FifoTS                                      | lookahead       | Prioritizes task generation order (FIFO).                           |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.lifo.LifoTS                                      | lookahead       | Prioritizes task generation order (LIFO).                           |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.locality.LocalityTS                              | lookahead       | Prioritizes data location and then (FIFO) task generation.          | Default on runcompss executions           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.successors.locality.LocalityTS                   | lookahead       | Prioritizes the successors of the ended task, then the data         | Default for local disk executions on SCs  |
    |                                                                                    | - successors    | locality on the worker and then the generation order.               |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.mt.successors.locality.LocalityTS                | lookahead       | Prioritizes the successors of the ended task, then the data         | Multi-threaded implementation.            |
    |                                                                                    | - successors    | locality on the worker and then the generation order.               |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.successors.fifo.FifoTS                           | lookahead       | Prioritizes the successors of the ended task, and then the          |                                           |
    |                                                                                    | - successors    | generation order.                                                   |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.mt.successors.fifo.FifoTS                        | lookahead       | Prioritizes the successors of the ended task, and then the          | Multi-threaded implementation.            |
    |                                                                                    | - successors    | generation order.                                                   | Default for shared disk executions on SCs |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.successors.lifo.LifoTS                           | lookahead       | Prioritizes the successors of the ended task, and then the          |                                           |
    |                                                                                    | - successors    | inverse generation order.                                           |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.mt.successors.lifo.LifoTS                        | lookahead       | Prioritizes the successors of the ended task, and then the          | Multi-threaded implementation.            |
    |                                                                                    | - successors    | inverse generation order.                                           |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.successors.constraintsfifo.ConstraintsFifoTS     | lookahead       | Prioritizes the successors of the ended task, then the task         |                                           |
    |                                                                                    | - successors    | constraints (``computing_units``) and then generation order (FIFO). |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.lookahead.mt.successors.constraintsfifo.ConstraintsFifoTS  | lookahead       | Prioritizes the successors of the ended task, then the task         | Multi-threaded implementation.            |
    |                                                                                    | - successors    | constraints (``computing_units``) and then generation order (FIFO). |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.fullgraph.multiobjective.MOScheduler                       | full graph      | Based on a multi-objective function (time, energy, cost).           |                                           |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+
    | es.bsc.compss.scheduler.predefined.PredefinedTS                                    | predefined      | Allows users to specify a predetermined execution plan for their    | Users need to create their own scheduling |
    |                                                                                    |                 | tasks. The scheduler follows this exact configuration.              | plan.                                     |
    +------------------------------------------------------------------------------------+-----------------+---------------------------------------------------------------------+-------------------------------------------+


Specifying the ``--scheduler=<class>`` option when launching a COMPSs execution with
``enqueue_compss`` or ``runcompss`` selects the scheduler that will drive the execution.
In the case of having an agents deployment, the option indicates the scheduler used by
that agent; agents deployment allows combining different scheduling strategies by
setting up a different policy on each agent.

Optimizing using previous task profiles
***************************************

COMPSs leverages task execution profiles and configurable parameters to optimize scheduling decisions throughout an application's lifecycle. These profiles capture key performance metrics (such as average, minimum, and maximum execution times) for each task implementation, enabling the scheduler to estimate resource usage and execution duration accurately. At startup, users can provide an input profile file using the ``--input_profile=<path>`` option, which allows the scheduler to utilize historical performance data from the very beginning, thereby improving early task assignment decisions. As tasks are executed, the scheduler dynamically updates these profiles and incorporates this information into its scoring functions, which penalize slower implementations. Upon completion, the updated profiles are saved via the ``--output_profile=<path>`` option, creating a continuous learning loop that adapts to changes in resource performance and workload characteristics over time. This integration of execution profiles not only enhances scheduling accuracy but also improves load balancing and overall resource utilization, leading to more predictable and efficient distributed execution of tasks.

Controlling the number of tasks to schedule
*******************************************

Schedulers and other objects of the runtime may suffer some overload if the number of tasks grows uncontrollably. As a consequence of this overload, the performance of the runtime may be impacted in some cases. This only occurs in a small amount of applications with very specific characteristics. However, the runtime incorporates a tool to control and limit the number of tasks waiting to be scheduled. This tool is known as *throttling*, and implements a **backpressure mechanism**: when the number of alive tasks (created but not yet finished) reaches the defined limit, the runtime blocks the main code (task generation) until running tasks finish, slowing down the application instead of overwhelming the runtime. The control of the number of tasks can be done through the usage of the following environment variable.

Environment Variables
=====================

  * **COMPSS_THROTTLE_MAX_TASKS**: This environment variable defines the maximum number of tasks that the runtime can have alive (i.e. created but not yet finished). Once the number of alive tasks reaches this number, the runtime stops the task generation and resumes it as soon as a running task finishes and releases its slot. This environment variable must be defined as an integer.

In order to clarify, for example, if the ``COMPSS_THROTTLE_MAX_TASKS`` variable is set to 100000, the runtime will create tasks until it has 100000 tasks that are not finished yet. The task generation will not stop if the runtime never reaches the number of 100000 alive tasks. Once this number is reached, the main code is blocked until a task finishes, and the task generation resumes automatically from that moment.
By default, this is, when the environment variable is not defined, the runtime generates any number of tasks that it finds in the application being executed. This default behavior is usually the best option. Only few applications with very specific characteristics, for example, applications with a huge number of tasks (near a million or more) can benefit from limiting the number of generated tasks, since it prevents the master from exhausting its memory by accumulating the metadata of all the pending tasks, and avoids overloading the scheduler.

.. NOTE::

    The ``COMPSS_THROTTLE_MAX_TASKS`` variable limits the task generation at the **master** side. To limit the number of simultaneous tasks running on each **worker node**, use the ``--max_tasks_per_node=<int>`` option of the ``runcompss`` or ``enqueue_compss`` commands instead. Both mechanisms can be combined: ``COMPSS_THROTTLE_MAX_TASKS`` controls how many tasks are in flight in the whole runtime, while ``max_tasks_per_node`` controls the execution parallelism of each node.

