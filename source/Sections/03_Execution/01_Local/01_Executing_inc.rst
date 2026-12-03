Executing COMPSs applications
-----------------------------

Prerequisites
^^^^^^^^^^^^^

Prerequisites vary depending on the application's code language: for
Java applications the users need to have a **jar archive** containing
all the application classes, for Python applications there are no
requirements and for C/C++ applications the code must have been
previously compiled by using the *compss_build_app* command.

For further information about how to develop COMPSs applications please
refer to :ref:`Sections/02_App_Development:|:building_construction:| Application development`.


Runcompss command
^^^^^^^^^^^^^^^^^

COMPSs applications are executed using the **runcompss** command:

.. code-block:: console

    compss@bsc:~$ runcompss [options] application_name [application_arguments]

The application name must be the fully qualified name of the application
in Java, the path to the *.py* file containing the main program in
Python and the path to the master binary in C/C++.

The application arguments are the ones passed as command line to main
application. This parameter can be empty.

The ``runcompss`` command allows the users to customize a COMPSs
execution by specifying different options. For clarity purposes,
parameters are grouped in *Runtime configuration*, *Tools enablers* and
*Advanced options*.

.. code-block:: console

    $ runcompss -h

    Usage: /opt/COMPSs/Runtime/scripts/user/runcompss [options] application_name application_arguments

    * Options:
      General:
        --help, -h                              Print this help message

        --opts                                  Show available options

        --version, -v                           Print COMPSs version

      Tools enablers:
        --graph=<bool>, --graph, -g             Generation of the complete graph (true/false)
                                                When no value is provided it is set to true
                                                Default: false
        -t, --tracing[=<value>]                 Set generation of traces.
                                                Default: false
                                                When no value is provided, tracing is enabled with the default backend ("extrae").
                                                Supported values:
                                                  - true|false                Enable tracing using extrae's backend or disable.
                                                  - <backend>[,<backend>...]  Comma-separated list of tracing backends
                                                        (e.g., "extrae,monitor").
        --monitoring=<int>, --monitoring, -m    Period between monitoring samples (milliseconds)
                                                When no value is provided it is set to 2000
                                                Default: 0
        --external_debugger=<int>,
        --external_debugger                     Enables external debugger connection on the specified port (or 9999 if empty)
                                                Default: false
        --jmx_port=<int>                        Enable JVM profiling on specified port

      Runtime configuration options:
        --task_execution=<compss|storage>       Task execution under COMPSs or Storage.
                                                Default: compss
        --storage_impl=<string>                 Path to an storage implementation. Shortcut to setting pypath and classpath. See Runtime/storage in your installation folder.
        --storage_conf=<path>                   Path to the storage configuration file
                                                Default: null
        --project=<path>                        Path to the project XML file
                                                Default: /opt/COMPSs//Runtime/configuration/xml/projects/default_project.xml
        --resources=<path>                      Path to the resources XML file
                                                Default: /opt/COMPSs//Runtime/configuration/xml/resources/default_resources.xml
        --socket=<string>, --socket             Run the application in client mode. Optional socket path to bind.
        --socket=<string>, --socket             Run the application in client mode. Optional socket path to bind.
        --lang=<name>                           Language of the application (java/c/python/r)
                                                Default: Inferred is possible. Otherwise: java
        --summary                               Displays a task execution summary at the end of the application execution
                                                Default: false
        --log_level=<level>, --debug, -d        Set the debug level: off | info | api | debug | trace
                                                Warning: Off level compiles with -O2 option disabling asserts and __debug__
                                                Default: off

      Advanced options:
        --extrae_config_file=<path>             Sets a custom extrae config file. Must be in a shared disk between all COMPSs workers.
                                                Default: /opt/COMPSs//Runtime/configuration/xml/tracing/extrae_basic.xml
        --extrae_config_file_python=<path>      Sets a custom extrae config file for python. Must be in a shared disk between all COMPSs workers.
                                                Default: null
        --trace_label=<string>                  Add a label in the generated trace file. Only used in the case of tracing is activated.
                                                Default: Application name
        --tracing_task_dependencies=<bool>      Adds communication lines for the task dependencies (true/false)
                                                Default: false
        --generate_trace=<bool>                 Converts the events register into a trace file. Only used in the case of activated tracing.
                                                Default: true
        --delete_trace_packages=<bool>          If true, deletes the tracing packages created by the run.
                                                Default: true. Automatically, disabled if the trace is not generated.
        --custom_threads=<bool>                 Threads in the trace file are re-ordered and customized to indicate the function of the thread.
                                                Only used when the tracing is activated and a trace file generated.
                                                Default: true
        --comm=<ClassName>                      Class that implements the adaptor for communications
                                                Supported adaptors:
                                                      ├── es.bsc.compss.nio.master.NIOAdaptor
                                                      └── es.bsc.compss.gat.master.GATAdaptor
                                                Default: es.bsc.compss.nio.master.NIOAdaptor
        --conn=<className>                      Class that implements the runtime connector for the cloud
                                                Supported connectors:
                                                      ├── es.bsc.compss.connectors.DefaultSSHConnector
                                                      └── es.bsc.compss.connectors.DefaultNoSSHConnector
                                                Default: es.bsc.compss.connectors.DefaultSSHConnector
        --streaming=<type>                      Enable the streaming mode for the given type.
                                                Supported types: FILES, OBJECTS, PSCOS, ALL, NONE
                                                Default: NONE
        --streaming_master_name=<str>           Use an specific streaming master node name.
                                                Default: Empty
        --streaming_master_port=<int>           Use an specific port for the streaming master.
                                                Default: Empty
        --scheduler=<className>                 Class that implements the Scheduler for COMPSs
                                                Supported schedulers:
                                                      ├── es.bsc.compss.components.impl.TaskScheduler
                                                      ├── es.bsc.compss.scheduler.orderstrict.fifo.FifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.fifo.FifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.lifo.LifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.locality.LocalityTS
                                                      ├── es.bsc.compss.scheduler.lookahead.successors.constraintsfifo.ConstraintsFifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.mt.successors.constraintsfifo.ConstraintsFifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.successors.fifo.FifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.mt.successors.fifo.FifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.successors.lifo.LifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.mt.successors.lifo.LifoTS
                                                      ├── es.bsc.compss.scheduler.lookahead.successors.locality.LocalityTS
                                                      ├── es.bsc.compss.scheduler.lookahead.mt.successors.locality.LocalityTS
                                                      └── es.bsc.compss.scheduler.predefined.PredefinedTS
                                                Default in runcompss: es.bsc.compss.scheduler.lookahead.locality.LocalityTS
                                                Default in enqueue_compss shared disk: es.bsc.compss.scheduler.lookahead.mt.successors.fifo.FifoTS
                                                Default in enqueue_compss local disk: es.bsc.compss.scheduler.lookahead.mt.successors.locality.LocalityTS
        --scheduler_config_file=<path>          Path to the file which contains the scheduler configuration.
                                                Default: Empty
        --checkpoint=<className>                Class that implements the Checkpoint Management policy
                                                Supported checkpoint policies:
                                                      ├── es.bsc.compss.checkpoint.policies.CheckpointPolicyInstantiatedGroup
                                                      ├── es.bsc.compss.checkpoint.policies.CheckpointPolicyPeriodicTime
                                                      ├── es.bsc.compss.checkpoint.policies.CheckpointPolicyFinishedTasks
                                                      └── es.bsc.compss.checkpoint.policies.NoCheckpoint
                                                Default: es.bsc.compss.checkpoint.policies.NoCheckpoint
        --checkpoint_params=<string>            Checkpoint configuration parameter.
                                                Default: Empty
        --checkpoint_folder=<path>              Checkpoint folder.
                                                Default: Mandatory parameter
        --checkpointMPI                         Enable checkpointing of MPI tasks. Master switch: if absent, no MPI
                                                task is checkpointed regardless of @mpi(checkpoint=...).
                                                The backend is chosen per task: @mpi(checkpoint=True) uses MANA
                                                (transparent, no code changes) and @mpi(checkpoint=False) uses SCR
                                                (the application must be instrumented with the SCR API).
                                                Default: disabled
        --ckptMPI_dir=<path>                    Base directory for MPI task checkpoints. Required when --checkpointMPI
                                                is set. Per-task subdirectories are created automatically.
                                                Default: Mandatory when --checkpointMPI is set
        --ckptMPI_interval=<int>                Default checkpoint interval in seconds for MPI tasks. Used when
                                                @mpi(interval=) is not explicitly set.
                                                Default: 300
        --ckptMPI_keep                          Keep the MANA and SCR checkpoints (mana_ckpt_* and scr_ckpt_* in
                                                --ckptMPI_dir) when the application ends successfully. They are always
                                                kept when it fails, so that a new execution can resume from them.
                                                Default: removed on success
        --library_path=<path>                   Non-standard directories to search for libraries (e.g. Java JVM library, Python library, C binding library)
                                                Default: Working Directory
        --classpath=<path>                      Path for the application classes / modules
                                                Default: Working Directory
        --appdir=<path>                         Path for the application class folder.
                                                Default: /home/user/gitlab/documentation/COMPSs_Manuals
        --pythonpath=<path>                     Additional folders or paths to add to the PYTHONPATH
                                                Default: /home/user/gitlab/documentation/COMPSs_Manuals
        --env_script=<path>                     Path to the script file where the application environment variables are defined.
                                                COMPSs sources this script before running the application.
                                                Default: Empty
        --log_dir=<path>                        Directory to store COMPSs log files (a .COMPSs/ folder will be created inside this location)
                                                Default: User home
        --master_working_dir=<path>             Use a specific directory to store COMPSs temporary files in master
                                                Default: <log_dir>/.COMPSs/<app_name>/tmpFiles
        --uuid=<int>                            Preset an application UUID
                                                Default: Automatic random generation
        --master_name=<string>                  Hostname of the node to run the COMPSs master
                                                Default: Empty
        --master_port=<int>                     Port to run the COMPSs master communications.
                                                Only for NIO adaptor
                                                Default: [43000,44000]
        --jvm_master_opts="<string>"            Extra options for the COMPSs Master JVM. Each option separated by "," and without blank spaces (Notice the quotes)
                                                Default: Empty
        --jvm_workers_opts="<string>"           Extra options for the COMPSs Workers JVMs. Each option separated by "," and without blank spaces (Notice the quotes)
                                                Default: -Xms256m,-Xmx1024m,-Xmn100m
        --cpu_affinity="<string>"               Sets the CPU affinity for the workers
                                                Supported options: disabled, automatic, dlb or user defined map of the form "0-8/9,10,11/12-14,15,16"
                                                Default: automatic
        --gpu_affinity="<string>"               Sets the GPU affinity for the workers
                                                Supported options: disabled, automatic, user defined map of the form "0-8/9,10,11/12-14,15,16"
                                                Default: automatic
        --fpga_affinity="<string>"              Sets the FPGA affinity for the workers
                                                Supported options: disabled, automatic, user defined map of the form "0-8/9,10,11/12-14,15,16"
                                                Default: automatic
        --fpga_reprogram="<string>"             Specify the full command that needs to be executed to reprogram the FPGA with the desired bitstream. The location must be an absolute path.
                                                Default: Empty
        --io_executors=<int>                    IO Executors per worker
                                                Default: 0
        --task_count=<int>                      Only for C/Python Bindings. Maximum number of different functions/methods, invoked from the application, that have been selected as tasks
                                                Default: 50
        --input_profile=<path>                  Path to the file which stores the input application profile
                                                Default: Empty
        --output_profile=<path>                 Path to the file to store the application profile at the end of the execution
                                                Default: Empty
        --PyObject_serialize=<bool>             Only for Python Binding. Enable the object serialization to string when possible (true/false).
                                                Default: false
        --persistent_worker_c=<bool>            Only for C Binding. Enable the persistent worker in c (true/false).
                                                Default: false
        --enable_external_adaptation=<bool>     Enable external adaptation. This option will disable the Resource Optimizer.
                                                Default: false
        --gen_coredump                          Enable master coredump generation
                                                Default: false
        --keep_workingdir                       Do not remove the worker working directory after the execution
                                                Default: false
        --python_interpreter=<string>           Python interpreter to use (python/python3).
                                                Default: python3 Version:
        --python_propagate_virtual_environment=<bool>  Propagate the master virtual environment to the workers (true/false).
                                                       Default: true
        --python_mpi_worker=<bool>              Use MPI to run the python worker instead of multiprocessing. (true/false).
                                                Default: false
        --python_memory_profile                 Generate a memory profile of the master.
                                                Default: false
        --python_worker_cache=<string>          Python worker CPU and GPU cache (false/cpu:10GB/gpu:25%).
                                                Only for NIO without mpi worker and python >= 3.8.
                                                Default: false
        --python_cache_profiler=<bool>          Python cache profiler (true/false).
                                                Only for NIO without mpi worker and python >= 3.8.
                                                Default: false
        --wall_clock_limit=<int>                Maximum duration of the application (in seconds).
                                                Default: 0
        --shutdown_in_node_failure=<bool>       Stop the whole execution in case of Node Failure.
                                                Default: false
        --provenance=<yaml>, --provenance, -p   Generate COMPSs workflow provenance data in RO-Crate format using a YAML configuration file. Automatically activates --graph.
                                                Default: ro-crate-info.yaml
        --provenance_folder=<path>              Path where the workflow provenance will be generated
                                                Default: COMPSs_RO_Crate_[timestamp]
        --zip_provenance, -z                    Zip the resulting COMPSs RO-Crate
                                                Default: COMPSs_RO_Crate_[timestamp].zip

      * Application name:
        For Java applications:   Fully qualified name of the application
        For C applications:      Path to the master binary
        For Python applications: Path to the .py file containing the main program
        For R applications:      Path to the .R file containing the main program

      * Application arguments:
        Command line arguments to pass to the application. Can be empty.


Running a COMPSs application
^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Before running COMPSs applications the application files **must** be in
the **CLASSPATH**. Thus, when launching a COMPSs application, users can
manually set the **CLASSPATH** environment variable or can add the
``--classpath`` option to the ``runcompss`` command.

The next three sections provide specific information for launching
COMPSs applications developed in different code languages (Java, Python
and C/C++). For clarity purposes, we will use the *Simple*
application (developed in Java, Python and C++) available in the
https://github.com/bsc-wdc/tutorial_apps repository.
This application takes an integer as input parameter and increases it by
one unit using a task. For further details about the codes please refer
to :ref:`Sections/05_Sample_Applications:|:bulb:| sample applications`.

.. TIP::
    For further information about applications scheduling refer to
    :ref:`Sections/04_Ecosystem/04_Scheduling:|:scroll:| Schedulers`.

Running Java applications
"""""""""""""""""""""""""

A Java COMPSs application can be launched through the following command:

.. code-block:: console

    compss@bsc:~$ cd tutorial_apps/java/simple/jar/
    compss@bsc:~/tutorial_apps/java/simple/jar$ runcompss simple.Simple <initial_number>

.. code-block:: console

    compss@bsc:~/tutorial_apps/java/simple/jar$ runcompss simple.Simple 1
    [  INFO] Using default execution type: compss
    [  INFO] Using default location for project file: /opt/COMPSs/Runtime/configuration/xml/projects/default_project.xml
    [  INFO] Using default location for resources file: /opt/COMPSs/Runtime/configuration/xml/resources/default_resources.xml
    [  INFO] Using default language: java

    ----------------- Executing simple.Simple --------------------------

    WARNING: COMPSs Properties file is null. Setting default values
    [(1066)    API]  -  Starting COMPSs Runtime v<version>
    Initial counter value is 1
    Final counter value is 2
    [(4740)    API]  -  Execution Finished

    ------------------------------------------------------------

In this first execution we use the default value of the ``--classpath``
option to automatically add the jar file to the CLASSPATH (by executing
runcompss in the directory which contains the jar file). However, we can
explicitly do this by exporting the **CLASSPATH** variable or by
providing the ``--classpath`` value. Next, we provide two more ways to
perform the same execution:

.. code-block:: console

    compss@bsc:~$ export CLASSPATH=$CLASSPATH:/home/compss/tutorial_apps/java/simple/jar/simple.jar
    compss@bsc:~$ runcompss simple.Simple <initial_number>

.. code-block:: console

    compss@bsc:~$ runcompss --classpath=/home/compss/tutorial_apps/java/simple/jar/simple.jar \
                            simple.Simple <initial_number>

Running Python applications
"""""""""""""""""""""""""""

To launch a COMPSs Python application users have to provide the
``--lang=python`` option to the runcompss command. If the extension of
the main file is a regular Python extension (``.py`` or ``.pyc``) the
*runcompss* command can also infer the application language without
specifying the *lang* flag.

.. code-block:: console

    compss@bsc:~$ cd tutorial_apps/python/simple/
    compss@bsc:~/tutorial_apps/python/simple$ runcompss --lang=python ./simple.py <initial_number>

.. code-block:: console

    compss@bsc:~/tutorial_apps/python/simple$ runcompss simple.py 1
    [  INFO] Using default execution type: compss
    [  INFO] Using default location for project file: /opt/COMPSs/Runtime/configuration/xml/projects/default_project.xml
    [  INFO] Using default location for resources file: /opt/COMPSs/Runtime/configuration/xml/resources/default_resources.xml
    [  INFO] Inferred PYTHON language

    ----------------- Executing simple.py --------------------------

    WARNING: COMPSs Properties file is null. Setting default values
    [(616)    API]  -  Starting COMPSs Runtime v<version>
    Initial counter value is 1
    Final counter value is 2
    [(4297)    API]  -  Execution Finished

    ------------------------------------------------------------

.. ATTENTION::

    Executing without debug (e.g. default log level or ``--log_level=off``)
    uses -O2 compiled sources, disabling ``asserts`` and ``__debug__``.

Alternatively, it is possible to execute the a COMPSs Python application
using ``pycompss`` as module:

.. code-block:: console

    compss@bsc:~$ python -m pycompss <runcompss_flags> <application> <application_parameters>

Consequently, the previous example could also be run as follows:

.. code-block:: console

    compss@bsc:~$ cd tutorial_apps/python/simple/
    compss@bsc:~/tutorial_apps/python/simple$ python -m pycompss simple.py <initial_number>

If the ``-m pycompss`` is not set, the application will be run ignoring
all PyCOMPSs imports, decorators and API calls, that is, sequentially.

In order to run a COMPSs Python application with a different
interpreter, the *runcompss* command provides a specific flag:

.. code-block:: console

    compss@bsc:~$ cd tutorial_apps/python/simple/
    compss@bsc:~/tutorial_apps/python/simple$ runcompss --python_interpreter=python3 ./simple.py <initial_number>

However, when using the *pycompss* module, it is inferred from the
python used in the call:

.. code-block:: console

    compss@bsc:~$ cd tutorial_apps/python/simple/
    compss@bsc:~/tutorial_apps/python/simple$ python3 -m pycompss simple.py <initial_number>

Python virtual environments
"""""""""""""""""""""""""""

Python virtual environments (created with ``venv``, ``virtualenv`` or
``conda``) allow users to isolate the application dependencies from the
rest of the system. COMPSs integrates with them transparently: when an
application is launched from within an environment, the runtime can
detect it and activate the same environment in the worker nodes so that
the tasks are executed with the same interpreter and packages as the
main program.

.. WARNING::

    Take into account that if COMPSs is installed system-wide, its C
    extension (``compss.so``) is compiled against the system Python.
    Consequently, if the Python version within the virtual environment
    is different, the application will crash with an ``ImportError``
    when importing the ``compss`` module.

    In this case, we recommend installing COMPSs within the virtual
    environment.

**Virtual environments (venv / virtualenv)**

Environments created with ``venv`` or ``virtualenv`` are automatically
detected and propagated. The next example shows all the steps to create
an environment, install the application dependencies and run the
application with COMPSs:

.. code-block:: console

    # 1. Create the environment (only once)
    compss@bsc:~$ python3 -m venv ~/envs/tutorial_env

    # 2. Activate it
    compss@bsc:~$ source ~/envs/tutorial_env/bin/activate
    (tutorial_env) compss@bsc:~$

    # 3. Run the application with COMPSs
    (tutorial_env) compss@bsc:~$ runcompss --pythonpath=. ./simple.py 10

.. TIP::

    No additional flag is required: the *runcompss* command detects the
    active environment (through the ``VIRTUAL_ENV`` environment variable)
    and propagates it to the workers automatically. This also applies
    when launching through the *pycompss* module in interactive environments.


**Conda environments**

Conda environments are **not** automatically detected by the *runcompss*
command. Consequently, the interpreter of the environment must be
explicitly indicated through the ``--python_interpreter`` flag, which is
used both in the master and in the workers:

.. code-block:: console

    # 1. Create the environment (only once)
    compss@bsc:~$ conda create -n tutorial_env python=3.12 numpy

    # 2. Activate it
    compss@bsc:~$ conda activate tutorial_env

    # 3. Run the application with the interpreter of the environment
    (tutorial_env) compss@bsc:~$ runcompss \
                    --python_interpreter=$CONDA_PREFIX/bin/python3 \
                    --pythonpath=. \
                    ./simple.py 10

The ``$CONDA_PREFIX`` variable is defined by the ``conda activate``
command and contains the full path to the active environment.

.. IMPORTANT::

    For executions in multiple nodes, the environment must be accessible
    from all the worker nodes. To this end, create it on a shared
    filesystem by using the ``-p`` flag of the ``conda create`` command:

    .. code-block:: console

        compss@bsc:~$ conda create -p /shared/envs/tutorial_env python=3.12
        compss@bsc:~$ conda activate /shared/envs/tutorial_env
        (tutorial_env) compss@bsc:~$ runcompss \
                        --python_interpreter=$CONDA_PREFIX/bin/python3 \
                        --pythonpath=. \
                        ./simple.py 10

.. TIP::

    When using the interactive mode (``pycompss.interactive.start()`` in
    a Python shell or a Jupyter notebook) both ``venv`` and ``conda``
    environments are detected automatically, and the
    ``propagate_virtual_environment`` parameter (``True`` by default)
    controls whether the environment is also activated in the workers.

**Propagating the environment to the workers**

The activation of the master's environment in the worker nodes is
enabled by default, and can be disabled with the
``--python_propagate_virtual_environment=<bool>`` flag:

.. code-block:: console

    (tutorial_env) compss@bsc:~$ runcompss \
                    --python_propagate_virtual_environment=false \
                    --pythonpath=. \
                    ./simple.py 10

.. IMPORTANT::

    The environment propagation requires the environment to be available
    at the **same path** in all the worker nodes (e.g. on a shared
    filesystem), since each worker activates it by sourcing its
    ``bin/activate`` script.

**Tips and tricks**

- To run the application with the system Python, deactivate the
  environment before launching it (``deactivate`` for ``venv`` and
  ``virtualenv`` environments, ``conda deactivate`` for ``conda``
  environments).

- The ``--python_interpreter=<string>`` flag accepts both interpreter
  names (``python3``) and absolute paths
  (``/shared/envs/tutorial_env/bin/python3``). Absolute paths guarantee
  that exactly the same interpreter is used in the master and in the
  workers.

- The environment detection also works with the ``enqueue_compss``
  command when submitting jobs to a supercomputer queuing system.

Specific flags
^^^^^^^^^^^^^^

Some of the **runcompss** flags are only for PyCOMPSs application execution:

--pythonpath=<path>
    Additional folders or paths to add to the PYTHONPATH
    Default: /home/user

--PyObject_serialize=<bool>
    Only for Python Binding. Enable the object serialization to string when possible (true/false).
    Default: false

--python_interpreter=<string>
    Python interpreter to use (python/python3).
    Default: "python" version

    See: :ref:`Sections/03_Execution/01_Local:Python virtual environments`

--python_propagate_virtual_environment=<bool>
    Propagate the master virtual environment to the workers (true/false).
    Default: true

    See: :ref:`Sections/03_Execution/01_Local:Python virtual environments`

--python_mpi_worker=<false>
    Use MPI to run the python worker instead of multiprocessing. (true/false).
    Default: false

--python_memory_profile
    Generate a memory profile of the master.
    Default: false

    See: :ref:`Sections/07_troubleshooting:Memory Profiling`

--python_worker_cache=<string>
    Python worker cache (true/true:size/false).
    Only for NIO without mpi worker and python >= 3.8.
    Available for GPU if cupy installed.
    Default: false

    See: :ref:`Sections/03_Execution/01_Local:Worker cache`

--python_cache_profiler=<bool>
    Python cache profiler (true/false).
    Only for NIO without mpi worker and python >= 3.8.
    Default: false

    See: :ref:`Sections/03_Execution/01_Local:Worker cache profiling`

.. WARNING::

    For macOS systems, the flag ``--python_interpreter=/path_to/python`` must be passed to ensure the
    same Python version is used both in master and worker parts of the application (the application will crash
    otherwise). We recommend to use `pyenv <https://github.com/pyenv/pyenv>`_ to manage the macOS installed
    Python versions. An example using pyenv would be: ``--python_interpreter=/Users/username/.pyenv/shims/python3``
    In addition, be careful with ``Xcode`` updates, since they can modify the Python system version.

Worker cache
""""""""""""

The ``--python_worker_cache`` is used to enable a cache between processes on
each worker node. More specifically, this flag enables a shared memory space
between the worker processes, so that they can share objects between processes
in order to leverage the deserialization overhead.
If ``CUPY`` is installed the cache is enabled, the ``cupy.ndarrays`` will also
be cacheables in each GPU memory.

The possible values are:

``--python_worker_cache=false``
    Disable the cache (CPU/GPU). This is the default value.

``--python_worker_cache=true``
    Enable the cache (CPU/GPU). The default cache size is 25% of the worker node memory.
    And the hard limited gpu cache size is 25% of the gpu memory.

``--python_worker_cache=true:<SIZE>``
    Enable the cache with specific cache size (in bytes and only for CPU).
    Setting the gpu cache size is not yet supported.

During execution, each worker will try to store automatically the parameters and
return objects, so that next tasks can make use of them without needing to
deserialize from file.

.. IMPORTANT::

    The supported objects to be stored in the cache is **limited** to:
    **python primitives** (int, float, bool, str (less than 10 Mb), bytes (less
    than 10 Mb) and None), **lists** (composed by python primitives),
    **tuples** (composed by python primitives), **Numpy ndarrays** and **Cupy ndarrays**.

It is important to take into account that storing the objects in cache has
some non negligible overhead that can be representative, while getting objects
from cache shows to be more efficient than deserialization. Consequently,
the applications that most benefit from the cache are the ones that reuse
many times the same objects.

Avoiding to store an object into the cache is possible by setting ``Cache`` to
``False`` into the ``@task`` decorator for the parameter. For example,
:numref:`no_cache_parameter` shows how to avoid caching the ``value``
parameter.

.. code-block:: python
    :name: no_cache_parameter
    :caption: Avoid parameter caching

    from pycompss.api.task import task
    from pycompss.api.parameter import *

    @task(value={Cache: False})
    def mytask(value):
        ....

Task return objects are also automatically stored into cache. To avoid caching
return objects it is necessary to set ``cache_returns=False`` into the
``@task`` decorator, as :numref:`no_cache_return` shows.

.. code-block:: python
    :name: no_cache_return
    :caption: Avoid return caching

    from pycompss.api.task import task

    @task(returns=1, cache_returns=False)
    def mytask():
        return list(range(10))

Worker cache profiling
""""""""""""""""""""""

In order to use the cache profiler, you need to add the following flag:

``--python_cache_profiler=true``
    Additionally, you also need to activate the cache with
    ``--python_worker_cache=true``.

When using the cache profiler, the cache parameter in ``@task`` decorator
is going to be ignored and all elements that can be stored in the cache
will be stored.

The cache profiling file will be located in the workers' folder within the
log folder.
In this file, you will find a summary showing for each function and parameter
(including the return of the function), how many times has been the parameter
been added to the cache (*PUT*), and how many times has been this parameter
been deserialized from the cache (*GET*).
Furthermore, there is also a list (*USED IN*), that shows in which parameter
of which function the added parameter has been used.


Additional features
^^^^^^^^^^^^^^^^^^^

Concurrent serialization
""""""""""""""""""""""""

It is possible to perform concurrent serialization of the objects in the master
when using Python 3.
To this end, just export the ``COMPSS_THREADED_SERIALIZATION`` environment
variable with any value:

.. code-block:: console

    compss@bsc:~$ export COMPSS_THREADED_SERIALIZATION=1

.. CAUTION::

    Please, make sure that the ``COMPSS_THREADED_SERIALIZATION`` environment
    variable is not in the environment (``env``) to avoid the concurrent
    serialization of the objects in the master.

.. TIP::

    This feature can also be used within supercomputers in the same way.


Running C/C++ applications
""""""""""""""""""""""""""

To launch a COMPSs C/C++ application users have to compile the
C/C++ application by means of the ``compss_build_app`` command. For
further information please refer to :ref:`app_development_c`.
Once complied, the ``--lang=c`` option must be provided to the runcompss
command. If the main file is a C/C++ binary the *runcompss* command
can also infer the application language without specifying the *lang*
flag.

.. code-block:: console

    compss@bsc:~$ cd tutorial_apps/c/simple/
    compss@bsc:~/tutorial_apps/c/simple$ runcompss --lang=c simple <initial_number>

.. code-block:: console

    compss@bsc:~/tutorial_apps/c/simple$ runcompss ~/tutorial_apps/c/simple/master/simple 1
    [  INFO] Using default execution type: compss
    [  INFO] Using default location for project file: /opt/COMPSs/Runtime/configuration/xml/projects/default_project.xml
    [  INFO] Using default location for resources file: /opt/COMPSs/Runtime/configuration/xml/resources/default_resources.xml
    [  INFO] Inferred C/C++ language

    ----------------- Executing simple --------------------------

    JVM_OPTIONS_FILE: /tmp/tmp.ItT1tQfKgP
    COMPSS_HOME: /opt/COMPSs
    Args: 1

    WARNING: COMPSs Properties file is null. Setting default values
    [(650)    API]  -  Starting COMPSs Runtime v<version>
    Initial counter value is 1
    [   BINDING]  -  @compss_wait_on  -  Entry.filename: counter
    [   BINDING]  -  @compss_wait_on  -  Runtime filename: d1v2_1497432831496.IT
    Final counter value is 2
    [(4222)    API]  -  Execution Finished

    ------------------------------------------------------------

Walltime
^^^^^^^^

The ``runcompss`` command provides the ``--wall_clock_limit`` for the users to
specify the maximum execution time for the application (in seconds).
If the time is reached, the execution is stopped.

.. TIP::

    This flag enables to stop the execution of an application in a controlled way
    if the execution is taking more than expected.


Additional configurations
^^^^^^^^^^^^^^^^^^^^^^^^^

The COMPSs runtime has two configuration files: ``resources.xml`` and
``project.xml`` . These files contain information about the execution
environment and are completely independent from the application.

For each execution users can load the default configuration files or
specify their custom configurations by using, respectively, the
``--resources=<absolute_path_to_resources.xml>`` and the
``--project=<absolute_path_to_project.xml>`` in the ``runcompss``
command. The default files are located in the
``/opt/COMPSs/Runtime/configuration/xml/`` path. Users can manually edit
these files or can use the *Eclipse IDE* tool developed for COMPSs.

For further details please check the :ref:`configuration_files`.
