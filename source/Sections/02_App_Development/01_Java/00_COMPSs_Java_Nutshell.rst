COMPSs Java in a Nutshell
**************************

Java is the native binding of COMPSs. A Java COMPSs application is
plain Java code plus one annotated interface that declares which
methods will run as remote tasks. The runtime takes care of scheduling
those tasks and moving their data, so the same application runs
sequentially, locally in parallel, or on a distributed infrastructure
without changing a single line.

The core idea: tasks
====================

A COMPSs Java application is composed of three parts:

- **Main application code:** sequential code that invokes the tasks.
- **Remote methods code:** the implementations of the tasks.
- **Task definition interface:** a Java annotated interface that
  declares each task method along with its metadata.

Tasks are declared in the interface with annotations such as
``@Method(declaringClass = "...")``, which marks a method as a task and
points to its implementation class. Each parameter carries a
``@Parameter`` annotation stating its type and direction. When the main
code invokes the interface method, the runtime replaces the call with a
remote task instead of a local method invocation.

The runtime builds a task dependency graph by watching which task
outputs feed which task inputs, so it knows which tasks can run in
parallel and which must wait for others. Parameters carry the
dependencies: a later task reading a parameter written by an earlier
one becomes its successor in the graph.

Parameter directions
--------------------

A task parameter can have one of the following directions:

- ``IN`` (default): the task only reads the data.
- ``OUT``: the task completely modifies the data; its previous content
  is irrelevant.
- ``INOUT``: the task reads and modifies the data.
- ``COMMUTATIVE``: an INOUT usage whose executions can be re-ordered
  with other executions of the same task.
- ``CONCURRENT``: the task allows concurrent modifications of the data.

Parameter types at a glance
---------------------------

Besides Java primitives, task parameters can take richer types:

- **Basic types:** Java primitives (``boolean``, ``int``, ``double``,
  ...) passed by value; they can only have ``IN`` direction.
- **String:** an immutable Java String; ``IN`` direction only.
- **File:** a String holding a path, treated by the runtime as a file
  when declared ``Type.FILE``; any direction.
- **Object:** any serializable Java object; any direction.
- **Directory:** a String path declared ``Type.DIRECTORY``.
- **Stream**: for binary data.

Full details live in the Task definition reference guide.

Synchronization
---------------

Task calls return immediately; the runtime keeps executing pending
tasks in the background. When the main code needs a result, it has
several synchronization options:

- ``COMPSs.barrier()`` waits for all submitted tasks.
- ``COMPSs.getFile(fileName)`` synchronizes a file, returning its last
  version with its original name.
- ``COMPSs.deregisterObject(obj)`` releases runtime references to
  objects that will not be used anymore.

Where to go from here
---------------------

- The :ref:`Quickstart <Sections/00_Quickstart:Write your first app>`
  if you have not written your first application yet.
- The :ref:`Programming model
  <Sections/02_App_Development/01_Java/01_Programming_model:Programming Model>`
  reference for the full task definition guide.
- The :ref:`Application compilation
  <Sections/02_App_Development/01_Java/02_Application_compilation:Application Compilation>`
  page for packaging the application into a jar.
- The :ref:`Application execution
  <Sections/02_App_Development/01_Java/03_Application_execution:Application Execution>`
  page for running real applications.
- The :ref:`Java Sample Applications <java_sample_applications>` for
  full worked examples.
