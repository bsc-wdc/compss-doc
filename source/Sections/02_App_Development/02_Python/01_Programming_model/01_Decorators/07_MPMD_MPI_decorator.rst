@mpmd_mpi
=========

The *@mpmd_mpi* decorator can be used to define Multiple Program Multiple Data
(MPMD) MPI tasks. Contrary to the classic Single Program Multiple Data (SPMD)
model of the *@mpi* decorator, where every process runs the same program, an
MPMD task launches **several different programs** within a single MPI
execution.

All the programs of an MPMD task are started by the same MPI runner command
and share the same ``MPI_COMM_WORLD`` communicator, so they can exchange
messages and coordinate with each other. Typical use cases are coupled
simulations (e.g. an ocean model interacting with an atmosphere model) or
pipelines of tools that produce and consume data within the same MPI job.

.. TIP::

    Use *@mpmd_mpi* when the programs must be part of the same MPI
    communicator. If the programs are independent, simply define one
    *@mpi* task per program
    (:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/06_MPI_decorator:@mpi`)
    so that the runtime can schedule them separately.

Definition
----------

:numref:`mpmd_mpi_task` defines a coupled simulation task where two MPI
binaries run within the same MPI execution:

.. code-block:: python
    :name: mpmd_mpi_task
    :caption: MPMD MPI task example

    from pycompss.api.mpmd_mpi import mpmd_mpi
    from pycompss.api.task import task

    @mpmd_mpi(runner="mpirun",
              programs=[
                   dict(binary="ocean_model.bin", processes=2),
                   dict(binary="atmosphere_model.bin", processes=2)
              ])
    @task()
    def coupled_simulation():
        pass

The ``programs`` property receives a list of dictionaries, one per program,
where each program is described by:

* ``binary`` (mandatory): full path of the executable to run.
* ``processes``: number of MPI processes of the program. (Default: 1)
* ``args``: arguments of the program (see next section).

The previous definition implies that the MPI command will be run by
``mpirun``, and will execute 2 processes for ``ocean_model.bin`` and 2
processes for ``atmosphere_model.bin``: 4 MPI processes in total. The number
of nodes reserved for the task is derived from the total number of processes
and the ``processes_per_node`` property, as in the *@mpi* decorator.

Passing parameters to the programs
----------------------------------

Each program can define an ``args`` string with its invocation arguments.
Every parameter name *called* between double curly braces in the ``args``
string is replaced by the real value of the task parameter with that name
(:numref:`mpmd_mpi_task_args`). In the following snippet, the parameters
``config_file`` and ``input_file`` are passed to their corresponding programs:

.. code-block:: python
    :name: mpmd_mpi_task_args
    :caption: MPMD MPI task example passing task parameters to the programs

    from pycompss.api.mpmd_mpi import mpmd_mpi
    from pycompss.api.task import task
    from pycompss.api.api import compss_barrier

    @mpmd_mpi(runner="mpirun",
              programs=[
                   dict(binary="preprocessor.bin", processes=2,
                        args="--config {{config_file}}"),
                   dict(binary="solver.bin", processes=4,
                        args="--input {{input_file}}")
              ])
    @task(config_file=FILE_IN, input_file=FILE_IN)
    def solve(config_file, input_file):
        pass

    def main():
        solve("configuration.cfg", "problem_input.dat")
        compss_barrier()

This mechanism is compatible with all the parameter types of the *@task*
decorator. Moreover, the standard output of all the MPMD programs can be
forwarded to a ``FILE_OUT_STDOUT`` parameter, as shown in :numref:`mpmd_mpi_task_file_args`:
one ``grep`` per input file is launched inside the same MPI execution, and
both write into the same result file.

.. code-block:: python
    :name: mpmd_mpi_task_file_args
    :caption: MPMD MPI task example capturing the programs output

    from pycompss.api.mpmd_mpi import mpmd_mpi
    from pycompss.api.task import task
    from pycompss.api.parameter import *
    from pycompss.api.api import compss_barrier

    @mpmd_mpi(runner="mpirun",
              programs=[
                   dict(binary="grep", args="{{keyword}} {{in_file_1}}"),
                   dict(binary="grep", args="{{keyword}} {{in_file_2}}"),
              ])
    @task(in_file_1=FILE_IN, in_file_2=FILE_IN,
          result={Type: FILE_OUT_STDOUT})
    def grep_multiple(keyword, in_file_1, in_file_2, result):
        pass

    def main():
        kw = "error"
        file_1 = "/logs/1.txt"
        file_2 = "/logs/2.txt"
        grep_multiple(kw, file_1, file_2, "errors.txt")
        compss_barrier()

As with *@mpi* binary tasks, a non-zero exit value of the MPMD execution is
considered a task failure by default. Setting ``fail_by_exit_value`` to
'False' together with an ``int`` return in the *@task* decorator returns the
exit code of the MPI command as the task result.

Other parameters
----------------

Other parameters of the *@mpmd_mpi* decorator such as ``working_dir``,
``processes_per_node`` or ``fail_by_exit_value`` have the same behavior as in
the *@mpi* decorator
(:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/06_MPI_decorator:@mpi`).

*@mpmd_mpi* tasks can also be checkpointed with MANA or SCR, through the
``checkpoint``, ``interval`` and ``ckpt_iter`` parameters, as described in
:ref:`Sections/04_Ecosystem/06_Checkpointing:Checkpointing @mpmd_mpi tasks`.


Summary
-------

Next table summarizes the parameters of this decorator. Please note that ``working_dir`` and ``args`` are the only decorator properties that can contain task parameters
defined in curly braces.

+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| Parameter              | Description                                                                                                                             |
+========================+=========================================================================================================================================+
| **runner**             | (Mandatory) String defining the MPMD MPI runner command.                                                                                |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **working_dir**        | Defines mpi job's working directory.                                                                                                    |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **processes_per_node** | Integer defining the number of co-allocated MPI processes per node. The ``processes`` value should be multiple of this value.           |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **fail_by_exit_value** | If set to 'False', and ``returns`` value of the 'task' definition is 'int', exit code of the MPI command will be returned.              |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **programs**           | List of single MPI program dictionaries where program specific parameters (``binary``, ``processes``, ``args``) are defined.            |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **checkpoint**         | ``True`` to checkpoint the task with MANA, ``False`` (default) to use SCR. Only with ``--checkpointMPI``.                               |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **interval**           | Checkpoint interval in seconds for this task. Overrides ``--ckptMPI_interval``. Selects MANA unless ``checkpoint=False``.               |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
| **ckpt_iter**          | Take an additional checkpoint every ``n`` iterations (SCR only). Default: ``0`` (disabled).                                             |
+------------------------+-----------------------------------------------------------------------------------------------------------------------------------------+
