PyCOMPSs in a Nutshell
**********************

PyCOMPSs is the Python binding of COMPSs. It lets you parallelize plain
Python code by marking which functions may run as remote tasks, while the
runtime takes care of scheduling them and moving their data. You write
normal Python with a few decorators, and the same application can run
sequentially, locally in parallel, or on a distributed infrastructure
without changing a single line.

The core idea: tasks
--------------------

Everything in PyCOMPSs revolves around the ``@task`` decorator. A function
marked with ``@task`` is not executed inline: the call returns
immediately, and the function runs in the runtime, potentially on another
machine. The runtime builds a task dependency graph by watching which task
outputs feed which task inputs, so it knows which tasks can run in
parallel and which must wait for others.

Parameters carry the dependencies. When a task declares a parameter as
``OUT`` or ``INOUT``, the runtime knows that the parameter value is
produced or updated by that task, and any later task reading that
parameter becomes its successor in the graph. This is the whole
programming model: tasks connected by data, never by explicit
synchronization calls.

Parameter directions
--------------------

A task parameter can have one of the following directions:

- ``IN`` (default): read-only, the value travels to the task.
- ``OUT``: written by the task and returned to the caller.
- ``INOUT``: read and written by the task; it carries dependencies in
  both directions.
- ``CONCURRENT``: several tasks can access it at the same time.
- ``COMMUTATIVE``: accesses commute, the runtime may reorder them.

Primitive types (integer, long, float, boolean, strings) and plain
objects are inferred automatically, with direction ``IN``. Other types
need explicit metadata in the ``@task`` decorator.

Synchronization
---------------

Calls to tasks return "future-like" objects, not results. When you need
an actual value (for example, to print it or use it outside any task),
you synchronize with ``compss_wait_on``. Until then, the runtime keeps
executing pending tasks in the background. You typically synchronize a
handful of values at the end of your ``main``, or in the few places where
your program really needs the data.

Parameter types at a glance
---------------------------

Beyond primitives, tasks accept richer parameter types:

- **Objects**: instances of user-defined classes, dictionaries, lists,
  tuples, complex numbers — serialized and transferred by the runtime.
- **Files**: passed as paths; only transferred when needed.
- **Collections** (lists) and **dictionaries**: element-wise
  synchronization of their entries.
- **Streams**: for binary data.

Each of these has dedicated subsections in the Task Parameters reference.

Execution model
---------------

PyCOMPSs runs with a master and one or more workers. The master parses
the application and builds the dependency graph; the workers run the
tasks and manage their data. You launch applications with ``runcompss``
(or the ``pycompss`` command), on a laptop or on a supercomputer, using
the same application code in both cases.

Where to go from here
---------------------

- The :ref:`Quickstart <Sections/00_Quickstart:Write your first app>` if
  you have not written your first application yet.
- The :ref:`@task decorator <task_selection>` reference for the full task
  definition.
- The :ref:`Task Parameters <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Task Parameters>`
  reference for types and directions in depth.
- The :ref:`Application execution <Sections/02_App_Development/02_Python/02_Application_execution:Application Execution>`
  page for running real applications.
- The :ref:`Python Sample Applications <python_sample_applications>` for
  full worked examples.
- The :doc:`Cheat Sheet </Sections/02_App_Development/02_Python/04_Cheat_Sheet>`
  for a one-page summary.
