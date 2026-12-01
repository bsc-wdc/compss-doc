@mpi
====

The *@mpi* (or @Mpi) decorator shall be used to define that a task
is going to run an MPI application. COMPSs takes care of managing the
resources, launching the MPI runner and placing the processes on the nodes,
while the rest of the application can keep producing other tasks in parallel.

The decorator supports two kinds of MPI tasks:

* **Binary mode**: the task invokes a compiled MPI executable (e.g. C, C++,
  Fortran, etc.). The function body is left empty and the ``binary`` property
  indicates the executable to run.
* **Python mode**: the task runs MPI code written with python and ``mpi4py``.
  The ``binary`` property is omitted and the MPI code is written inside the
  function body.

.. TIP::

    To choose the right decorator for MPI/multi-node parallelism:

    * Use *@mpi* to run a single MPI program (a binary or ``mpi4py`` code) as a
      task. The runtime reserves the nodes and launches the processes.
    * Use *@mpmd_mpi* to run several *different* MPI programs inside the
      same MPI communicator within a single task
      (:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/07_MPMD_MPI_decorator:@mpmd_mpi`).
    * Use *@multinode* to reserve several nodes for a task that manages its
      own processes (e.g. through ``srun``); it does **not** launch MPI
      processes by itself
      (:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/09_Multinode_decorator:@multinode`).

Running an MPI binary
---------------------

:numref:`mpi_task_python` defines a task that invokes the MPI executable
``simulation.bin`` with 4 MPI processes. The task parameters are automatically
used as the binary invocation parameters (following their order in the
function definition), exactly as with the *@binary* decorator. Please, check
:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/04_Binary_decorator:@binary`
for further details about prefixes, streams and argument substitution.

.. code-block:: python
    :name: mpi_task_python
    :caption: MPI task example invoking a binary

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi
    from pycompss.api.parameter import FILE_IN, FILE_OUT

    @mpi(binary="simulation.bin", runner="mpirun", processes=4)
    @task(parameters=FILE_IN, results=FILE_OUT)
    def run_simulation(parameters, results):
        pass

By default, a non-zero exit value of the binary is considered a task failure.
Alternatively, the exit value can be retrieved as the task result by disabling
``fail_by_exit_value`` and declaring an ``int`` return
(:numref:`mpi_task_exit_value`).

.. code-block:: python
    :name: mpi_task_exit_value
    :caption: MPI task example retrieving the binary exit value

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi
    from pycompss.api.api import compss_wait_on

    @mpi(binary="simulation.bin", runner="mpirun", processes=4,
         fail_by_exit_value=False)
    @task(returns=int)
    def run_simulation(parameters, results):
        pass

    def main():
        exit_value = run_simulation("params.cfg", "results.dat")
        exit_value = compss_wait_on(exit_value)
        if exit_value != 0:
            print("The simulation failed with exit value " + str(exit_value))

Running Python code with ``mpi4py``
-----------------------------------

The *@mpi* decorator can also be used to execute MPI Python code written with the
`mpi4py <https://mpi4py.readthedocs.io>`_ Python bindings. To indicate it,
developers only need to remove the ``binary`` property and include the MPI
code inside the function body, as shown in :numref:`mpi_for_python`.

The runtime launches one MPI process per value of the ``processes`` property,
and each process executes the function body with its own rank inside
``MPI.COMM_WORLD``. The value returned by each process is gathered, so the
task result is a list containing one element per MPI process
(:numref:`mpi_for_python`).

.. code-block:: python
    :name: mpi_for_python
    :caption: Python MPI task example with mpi4py.

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi
    from pycompss.api.api import compss_wait_on

    @mpi(runner="mpirun", processes=4)
    @task(returns=list)
    def partial_sums(values):
        from mpi4py import MPI

        rank = MPI.COMM_WORLD.rank
        size = MPI.COMM_WORLD.size

        # Each process computes the sum of its chunk of the collection
        chunk_size = len(values) // size
        chunk = values[rank * chunk_size:(rank + 1) * chunk_size]
        return sum(chunk)

    def main():
        values = list(range(100))
        partials = partial_sums(values)
        partials = compss_wait_on(partials)
        total = sum(partials)  # 0 + 1 + ... + 99

MPI + OpenMP hybrid tasks
-------------------------

MPI tasks can be combined with OpenMP threading to build hybrid tasks.
Declare the number of MPI processes with the ``processes`` property and the
number of OpenMP threads per MPI process with ``computing_units`` in the
*@constraint* decorator; the runtime sets ``OMP_NUM_THREADS`` accordingly
inside each process (:numref:`mpi_openmp_task`).

.. code-block:: python
    :name: mpi_openmp_task
    :caption: Hybrid MPI + OpenMP task example

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi
    from pycompss.api.constraint import constraint

    @constraint(computing_units=2)
    @mpi(runner="mpirun", processes=2)
    @task(returns=list)
    def hybrid_task():
        from mpi4py import MPI
        import os

        rank = MPI.COMM_WORLD.rank
        num_threads = int(os.environ["OMP_NUM_THREADS"])  # 2 in this example
        return rank * num_threads

Running MPI tasks on multiple nodes
-----------------------------------

MPI processes are automatically distributed among the reserved nodes. The
``processes`` property defines the total number of MPI processes of the task,
and the optional ``processes_per_node`` property defines the maximum number
of co-allocated processes per node. Consequently, the number of nodes
reserved for the task is ``processes / processes_per_node`` (``processes``
must be a multiple of ``processes_per_node``).

:numref:`processes_per_node_example` defines a task with 16 MPI processes
that will be placed in groups of 8 processes per node, so the runtime will
reserve 2 nodes for its execution.

.. code-block:: python
    :name: processes_per_node_example
    :caption: MPI task example using 2 nodes

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi

    @mpi(runner="mpirun", processes=16, processes_per_node=8)
    @task(returns=list)
    def get_ranks():
        from mpi4py import MPI
        return MPI.COMM_WORLD.rank

The number of processes can also be defined dynamically through environment
variables and scaled proportionally to the resources reserved for the task.
When ``scale_by_cu`` is enabled, the number of processes is multiplied by
the ``computing_units`` value of the *@constraint* decorator, which allows
adapting the parallelism degree to each execution environment without
changing the code (:numref:`mpi_scale_by_cu`).

.. code-block:: python
    :name: mpi_scale_by_cu
    :caption: MPI task example with dynamic number of processes

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi
    from pycompss.api.constraint import constraint

    @constraint(computing_units="$CUS")
    @mpi(runner="mpirun", processes=1, scale_by_cu=True)
    @task(returns=list)
    def get_ranks():
        from mpi4py import MPI
        return MPI.COMM_WORLD.rank

    def main():
        # With CUS=4 the task launches 4 MPI processes
        # (processes * computing_units = 1 * 4)
        ranks = compss_wait_on(get_ranks())

.. NOTE::

    *@mpi* and *@multinode* divide the work of running multi-node tasks as
    follows:

    * *@mpi* **reserves** the nodes (derived from ``processes`` and
      ``processes_per_node``) **and launches** the MPI processes through the
      runner.
    * *@multinode* only **reserves** the nodes for a task that manages its
      own processes (e.g. launching them through ``srun`` or a cluster
      manager)
      (:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/09_Multinode_decorator:@multinode`).

    Do **not** combine both decorators on the same task.

Distributing collections with data layouts
------------------------------------------

The *@mpi* decorator can be combined with collections to process a list of
parameters in the same MPI execution. By default, all the elements of the
collection are deserialized in **all** the MPI processes. However, a common
pattern in MPI is that each MPI process performs the computation on a subset
of the data (data layout), so sending the whole collection to every process
is wasteful.

.. NOTE::

    Data layouts are only supported by Python MPI tasks (``mpi4py``).

To indicate the subset used by each MPI process, developers can define a
data layout for the collection parameter through the
``<param_name>_layout`` property inside the MPI task declaration. The layout
is defined by:

* ``block_count``: number of blocks in which the collection is divided
  (typically, the number of MPI processes).
* ``block_length``: number of consecutive elements of each block.
* ``stride``: offset between the starting positions of two consecutive
  blocks. The *i*-th block contains the elements from position
  ``i * stride`` to ``i * stride + block_length - 1``. Note that
  ``stride = block_length`` produces disjoint blocks, while smaller values
  produce overlapping blocks.

Only ``block_count`` is mandatory; the other two keys are optional.
However, ``block_length`` or ``stride`` can not be used without
``block_count``.

:numref:`mpi_data_layout_python` shows a task that receives a collection
whose elements are distributed among the 4 MPI processes in blocks of 2
elements with an offset of 1 position between blocks. Consequently, each
process only receives 2 elements of the collection instead of the whole
collection.

.. code-block:: python
    :name: mpi_data_layout_python
    :caption: MPI task example with collections and data layout

    from pycompss.api.task import task
    from pycompss.api.mpi import mpi
    from pycompss.api.parameter import COLLECTION_IN

    @mpi(runner="mpirun", processes=4,
         data_layout={"block_count": 4, "block_length": 2, "stride": 1})
    @task(data=COLLECTION_IN, returns=list)
    def process_blocks(data):
        from mpi4py import MPI

        rank = MPI.COMM_WORLD.rank
        # Each process receives its block of 2 elements
        return data[0] + data[1] + rank


Configuring the MPI runner
--------------------------

The ``runner`` property defines the MPI launcher command (e.g. ``mpirun``,
``mpiexec`` or ``srun``). Since the arguments accepted by the launcher differ
depending on the MPI implementation, users can define the
``COMPSS_MPIRUN_TYPE`` environment variable to ensure that the correct
arguments are passed to the runner. The current supported values are
``impi`` for Intel MPI and ``ompi`` for OpenMPI. Other MPI implementations
can be supported by adding their corresponding properties file in the folder
``$COMPSS_HOME/Runtime/configuration/mpi``.

Additional arguments for the launcher can be defined with the ``flags``
property. For instance, ``flags="--map-by node"`` appends that option to the
``mpirun`` command.


Checkpointing MPI tasks
-----------------------

A long MPI task can be checkpointed, so that if it crashes it resumes from the
last saved point instead of starting the simulation again. It applies to tasks
that invoke a **binary**; mpi4py tasks (``@mpi`` without ``binary``) are not
checkpointed, and the ``checkpoint`` property is ignored for them.

Choose the backend with the ``checkpoint`` property:

* ``checkpoint=True`` uses **MANA**: transparent, no changes in the MPI binary.
* ``checkpoint=False`` (default) uses **SCR**: cheaper, but you have to
  instrument the application with the SCR API.

.. code-block:: python
    :name: mpi_checkpoint_example
    :caption: MPI task checkpointed with MANA

    from pycompss.api.mpi import mpi

    @mpi(binary="simulation.bin", runner="mpirun", processes=64, checkpoint=True)
    @task()
    def simulation():
        pass

Checkpointing only happens if the application is launched with
``--checkpointMPI`` and ``--ckptMPI_dir``, so the same code can be run with and
without it:

.. code-block:: console

    $ runcompss --checkpointMPI --ckptMPI_dir=/gpfs/scratch/ckpt \
                --ckptMPI_interval=600 my_application.py

.. NOTE::

    Writing ``interval=`` in the decorator turns ``checkpoint`` on, so the task
    uses MANA, unless ``checkpoint=False`` is also given: then the task keeps
    SCR and is checkpointed with that interval.

See :ref:`Sections/04_Ecosystem/06_Checkpointing:MPI task checkpointing` for the
step-by-step instructions of each backend.


Summary
-------

Next table summarizes the parameters of this decorator. Please note that ``working_dir`` and ``args`` are the only decorator properties that can contain task parameters
defined in curly braces.

+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| Parameter               | Description                                                                                                                             |
+=========================+=========================================================================================================================================+
| **binary**              | String defining the full path of the binary that must be executed. Empty indicates python MPI code.                                     |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **working_dir**         | Full path of the binary working directory inside the COMPSs Worker.                                                                     |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **runner**              | (Mandatory) String defining the MPI runner command.                                                                                     |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **processes**           | Integer defining the number of MPI processes spawned by the task. (Default 1)                                                           |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **processes_per_node**  | Integer defining the number of co-allocated MPI processes per node. The ``processes`` value should be multiple of this value.           |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **scale_by_cu**         | If ``True``, the number of MPI processes is scaled proportionally to the ``computing_units`` reserved for the task. (Default ``False``) |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **args**                | Args string to be added to end of the execution command of the binary. It can contain python task parameters defined in curly braces.   |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **flags**               | String with additional arguments for the MPI runner command (e.g. ``"--map-by node"``).                                                 |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **fail_by_exit_value**  | If set to 'False', and ``returns`` value of the 'task' definition is 'int', exit code of the MPI command is returned. (Default True)    |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **<param_name>_layout** | Data layout of the ``<param_name>`` collection parameter. Defines ``block_count``, ``block_length`` and ``stride``. Only for mpi4py.    |
+--------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **checkpoint**          | Boolean selecting the MPI checkpointing backend: ``True`` uses MANA (transparent), ``False`` (default) uses SCR (requires instrumenting |
|                         | the application). Only effective with ``--checkpointMPI`` and on binary tasks.                                                          |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **interval**            | Integer defining the checkpoint interval in seconds for this task. Overrides ``--ckptMPI_interval``. Setting it implies                 |
|                         | ``checkpoint=True`` (MANA), unless ``checkpoint=False`` is given.                                                                       |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **ckpt_iter**           | Integer defining an additional checkpoint every n iterations. Only used by the SCR backend. (Default 0, disabled)                       |
+-------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
