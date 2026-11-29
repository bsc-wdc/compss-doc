|:round_pushpin:| Checkpointing
###############################

COMPSs offers checkpointing at two levels, which can be used separately or
together:

* :ref:`Sections/04_Ecosystem/06_Checkpointing:Task-level checkpointing` saves
  the progress of the **workflow**: which tasks already finished and what they
  produced. A new execution of the application does not repeat them.

* :ref:`Sections/04_Ecosystem/06_Checkpointing:MPI task checkpointing` saves the
  progress **inside a single MPI task**, so a long simulation that crashes
  halfway resumes from where it was instead of starting again.


****************************
Task-level checkpointing
****************************

COMPSs and PyCOMPSs allow for task-level checkpointing. This feature allows the user to combine different checkpointing mechanisms to save the progress of an application execution (i.e., completed tasks and their output values) to recover it in the case of a failure. This section provides information on how to use the checkpointing recovery system.

Application developers can request the COMPSs runtime to checkpoint the application progress with the snapshot method of the API. When this method is invoked, the final version of each data value produced by any **PREVIOUSLY INVOKED** task will be checkpointed. Upcoming executions will be able to resume the execution from that point with no additional development effort.


.. code-block:: java

    import es.bsc.compss.api.COMPSs;

    COMPSs.snapshot();

.. code-block:: python

    from pycompss.api.api import compss_snapshot

    compss_snapshot()


In addition, the COMPSs runtime system provides three mechanisms to perform an automatic checkpointing of the application:
* Periodic checkpointing: periodically saves the application progress in configurable intervals of ``n`` hours, minutes, or seconds.
* Finished tasks: triggers the checkpointing of the application progress upon the completion on ``n`` non-checkpointed tasks.
* Tasks groups: this mechanism allows the definition of custom policies to checkpoint the application progress. A customizable policy assigns each task to a checkpointing group at task instantiation time. When all the tasks within the group have been instantiated -- the policy closes the group --, the checkpoint manager determines the final version of each data produced by the tasks within the group. As tasks producing these values complete their computation, checkpoint manager requests a copy to checkpoint that value.

To develop checkpointing policies, checkpointing policy developer need to create a Java class extending the CheckpointManagerImpl class (``es.bsc.compss.checkpoint.CheckpointManagerImpl``) and implement the ``assignTaskToGroup`` method. The ``assignTaskToGroup`` method is invoked every time that the runtime instantiates a class and its purpose is to assign a task group to that task. To that end the policy can use any information related to the task; e.g., id of the task, method to execute, accessed data versions on its parameters, etc. Once the group is determined, the policy has to invoke the ``addTaskToGroup`` method to let the checkpoint manager to which group the task belongs. In addition, if the policy determines that all the tasks within the group have been instantiated, it needs to close the group using the ``closeGroup`` method.

The following snippet shows an example of a checkpoint policy implementation creating groups of N tasks subsequently instantiated.

Checkpoint policy implementation
::

    public class CheckpointPolicyInstantiatedGroup extends CheckpointManagerImpl {

        private int currentGroup = 0;
        private int groupSize = 3;
        public CheckpointPolicyInstantiatedGroup(HashMap<String, String> config, AccessProcessor ap) {
            super(config, 0, 0, ap);
            this.groupsize = config.get("instantiated.group");
        }

        @Override
        protected void assignTaskToGroup(Task t) {
            // Assign the task to the decided group
            CheckpointGroupImpl group = this.addTaskToGroup(t, String.valueOf(countingGroup));
            // If the group reaches its size of closure it closes (in this case is 1)
            if (group.getSize() == groupSize) {
                this.closeGroup(String.valueOf(countingGroup));
                countingGroup += 1;
            }
        }

    }



COMPSs release contains three predefined policies, each leveraging on only one of these mechanisms:

.. table:: Checkpointing
    :name: checkpointing description

    +-----------------------------------+------------------------------------------------------------------------------------+-------------------------+------------------------------------------+
    | **Policy name**                   | **Class name**                                                                     | **Params**              | **Description**                          |
    +===================================+====================================================================================+=========================+==========================================+
    | Periodic Time (PT)                | es.bsc.compss.checkpoint.policies.CheckpointPolicyPeriodicTime                     | period.time             | Checkpoints every n time                 |
    +-----------------------------------+------------------------------------------------------------------------------------+-------------------------+------------------------------------------+
    | Finished Tasks (FT)               | es.bsc.compss.checkpoint.policies.CheckpointPolicyFinishedTasks                    | finished.tasks          | Checkpoints every n finished tasks       |
    +-----------------------------------+------------------------------------------------------------------------------------+-------------------------+------------------------------------------+
    | Instantiated Tasks Group (ITG)    | es.bsc.compss.checkpoint.policies.CheckpointPolicyInstantiatedGroup                | instantiated.group      | Groups each n consecutively instantiated |
    |                                   |                                                                                    |                         | tasks and checkpoints the outputs of a   |
    |                                   |                                                                                    |                         | group as its tasks finish                |
    +-----------------------------------+------------------------------------------------------------------------------------+-------------------------+------------------------------------------+

In order to use checkpointing it is needed to specify three flags in the ``enqueue_compss`` and ``runcompss``. These are:

* ``--checkpoint``: This parameter lets you choose the checkpointing policy, and assign one of the class names.

* ``--checkpoint_params``: This parameter lets you choose the checkpointing span. Parameters are passed using the format ``paramName:value``, and multiple parameters can be combined with commas: ``param1:value1,param2:value2``,  depending on the policy the user has to choose the corresponding param from the table (in case of ``period.time``, specify a value followed by a single time unit: ``s`` (seconds), ``m`` (minutes), or ``h`` (hours)).

* ``--checkpoint_folder``: This parameter defines the folder where the checkpoints will be saved.

As an additional feature the user can avoid checkpointing a specific task, that may have a big overhead on the filesystem by passing the list of signature names in the ``checkpoint_params`` flag using the following parameter ``avoid.checkpoint``

An example of usage would be the following:

::

    --checkpoint_params=period.time:30s,avoid.checkpoint:[checkpoint_file_test.increment] \
    --checkpoint=es.bsc.compss.checkpoint.policies.CheckpointPolicyPeriodicTime \
    --checkpoint_folder=/tmp/checkpointing/ \



************************
MPI task checkpointing
************************

Task-level checkpointing saves a task once it has completed. That is not enough
when a workflow contains a single, very long MPI simulation: if it crashes after
running for hours, all of its progress is lost.

MPI task checkpointing solves that case. The MPI application saves its state
periodically while it runs, so that if the task fails, COMPSs relaunches it and
it resumes from the last saved point instead of starting over.


Which backend should I use?
===========================

COMPSs supports two checkpointing backends. Pick one depending on whether you
can modify the MPI application:

.. table:: MPI task checkpointing backends
    :name: mpi_checkpointing_backends

    +----------------------------+-------------------------------------+-------------------------------------+
    |                            | **MANA**                            | **SCR**                             |
    +============================+=====================================+=====================================+
    | Changes in your code       | None                                | You must instrument the application |
    +----------------------------+-------------------------------------+-------------------------------------+
    | Recompilation              | Not needed                          | Needed (link against ``libscr``)    |
    +----------------------------+-------------------------------------+-------------------------------------+
    | What is saved              | The whole memory of every process   | Only the data you choose to save    |
    +----------------------------+-------------------------------------+-------------------------------------+
    | Cost of a checkpoint       | High                                | Low                                 |
    +----------------------------+-------------------------------------+-------------------------------------+
    | Selected with              | ``checkpoint=True``                 | ``checkpoint=False`` (default)      |
    +----------------------------+-------------------------------------+-------------------------------------+

Use **MANA** if you cannot touch the MPI binary (third-party code, no sources).
Use **SCR** otherwise: saving only the relevant data is much cheaper, so you can
checkpoint more often.

.. NOTE::

    MPI task checkpointing is available in **PyCOMPSs** only. The Java ``@MPI``
    annotation does not support it.

.. IMPORTANT::

    Checkpointing applies to ``@mpi`` tasks that invoke a **binary**, that is,
    those declaring the ``binary`` property, and to ``@mpmd_mpi`` tasks (see
    `Checkpointing @mpmd_mpi tasks`_). Tasks written with mpi4py (``@mpi``
    without ``binary``) are executed by a different mechanism and are **not**
    checkpointed: the ``checkpoint`` property is accepted but ignored for them,
    and the task runs normally without saving any state.


Checkpointing with MANA
=======================

`MANA <https://github.com/mpickpt/mana>`_ is an implementation of transparent
checkpointing for MPI, built as a plugin on top of DMTCP. It saves and restores
the processes themselves, so the application does not take part in the
checkpoint at all.

**Step 1.** Make sure MANA is available on the compute nodes. COMPSs looks for
the ``mana_launch`` command in ``$MANA_HOME/bin``, ``$MANA_BIN``, ``$PATH``
and ``~/mana/bin``, in that order. If MANA lives somewhere else:

.. code-block:: console

    $ export MANA_HOME=/path/to/mana

**Step 2.** Add ``checkpoint=True`` to the ``@mpi`` decorator of the task:

.. code-block:: python
    :name: mana_task
    :caption: MPI task checkpointed with MANA

    from pycompss.api.mpi import mpi
    from pycompss.api.task import task

    @mpi(binary="simulation.bin", runner="mpirun", processes=64, checkpoint=True)
    @task()
    def simulation():
        pass

**Step 3.** Launch the application with checkpointing enabled, indicating where
the checkpoints must be stored and how often they must be taken:

.. code-block:: console

    $ runcompss --checkpointMPI \
                --ckptMPI_dir=/gpfs/scratch/my_project/ckpt \
                --ckptMPI_interval=600 \
                my_application.py

That is all. The binary is used as it is: no source changes, no recompilation.
Every 600 seconds MANA saves the state of the task, and if the task fails COMPSs
relaunches it from the last saved state.


Checkpointing with SCR
======================

`SCR <https://scr.readthedocs.io/en/latest/>`_ (Scalable Checkpoint/Restart) is
a library the application links against. With SCR, *you* decide what is saved
and when, so the application must be instrumented before it can be
checkpointed.

**Step 1. Instrument your application.** Use the SCR API to load a previous
checkpoint at start-up and to write new ones during the computation. These are
the calls involved; they come in two symmetric sequences, one to restore a
checkpoint and one to write it:

+----------------------------+------------------------------------------------------+
| Call                       | Purpose                                              |
+============================+======================================================+
| ``SCR_Init()``             | Start SCR, after ``MPI_Init()``.                     |
+----------------------------+------------------------------------------------------+
| ``SCR_Have_restart()``     | Is there a checkpoint to resume from?                |
+----------------------------+------------------------------------------------------+
| ``SCR_Start_restart()``    | Begin reading it.                                    |
+----------------------------+------------------------------------------------------+
| ``SCR_Route_file()``       | Translate your file name into the path to read from. |
+----------------------------+------------------------------------------------------+
| ``SCR_Complete_restart()`` | Done reading; tell SCR whether it worked.            |
+----------------------------+------------------------------------------------------+
| ``SCR_Need_checkpoint()``  | Is it time to save?                                  |
+----------------------------+------------------------------------------------------+
| ``SCR_Start_output()``     | Begin writing a checkpoint.                          |
+----------------------------+------------------------------------------------------+
| ``SCR_Route_file()``       | Translate your file name into the path to write to.  |
+----------------------------+------------------------------------------------------+
| ``SCR_Complete_output()``  | Done writing; tell SCR whether it worked.            |
+----------------------------+------------------------------------------------------+
| ``SCR_Finalize()``         | Stop SCR, before ``MPI_Finalize()``.                 |
+----------------------------+------------------------------------------------------+

The full reference is in the `SCR API documentation
<https://scr.readthedocs.io/en/latest/users/api.html>`_, and SCR's own
`integration guide <https://scr.readthedocs.io/en/latest/users/integration.html>`_
covers more elaborate cases than the one below.

Putting the two sequences together:

.. code-block:: c
    :name: scr_instrumentation
    :caption: Adding SCR to an MPI application

    #include <mpi.h>
    #include <scr.h>

    int main(int argc, char *argv[]) {
        MPI_Init(&argc, &argv);
        SCR_Init();

        int step = 0;

        /* Resume from a previous checkpoint, if there is one */
        int have_restart;
        SCR_Have_restart(&have_restart, NULL);
        if (have_restart) {
            SCR_Start_restart(NULL);
            char file[SCR_MAX_FILENAME], scr_file[SCR_MAX_FILENAME];
            build_checkpoint_name(file, rank);   /* a path under SCR_PREFIX */
            SCR_Route_file(file, scr_file);      /* path to read from */
            int ok = read_checkpoint(scr_file, &step);
            SCR_Complete_restart(ok);
        }

        for (; step < num_steps; step++) {
            compute_one_step();

            /* Let SCR decide when it is time to save */
            int need_checkpoint;
            SCR_Need_checkpoint(&need_checkpoint);
            if (need_checkpoint) {
                SCR_Start_output(NULL, SCR_FLAG_CHECKPOINT);
                char file[SCR_MAX_FILENAME], scr_file[SCR_MAX_FILENAME];
                build_checkpoint_name(file, rank);
                SCR_Route_file(file, scr_file);  /* path to write to */
                int ok = write_checkpoint(scr_file, step);
                SCR_Complete_output(ok);
            }
        }

        SCR_Finalize();
        MPI_Finalize();
        return 0;
    }

.. IMPORTANT::

    Ask SCR when to checkpoint with ``SCR_Need_checkpoint()`` and follow its
    answer. That is the call that applies the frequency you request with
    ``--ckptMPI_interval`` and ``ckpt_iter``. If your application decides on its
    own when to save, those options have no effect.

.. IMPORTANT::

    The name you give to ``SCR_Route_file()`` must be a path **inside**
    ``SCR_PREFIX``, which COMPSs sets from ``--ckptMPI_dir``. Read it with
    ``getenv("SCR_PREFIX")`` and build the file name under it; otherwise SCR
    aborts the run with ``File '...' must be under SCR_PREFIX '...'``.

.. NOTE::

    SCR has many `configuration options
    <https://scr.readthedocs.io/en/latest/users/config.html>`_ of its own. The
    ones controlling where checkpoints are stored and how often they are taken
    are set by COMPSs for every task, and take precedence over your own values:

    * ``SCR_PREFIX``, from ``--ckptMPI_dir``.
    * ``SCR_CHECKPOINT_SECONDS``, from ``--ckptMPI_interval`` or ``interval``.
    * ``SCR_CHECKPOINT_INTERVAL``, from ``ckpt_iter``.
    * ``SCR_CACHE_BASE`` and ``SCR_CNTL_BASE``: a directory per task, created
      under the value you set or under ``/dev/shm``. When the task ends
      successfully, COMPSs removes them from the node that launched the task.
      On the other nodes of the task they are left to the cleanup of the job,
      such as the epilog of the queue system.
    * ``SCR_CACHE_BYPASS=0``, so that every checkpoint is first written to the
      memory of the nodes and a failure while writing it does not damage the
      previous one.

    COMPSs also sets these defaults, so that every checkpoint is protected with
    XOR redundancy among the nodes of the task (SCR can rebuild the part of a
    lost node from the others) and copied to ``--ckptMPI_dir`` in the
    background, while the application goes on:

    * ``SCR_COPY_TYPE=XOR``
    * ``SCR_FLUSH=1``
    * ``SCR_FLUSH_ASYNC=1``
    * ``SCR_FLUSH_TYPE=PTHREAD``

    If you set any of these four variables in the environment of the workers,
    your value is kept instead.

.. WARNING::

    ``SCR_PREFIX_SIZE=2`` (keep only the last two checkpoints in
    ``--ckptMPI_dir``) is only safe if your application saves each checkpoint
    in its own directory, for instance ``$SCR_PREFIX/ckpt.<step>/``. If every
    checkpoint uses the same file names, as in the complete example below,
    removing an old checkpoint can also remove the files of the newest one.

Then compile it linking against the SCR library:

.. code-block:: console

    $ mpicc simulation.c -o simulation.bin -I<scr_install>/include -L<scr_install>/lib64 -lscr

**Step 2. Make the SCR libraries reachable at run time.** COMPSs does not modify
your library path, so export it before launching the application:

.. code-block:: console

    $ export LD_LIBRARY_PATH=<scr_install>/lib64:$LD_LIBRARY_PATH

.. WARNING::

    Export it **before** starting ``runcompss``, otherwise the workers do not
    see it and the task fails with ``libaxl_mpi.so: cannot open shared object
    file``. Alternatively, put the ``export`` in a script and pass it with
    ``--env_script=<path>``.

**Step 3. Add the task to your PyCOMPSs application.** ``checkpoint=False`` is
the default, so nothing special is needed in the decorator:

.. code-block:: python
    :name: scr_task
    :caption: MPI task checkpointed with SCR

    from pycompss.api.mpi import mpi
    from pycompss.api.task import task

    @mpi(binary="simulation.bin", runner="mpirun", processes=64, checkpoint=False)
    @task()
    def simulation():
        pass

**Step 4. Launch the application** exactly as with MANA:

.. code-block:: console

    $ runcompss --checkpointMPI \
                --ckptMPI_dir=/gpfs/scratch/my_project/ckpt \
                --ckptMPI_interval=600 \
                my_application.py

.. NOTE::

    With MANA and with SCR, the checkpoints in ``--ckptMPI_dir`` are removed
    when the application ends successfully, so the next execution starts from
    the beginning. Use ``--ckptMPI_keep`` to keep them. When the application
    fails they are kept, and launching it again with the same ``--ckptMPI_dir``
    resumes every task from its last checkpoint.


A complete example
==================

This section puts everything together with a small application that can be run
as it is: a toy MPI simulation, checkpointed with SCR and executed as a
PyCOMPSs task.

The simulation keeps a vector distributed across the MPI processes and smooths
it for a number of steps, exchanging borders with its neighbors on every step.
It is deliberately slow so that there is time to interrupt it.

The MPI application
-------------------

.. code-block:: c
    :name: checkpointing_example_c
    :caption: ``simulation.c`` -- toy MPI simulation instrumented with SCR

    #include <mpi.h>
    #include <scr.h>
    #include <stdio.h>
    #include <stdlib.h>
    #include <unistd.h>

    #define N 1000                        /* elements owned by each process */

    int main(int argc, char *argv[]) {
        int rank, size, step = 0;
        MPI_Init(&argc, &argv);
        SCR_Init();
        MPI_Comm_rank(MPI_COMM_WORLD, &rank);
        MPI_Comm_size(MPI_COMM_WORLD, &size);

        int num_steps = (argc > 1) ? atoi(argv[1]) : 200;
        double *v = malloc(N * sizeof(double));

        /* Checkpoint files must be created under SCR_PREFIX, which COMPSs
           sets for us from --ckptMPI_dir */
        const char *prefix = getenv("SCR_PREFIX");
        char name[SCR_MAX_FILENAME], path[SCR_MAX_FILENAME];
        sprintf(name, "%s/state_%05d.ckpt", prefix ? prefix : ".", rank);

        /* --- Is there a checkpoint to resume from? --- */
        int have_restart = 0;
        SCR_Have_restart(&have_restart, NULL);
        if (have_restart) {
            SCR_Start_restart(NULL);
            SCR_Route_file(name, path);          /* where to read from */
            FILE *f = fopen(path, "rb");
            int valid = f && fread(&step, sizeof(int), 1, f) == 1
                          && fread(v, sizeof(double), N, f) == N;
            if (f) fclose(f);
            SCR_Complete_restart(valid);
            if (rank == 0) printf("Resuming from checkpoint at step %d\n", step);
        } else {
            for (int i = 0; i < N; i++) v[i] = rank * N + i;
            if (rank == 0) printf("Starting from scratch\n");
        }

        /* --- Computation --- */
        for (; step < num_steps; step++) {
            double left, right;           /* exchange borders with the neighbors */
            MPI_Sendrecv(&v[N - 1], 1, MPI_DOUBLE, (rank + 1) % size, 0,
                         &left, 1, MPI_DOUBLE, (rank + size - 1) % size, 0,
                         MPI_COMM_WORLD, MPI_STATUS_IGNORE);
            MPI_Sendrecv(&v[0], 1, MPI_DOUBLE, (rank + size - 1) % size, 1,
                         &right, 1, MPI_DOUBLE, (rank + 1) % size, 1,
                         MPI_COMM_WORLD, MPI_STATUS_IGNORE);
            for (int i = 0; i < N; i++) {
                double a = (i == 0) ? left : v[i - 1];
                double b = (i == N - 1) ? right : v[i + 1];
                v[i] = (a + v[i] + b) / 3.0;
            }
            usleep(50000);                /* pretend the step is expensive */
            if (rank == 0 && (step + 1) % 20 == 0) printf("  step %d\n", step + 1);

            /* --- Let SCR decide when to save --- */
            int need_checkpoint = 0;
            SCR_Need_checkpoint(&need_checkpoint);
            if (need_checkpoint) {
                SCR_Start_output(NULL, SCR_FLAG_CHECKPOINT);
                SCR_Route_file(name, path);      /* where to write to */
                FILE *f = fopen(path, "wb");
                int next = step + 1;
                int valid = f && fwrite(&next, sizeof(int), 1, f) == 1
                              && fwrite(v, sizeof(double), N, f) == N;
                if (f) fclose(f);
                SCR_Complete_output(valid);
                if (rank == 0) printf("  checkpoint written at step %d\n", step + 1);
            }
            if (rank == 0) fflush(stdout);
        }

        double local = 0.0, total = 0.0;
        for (int i = 0; i < N; i++) local += v[i];
        MPI_Reduce(&local, &total, 1, MPI_DOUBLE, MPI_SUM, 0, MPI_COMM_WORLD);
        if (rank == 0) printf("Finished %d steps, result = %.4f\n", num_steps, total);

        free(v);
        SCR_Finalize();
        MPI_Finalize();
        return 0;
    }

Note that the state saved on each checkpoint is just the step number and the
local vector: that is all the application needs to continue.

Compile it against the SCR library:

.. code-block:: console

    $ mpicc simulation.c -o simulation.bin \
        -I<scr_install>/include -L<scr_install>/lib64 -lscr

The PyCOMPSs application
------------------------

.. code-block:: python
    :name: checkpointing_example_py
    :caption: ``simulation.py`` -- the simulation as a PyCOMPSs task

    from pycompss.api.api import compss_barrier
    from pycompss.api.mpi import mpi
    from pycompss.api.task import task


    @mpi(binary="/home/user/example/simulation.bin", runner="mpirun",
         processes=4, checkpoint=False)
    @task()
    def simulation(num_steps):
        pass


    def main():
        simulation(200)
        compss_barrier()
        print("Simulation finished")


    if __name__ == "__main__":
        main()

The ``num_steps`` parameter of the task becomes the argument of the binary, so
the task runs ``mpirun -n 4 simulation.bin 200``.

Running it
----------

.. code-block:: console

    $ export LD_LIBRARY_PATH=<scr_install>/lib64:$LD_LIBRARY_PATH
    $ runcompss --debug --checkpointMPI \
                --ckptMPI_dir=$PWD/ckpt \
                --ckptMPI_interval=3 \
                simulation.py

``--debug`` is not needed for checkpointing to work, but it makes COMPSs keep
the output of each task under ``$HOME/.COMPSs/<app_name>/jobs/``, which is where
the messages printed by the simulation can be read. Without it that directory is
not created. The output of this run is in ``job1_NEW.out``:

.. code-block:: text

    Starting from scratch
      step 20
      step 40
      checkpoint written at step 55
      step 60
      step 80
      step 100
      checkpoint written at step 110
      step 120
      step 140
      step 160
      checkpoint written at step 164
      step 180
      step 200
    Finished 200 steps, result = 7998971.8126

The application ran from beginning to end and, every three seconds, saved its
state in ``$PWD/ckpt/scr_ckpt_1/``. The exact steps at which the checkpoints are
taken depend on how long each step takes, so they change from run to run.

Recovering from a failure
-------------------------

Now launch it again and, while it is running, kill the MPI processes to
simulate a node failure:

.. code-block:: console

    $ pkill -9 -x simulation.bin

COMPSs detects that the job failed and resubmits it automatically:

.. code-block:: text

    [ERRMGR]  -  WARNING: Job 1, running Task 1 on worker localhost, has failed.
    [ERRMGR]  -  WARNING: Resubmitting job to the same worker.

Each attempt gets its own file in the ``jobs`` directory: ``job1_NEW.out`` for
the first one and ``job1_RESUBMITTED.out`` for the retry. The first attempt dies
after the checkpoint of step 109, with exit value 137 (killed by signal 9):

.. code-block:: text

    Starting from scratch
      step 20
      step 40
      checkpoint written at step 55
      step 60
      step 80
      step 100
      checkpoint written at step 109
      step 120
      step 140

and ``job1_RESUBMITTED.out`` picks the computation up from there:

.. code-block:: text

    Resuming from checkpoint at step 109
      step 120
      step 140
      step 160
      checkpoint written at step 164
      step 180
      step 200
    Finished 200 steps, result = 7998971.8126

Only the last 91 steps were recomputed, and the result is exactly the same as
in the uninterrupted run. From the point of view of the PyCOMPSs application
nothing happened: the task simply took longer to finish.

.. NOTE::

    To run this example with MANA instead, remove every ``SCR_`` call from
    ``simulation.c``, compile it without ``-lscr``, and change the decorator to
    ``checkpoint=True``. The application will be checkpointed anyway, but the
    checkpoints will contain the whole memory of the four processes instead of
    the few kilobytes of state this example actually needs.


Checkpointing @mpmd_mpi tasks
=============================

Tasks defined with
:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/07_MPMD_MPI_decorator:@mpmd_mpi`
are checkpointed in the same way, and accept the same ``checkpoint``,
``interval`` and ``ckpt_iter`` properties as ``@mpi``. They apply to the whole
task, that is, to all of its programs at once:

.. code-block:: python
    :name: mpmd_mpi_checkpoint_task
    :caption: MPMD MPI task checkpointed with MANA

    from pycompss.api.mpmd_mpi import mpmd_mpi
    from pycompss.api.task import task

    @mpmd_mpi(runner="mpirun",
              programs=[
                   dict(binary="fluid.bin", processes=7),
                   dict(binary="solid.bin", processes=3)
              ],
              checkpoint=True)
    @task()
    def coupled_simulation():
        pass

The application is launched with ``--checkpointMPI`` and ``--ckptMPI_dir``, as
with ``@mpi``. If the task fails, COMPSs relaunches all of its programs and
the task resumes from its last checkpoint.

* With **MANA** (``checkpoint=True``), every program is launched under MANA and
  each checkpoint contains all the processes of the task. The binaries are used
  as they are.
* With **SCR** (``checkpoint=False``), **every** program of the task must be
  instrumented with SCR. ``SCR_Init`` and the checkpoint calls are collective
  over all the processes of the task (``MPI_COMM_WORLD``), so a program that
  does not call them makes the task hang. All the programs share the same
  ``SCR_PREFIX``, so their file names must not collide: include the rank in
  ``MPI_COMM_WORLD`` in them, for instance.


Options reference
=================

Execution options, accepted both by ``runcompss`` and ``enqueue_compss``:

+----------------------------+---------------------------------------------------------------------+
| Option                     | Description                                                         |
+============================+=====================================================================+
| ``--checkpointMPI``        | Enables checkpointing of MPI tasks. Without it, no MPI task is      |
|                            | checkpointed, whatever the decorators say. Disabled by default.     |
+----------------------------+---------------------------------------------------------------------+
| ``--ckptMPI_dir=<path>``   | Directory where the checkpoints are stored. Mandatory when          |
|                            | ``--checkpointMPI`` is used. It must be visible from every node     |
|                            | running the task (e.g. GPFS).                                       |
+----------------------------+---------------------------------------------------------------------+
| ``--ckptMPI_interval=<n>`` | How often a checkpoint is taken, in seconds. Default: 300.          |
+----------------------------+---------------------------------------------------------------------+
| ``--ckptMPI_keep``         | Keep the MANA and SCR checkpoints when the application ends         |
|                            | successfully. By default they are removed on success, and kept when |
|                            | it fails so that a new execution can resume from them.              |
+----------------------------+---------------------------------------------------------------------+

Properties of the ``@mpi`` and ``@mpmd_mpi`` decorators:

+--------------------+---------------------------------------------------------------------------+
| Property           | Description                                                               |
+====================+===========================================================================+
| ``checkpoint``     | ``True`` to use MANA, ``False`` (default) to use SCR.                     |
+--------------------+---------------------------------------------------------------------------+
| ``interval``       | Checkpoint interval, in seconds, for this task only. Overrides            |
|                    | ``--ckptMPI_interval``. Selects MANA unless ``checkpoint=False``.         |
+--------------------+---------------------------------------------------------------------------+
| ``ckpt_iter``      | Take an additional checkpoint every ``n`` iterations. SCR only.           |
|                    | Default: ``0`` (disabled).                                                |
+--------------------+---------------------------------------------------------------------------+

.. NOTE::

    Writing ``interval=`` in the decorator turns ``checkpoint`` on, so the task
    uses MANA, unless ``checkpoint=False`` is also given: then the task keeps
    SCR and is checkpointed with that interval.


Frequently asked questions
==========================

**How do I know that the task really resumed from a checkpoint?**
Run the application with ``--debug`` and look at the output of the task in
``$HOME/.COMPSs/<app_name>/jobs/`` (the directory is only created in debug
mode). A task that resumed does not start from the first iteration of the
computation and finishes noticeably faster than a complete run. When a task had
to be retried, the retry is in ``job<N>_RESUBMITTED.out``.

**What happens when a task fails?**
COMPSs resubmits it, as described in
:ref:`Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/18_Failures_and_exceptions:Failures and exceptions`,
and the new execution picks up the last checkpoint. The failure is transparent
to the application: the task simply takes longer to finish.

If the task fails before a complete checkpoint exists (for instance, while its
first MANA checkpoint is being written), there is nothing valid to resume from.
In that case COMPSs detects that the MANA checkpoint is incomplete and starts
the task again from the beginning, instead of failing on every retry.

**How do I force a run to start from the beginning?**
After an execution that ended successfully there is nothing to do, unless you
used ``--ckptMPI_keep``: its checkpoints are already removed. After one that
failed, delete the checkpoint directory before launching again, for instance
when you change the input or the parameters of the application. With SCR, also
remove the copy that SCR keeps in the local memory of each node (COMPSs only
removes it when the task ends successfully, and only on the node that launched
it):

.. code-block:: console

    $ rm -rf /gpfs/scratch/my_project/ckpt
    $ srun --nodes=<n> --ntasks-per-node=1 bash -c 'rm -rf /dev/shm/scr_cache_* /dev/shm/scr_cntl_*'

**Can I use the same application with and without checkpointing?**
Yes. If you launch it without ``--checkpointMPI``, the tasks run normally and
the ``checkpoint`` property of the decorator is ignored.

**Can I use it together with task-level checkpointing?**
Yes, the two mechanisms are independent and can be enabled at the same time.
