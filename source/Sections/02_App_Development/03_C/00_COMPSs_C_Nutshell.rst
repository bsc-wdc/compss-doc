COMPSs C in a Nutshell
**********************

C and C++ applications reach COMPSs through a binding that keeps the
code as close to plain C/C++ as possible: tasks are declared as ordinary
function prototypes in an interface file, invoked from a sequential
main program, and scheduled by the COMPSs runtime on the available
resources. The same application can run sequentially, locally in
parallel, or on a distributed infrastructure without changes.

The core idea: three files
==========================

A C/C++ COMPSs application is divided into three parts, each in its own
file:

- **Task definition interface:** ``<app_name>.idl``, where each task is
  declared as a classic C function prototype with the direction of every
  parameter.
- **Main code:** ``<app_name>.cc``, the sequential application that
  invokes the tasks.
- **Task implementations:** ``<app_name>-functions.cc``, where the task
  bodies live.

When the main program calls a function declared in the interface, the
runtime intercepts the call and submits a remote task instead of
executing it locally. The runtime then builds a task dependency graph by
watching which task outputs feed which task inputs, so it knows which
tasks can run in parallel and which must wait for others.

Parameter directions
====================

Every parameter in the interface carries a direction:

- ``in``: the task only reads the data.
- ``out``: the task completely modifies the data; its previous content
  is irrelevant.
- ``inout``: the task reads and modifies the data.

Parameters typed as a class name are C++ objects, which the binding
serializes with the boost library. The serialization method goes inline
in the header file of the object's class.

Starting and stopping the runtime
=================================

The main program brackets its parallel section with two calls:

- ``compss_on()`` starts the COMPSs runtime. Task invocations before
  this call run sequentially.
- ``compss_off()`` stops the runtime once every submitted task has
  finished.

Synchronization
===============

Tasks return immediately; results are fetched when the main code needs
them:

- ``compss_wait_on(obj)`` blocks until the last version of an object or
  value is available.
- ``compss_barrier()`` waits until all submitted tasks finish.
- ``compss_fopen(file, mode)``, ``compss_ifstream`` and
  ``compss_ofstream`` synchronize a file before opening it for read or
  write.

Where to go from here
=====================

- The :ref:`Quickstart <Sections/00_Quickstart:Write your first app>`
  if you have not written your first application yet.
- The :ref:`Programming model
  <Sections/02_App_Development/03_C/01_Programming_model:Programming Model>`
  reference for the full task definition guide.
- The :ref:`Application compilation
  <Sections/02_App_Development/03_C/03_Application_compilation:Application Compilation>`
  page for packaging the application.
- The :ref:`Application execution
  <Sections/02_App_Development/03_C/04_Application_execution:Application Execution>`
  page for running real applications.
- The :ref:`C Sample Applications <c_sample_applications>` for full
  worked examples.
