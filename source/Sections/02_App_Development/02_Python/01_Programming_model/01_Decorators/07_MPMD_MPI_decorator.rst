.. spelling:word-list::

   coupler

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


Real example: AWICM3 coupled climate simulation
-----------------------------------------------

:numref:`mpmd_mpi_task_esm` shows a realistic use case of *@mpmd_mpi*: the
AWICM3 coupled climate model of the EU `eFlows4HPC
<https://www.eflows4hpc.eu/>`_ project (simplified from its
`esm_simulation.py <https://github.com/eflows4hpc/workflow-registry/blob/main/Pillar_II/esm/awicm3/src/esm_simulation.py>`_).
An ensemble simulation runs several climate members in parallel; each member
is split into sequential time chunks, and each chunk launches an MPMD task
with the FESOM ocean model, the coupling executable and a runoff-mapping
tool within a single ``srun`` MPI execution. After each chunk, a checkpoint
task decides whether the member has diverged; in that case, the whole member
is aborted and its generated data cleaned up.

.. code-block:: python
    :name: mpmd_mpi_task_esm
    :caption: AWICM3 coupled climate simulation tasks (simplified from the eFlows4HPC workflow)

    import os
    import shutil

    from pycompss.api.exceptions import COMPSsException
    from pycompss.api.mpmd_mpi import mpmd_mpi
    from pycompss.api.on_failure import on_failure
    from pycompss.api.parameter import FILE_OUT
    from pycompss.api.parameter import IN
    from pycompss.api.parameter import INOUT
    from pycompss.api.parameter import Prefix
    from pycompss.api.parameter import StdIOStream
    from pycompss.api.parameter import STDOUT
    from pycompss.api.parameter import Type
    from pycompss.api.task import task


    @on_failure(management='IGNORE')
    @mpmd_mpi(runner="srun", working_dir="{{working_dir_exe}}",
              fail_by_exit_value=True,
              programs=[
                  dict(binary="./fesom.x", processes=144, args=""),
                  dict(binary="./master.exe", processes=128,
                       args="-v ecmwf -e awi3"),
                  dict(binary="./rnfmap.exe", processes=1, args="")
              ])
    @task(log_file={Type: FILE_OUT, StdIOStream: STDOUT},
          working_dir_exe={Type: INOUT, Prefix: "#"},
          to_continue={Type: IN, Prefix: "#"},
          returns=int)
    def esm_coupled_simulation(log_file, working_dir_exe, to_continue):
        return None


    @on_failure(management='IGNORE')
    @task(returns=bool)
    def esm_member_checkpoint(sdate, res):
        # Retrieve the status of the member produced by the analysis that
        # runs in parallel with the simulation. Raising a COMPSsException
        # aborts the member through its task group.
        to_continue = get_member_status(sdate)
        if not to_continue:
            raise COMPSsException("Member diverged - Aborting member " + sdate)
        return to_continue


    @on_failure(management='IGNORE')
    @task(returns=bool)
    def esm_member_disposal(top_working_dir, sdate):
        # Clean the data generated by the aborted member
        shutil.rmtree(os.path.join(top_working_dir, sdate))
        return True

:numref:`mpmd_mpi_task_esm_main` shows the main program, which creates one
task group per ensemble member and synchronizes them at the end.

.. code-block:: python
    :name: mpmd_mpi_task_esm_main
    :caption: AWICM3 coupled climate simulation main program

    from pycompss.api.api import TaskGroup
    from pycompss.api.api import compss_barrier_group
    from pycompss.api.api import compss_cancel_group

    def main():
        # Ensemble members to simulate and number of chunks of each member
        sdates_list = ["1950-01-01", "1960-01-01", "1970-01-01"]
        n_sims = 10
        top_working_dir = "/home/user/awicm3-runs"

        for sdate in sdates_list:
            # Create a task group for each ensemble member and launch all
            # of them in parallel
            with TaskGroup("member_" + sdate, False):
                working_dir_exe = top_working_dir + "/" + sdate
                to_continue = True
                for sim in range(1, n_sims + 1):
                    # Each chunk writes its own log file
                    log = working_dir_exe + "/chunk_" + str(sim) + ".out"
                    res = esm_coupled_simulation(log, working_dir_exe,
                                                 to_continue)
                    # Check the state of the member: passing the result of
                    # a chunk to the next one creates an implicit
                    # dependence that chains the chunks in order
                    if sim > 1:
                        to_continue = esm_member_checkpoint(sdate, res)
                    else:
                        to_continue = res

        for sdate in sdates_list:
            try:
                compss_barrier_group("member_" + sdate)
            except COMPSsException:
                # A task of the member has failed or raised an exception:
                # cancel its remaining tasks and clean its generated data
                print("ABORTING MEMBER " + sdate)
                compss_cancel_group("member_" + sdate)
                esm_member_disposal(top_working_dir, sdate)


    if __name__ == "__main__":
        main()

The main features of this example are:

* The three programs (273 MPI processes in total) are launched by a single
  ``srun`` command and share the same ``MPI_COMM_WORLD``, so the ocean
  model (``fesom.x``), the coupler (``master.exe``) and the runoff-mapping
  tool (``rnfmap.exe``) can exchange coupling fields directly.
* ``working_dir="{{working_dir_exe}}"`` runs every chunk of a member in the
  same working directory thanks to the parameter substitution of
  ``working_dir``. Moreover, since ``working_dir_exe`` is declared
  ``INOUT``, it also creates a data dependence between the chunks.
* ``working_dir_exe`` and ``to_continue`` are declared with ``Prefix: "#"``,
  which excludes them from the program invocation: contrary to plain
  parameters of *@binary* and *@mpi* tasks, which are appended to the
  command, they are only used for the parameter substitution and for
  creating data dependencies.
* The standard output of all the programs of a chunk is appended to its own
  ``log_file``; the explicit ``{Type: FILE_OUT, StdIOStream: STDOUT}`` form
  is equivalent to the ``FILE_OUT_STDOUT`` alias used in
  :numref:`mpmd_mpi_task_file_args`.
* Since ``fail_by_exit_value`` is ``True``, a non-zero exit value of the
  ``srun`` execution marks the chunk as failed. The
  ``@on_failure(management='IGNORE')`` decorator allows the application to
  continue instead of aborting, and the failure is handled when the member
  is synchronized in :numref:`mpmd_mpi_task_esm_main`.
* Each ensemble member is a non-blocking ``TaskGroup``, so all the members
  are launched in parallel while their chunks are chained in order by the
  implicit dependence on the previous result. ``compss_barrier_group``
  raises a ``COMPSsException`` if a task of the member has failed or has
  raised it (e.g. the checkpoint task detecting a diverged member through
  ``get_member_status``, which abstracts the retrieval of the analysis
  results of the original workflow). The main program reacts by canceling
  the remaining tasks of the member with ``compss_cancel_group`` and
  cleaning up its data. See
  :ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/18_Failures_and_exceptions:@on_failure`
  for further details about failures and task groups.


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
