@multinode
==========

The *@multinode* (or *@Multinode*) decorator shall be used to define that a task
is going to use multiple nodes, using internal parallelism
(:numref:`multinode_task_python`).

.. IMPORTANT::

    The *@multinode* decorator only **reserves** the nodes and describes the
    process layout to the runtime; it does **not** launch any process by
    itself. The task function is responsible for managing its own parallelism
    (e.g. spawning processes through ``srun``, a cluster manager or a
    distributed framework). If the task simply needs to run an MPI binary or
    ``mpi4py`` code, use the *@mpi* decorator instead, which reserves the nodes
    and launches the processes
    (:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/06_MPI_decorator:@mpi`).

Definition
----------

.. code-block:: python
    :name: multinode_task_python
    :caption: Multinode task example

    from pycompss.api.multinode import multinode

    @multinode(computing_nodes="2")
    @task()
    def multinode_func():
         pass

The multinode annotation is prepared to receive different parameters. The
most important one is *computing_nodes*, used to define the number of nodes
required by the task (default: 1). Then, one can specify the number of processes
per node by using the parameter *processes_per_node*.
By default, this number is equal to the number of cores of the nodes where the
multinode task is running. In the following block of code it can be seen how
to specify a number for the *processes_per_node* parameter.

.. code-block:: python
    :name: multinode_task_python_2
    :caption: Multinode task example with processes per node

    from pycompss.api.multinode import multinode
    from pycompss.api.constraint import constraint

    @multinode(computing_nodes="2", processes_per_node="8")
    @task()
    def multinode_func():
         pass

The *@multinode* decorator reserves the resources following a hierarchy that
can be tuned at three levels:

* ``computing_nodes`` (*@multinode*): number of nodes reserved for the task.
* ``processes_per_node`` (*@multinode*): number of processes that the task
  will run on each node. The total number of processes of the task is
  ``computing_nodes * processes_per_node``.
* ``computing_units`` (*@constraint*): number of cores assigned to each
  process. The runtime sets the ``OMP_NUM_THREADS`` environment variable of
  each process accordingly.

When the number of *processes_per_node* specified is smaller than the number
of cores in the node the processes can use more than one core. This can be
specified by using the constraint annotation with the *computing_units*
parameter. The number of *computing_units* will be the number of cores that
each process can use. In the next block of code we can see an example of
using both decorators with the parameters. With the values specified in the
example, the task will be executed in two nodes, in each node it can run up
to 8 processes, and each process will get assigned two cores. This example,
(:numref:`multinode_task_python_3`), can exploit internal parallelism at
process and even at thread level.

.. code-block:: python
    :name: multinode_task_python_3
    :caption: Multinode task example with processes and threads

    from pycompss.api.multinode import multinode
    from pycompss.api.constraint import constraint

    @constraint(computing_units="2")
    @multinode(computing_nodes="2", processes_per_node="8")
    @task()
    def multinode_func():
         pass

The execution environment
-------------------------

The task function can discover the resources reserved for its execution
through the following environment variables, which are set by the runtime on
each process:

.. LIST-TABLE::
    :header-rows: 1

    * - VARIABLE
      - DESCRIPTION
    * - ``COMPSS_NUM_NODES``
      - Number of nodes reserved for the task.
    * - ``COMPSS_NUM_PROCS``
      - Total number of processes of the task (``computing_nodes * processes_per_node``).
    * - ``COMPSS_HOSTNAMES``
      - Comma-separated list of the hostnames of the reserved nodes.
    * - ``COMPSS_NUM_THREADS``
      - Number of cores assigned to each process (equal to ``computing_units``).
    * - ``OMP_NUM_THREADS``
      - Same as ``COMPSS_NUM_THREADS``; useful for OpenMP-based codes.

In addition, the runtime populates the equivalent ``SLURM_`` environment
variables (``SLURM_NNODES``, ``SLURM_NTASKS``, ``SLURM_NODELIST``,
``SLURM_TASKS_PER_NODE``, ...) describing the reservation, so that
Slurm-aware tools and runtimes (such as ``srun`` or the Julia
ClusterManagers) can be used inside the task without further configuration.

:numref:`multinode_env_vars` shows a task that inspects its own allocation:

.. code-block:: python
    :name: multinode_env_vars
    :caption: Multinode task example inspecting the reserved resources

    import os

    from pycompss.api.multinode import multinode
    from pycompss.api.task import task

    @multinode(computing_nodes="2", processes_per_node="4")
    @task(returns=int)
    def inspect_allocation():
        num_nodes = int(os.environ["COMPSS_NUM_NODES"])   # 2
        num_procs = int(os.environ["COMPSS_NUM_PROCS"])   # 8
        hostnames = os.environ["COMPSS_HOSTNAMES"].split(",")
        print(f"Running {num_procs} processes on {num_nodes} nodes: {hostnames}")
        return 0

Running MPI applications within a multinode task
------------------------------------------------

The preferred way to run an MPI application as a task is the *@mpi*
decorator. However, *@multinode* gives full control of the process placement
to the task, which is useful when the MPI application must be launched with
specific options of the workload manager (e.g. ``srun`` with Slurm-specific
flags).

In this case, the task receives the MPI binary as a parameter and launches it
through the desired command, as shown in :numref:`multinode_task_python_4`.
Since the runtime populates the Slurm environment variables of the
reservation, ``srun`` places the processes on the nodes reserved by the
*@multinode* decorator.

.. WARNING::

    Do **not** combine *@multinode* and *@mpi* on the same task. *@mpi* takes
    over the resource reservation (the nodes are derived from its
    ``processes`` and ``processes_per_node`` properties) and launches the
    MPI runner itself.
    Reserve the nodes with *@multinode* only when the task function launches
    the processes on its own, as in the example above.

.. code-block:: python
    :name: multinode_task_python_4
    :caption: Multinode task example running an MPI binary with srun

    import subprocess

    from pycompss.api.multinode import multinode
    from pycompss.api.constraint import constraint
    from pycompss.api.task import task
    from pycompss.api.parameter import FILE_IN

    @multinode(computing_nodes="2", processes_per_node="8")
    @task(binary_mpi=FILE_IN, returns=str)
    def multinode_func(binary_mpi):
         command = "srun " + str(binary_mpi)
         process = subprocess.Popen(command, shell=True,
                                    stdout=subprocess.PIPE,
                                    stderr=subprocess.PIPE)
         stdout, stderr = process.communicate()
         return stdout.decode()

.. TIP::

    The values of the multinode parameters can be defined dynamically through
    environment variables using the ``${VAR}`` notation, which allows adapting
    the task parallelism to each execution environment without changing the
    code.

    .. code-block:: python
        :name: multinode_task_python_5
        :caption: Multinode task example with dynamic parameters

        @constraint(computing_units="${Computing_Units}")
        @multinode(computing_nodes="${Num_Nodes}", processes_per_node="${PPN}")
        @task(returns=str)
        def multinode_func():
            ...

Compatibility with task parameters
----------------------------------

The *@multinode* decorator is compatible with all the parameters of the task decorator.
This means that it can receive all the regular parameters that a regular COMPSs task
can receive, as shown in :numref:`multinode_task_python_4`.


Summary
-------

Next table summarizes the parameters of this decorator. Please note that ``working_dir`` and ``args`` are the only decorator properties that can contain task parameters
defined in curly braces.

+------------------------+-----------------------------------------------------------------------------------------------------------------------------------+
| Parameter              | Description                                                                                                                       |
+========================+===================================================================================================================================+
| **computing_nodes**    | Integer defining the number of computing nodes reserved for the task execution (only a single node is reserved by default).       |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------+
| **processes_per_node** | Integer defining the number of processes per node that the task will run. The total number of processes is ``computing_nodes``    |
|                        | times this value. By default, the number of cores of the nodes.                                                                   |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------+
