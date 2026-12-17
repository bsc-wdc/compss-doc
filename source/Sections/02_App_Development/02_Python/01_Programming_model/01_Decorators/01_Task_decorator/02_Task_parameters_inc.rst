Task Parameters
---------------

The metadata corresponding to a parameter is specified as an argument of
the ``@task`` decorator, whose name is the formal parameter's name and whose
value defines the type and direction of the parameter. The parameter types and
directions can be:

Types
^^^^^

* *Primitive types* (integer, long, float, boolean, strings)
* *Objects* (instances of user-defined classes, dictionaries, lists, tuples, complex numbers)
* *Files*
* *Collections* (instances of lists)
* *Dictionaries* (instances of dictionary)
* *Streams*
* *IO streams* (for binaries)

Direction
^^^^^^^^^

* Read-only (``IN`` - default or ``IN_DELETE``)
* Read-write (``INOUT``)
* Write-only (``OUT``)
* Concurrent (``CONCURRENT``)
* Commutative (``COMMUTATIVE``)

COMPSs is able to automatically infer the parameter type for primitive
types, strings and objects, while the user needs to specify it for
files. On the other hand, the direction is only mandatory for ``INOUT``, ``OUT``,
``CONCURRENT`` and ``COMMUTATIVE`` parameters.

.. NOTE::

  Please note that in the following cases there is no need
  to include an argument in the *@task* decorator for a given
  task parameter:

  -  Parameters of primitive types (integer, long, float, boolean) and
     strings: the type of these parameters can be automatically inferred
     by COMPSs, and their direction is always ``IN``.

  -  Read-only object parameters: the type of the parameter is
     automatically inferred, and the direction defaults to ``IN``.

The parameter metadata is available from the *pycompss* library
(:numref:`parameter_import_python`)

.. code-block:: python
    :name: parameter_import_python
    :caption: Python task parameters import

    from pycompss.api.parameter import *

The following topics describe each parameter type and direction in depth:

.. grid:: 2
    :gutter: 2

    .. grid-item-card::
        :columns: 3

        :material-twotone:`category` :ref:`Types <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Types>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`swap_horiz` :ref:`Direction <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Direction>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`cached` :ref:`Parameter Cache <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Parameter Cache>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`widgets` :ref:`Objects <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Objects>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`insert_drive_file` :ref:`Files <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Files>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`folder` :ref:`Directories <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Directories>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`format_list_bulleted` :ref:`Collections <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Collections>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`dynamic_feed` :ref:`Collections of files <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Collections of files>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`account_tree` :ref:`Dictionaries <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Dictionaries>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`waves` :ref:`Streams <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Streams>`

    .. grid-item-card::
        :columns: 3

        :material-twotone:`terminal` :ref:`Standard Streams <Sections/02_App_Development/02_Python/01_Programming_model/01_Decorators/01_Task_decorator:Standard Streams>`

Parameter Cache
^^^^^^^^^^^^^^^

The user can define that a parameter should be cached by the runtime by using the ``Cache``
property within the explicit metadata definition of the parameter.
When a parameter is cached, the next task that requires the same parameter will find it
in the cache and not deserialize it from file.

Task return values can also be cached by defining ``cache_returns=True``.

.. code-block:: python
    :name: task_parameter_cache_python
    :caption: Python task example with parameter cache

    from pycompss.api.task import task
    from pycompss.api.parameter import Cache

    @task(data={Cache: True})
    def heavy_computation(data):
        # This task will be skipped if 'data' has been processed before
        ...

Objects
^^^^^^^

The default type for a parameter is object. Consequently, there is no need
to use a specific keyword. However, it is necessary to indicate its direction
(unless for input parameters):

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``IN``
      - The parameter is read-only. The type will be inferred.
    * - ``IN_DELETE``
      - The parameter is read-only. The type will be inferred. Will be automatically removed after its usage.
    * - ``INOUT``
      - The parameter is read-write. The type will be inferred.
    * - ``OUT``
      - The parameter is write-only. The type will be inferred.
    * - ``CONCURRENT``
      - The parameter is read-write with concurrent access. The type will be inferred.
    * - ``COMMUTATIVE``
      - The parameter is read-write with commutative access. The type will be inferred.


Continuing with the example, in :numref:`task_example_python_object` the
decorator specifies that ``foo`` has a parameter called ``obj``, of type object
and ``INOUT`` direction. Note how the second parameter, ``i``, does not need to
be specified, since its type (integer) and direction (``IN``) are
automatically inferred by COMPSs.

.. code-block:: python
    :name: task_example_python_object
    :caption: Python task example with input output object (``INOUT``) and input object (``IN``)

    from pycompss.api.task import task
    from pycompss.api.parameter import INOUT, IN

    @task(obj=INOUT, i=IN)
    def foo(obj, i):
         ...

The previous task definition can be simplified due to the default ``IN`` direction
for objects (:numref:`task_example_python_object_simplified`):

.. code-block:: python
    :name: task_example_python_object_simplified
    :caption: Python task example with input output object (``INOUT``) simplified

    from pycompss.api.task import task
    from pycompss.api.parameter import INOUT

    @task(obj=INOUT)
    def foo(obj, i):
         ...

.. TIP::

  In order to choose the appropriate direction, a good exercise is to think if
  the function only consumes the object (``IN``), modifies the object (``INOUT``),
  or produces an object (``OUT``).


.. TIP::

  The ``IN_DELETE`` definition is intended to one use objects. Consequently,
  the information related to the object will be released as soon as possible.


The user can also define that the access to an object is concurrent
with ``CONCURRENT`` (:numref:`task_concurrent_python_object`). Tasks that
share a ``CONCURRENT`` parameter are executed in parallel (unless other
dependencies prevent it), and the runtime does not impose any ordering
between them: all the tasks may read and modify the same object at the same
time. Consequently, it is the responsibility of the tasks to coordinate
their accesses.

.. code-block:: python
    :name: task_concurrent_python_object
    :caption: Python task example with ``CONCURRENT``

    from pycompss.api.task import task
    from pycompss.api.parameter import CONCURRENT

    @task(progress=CONCURRENT)
    def mark_done(progress, step):
        # May run in parallel with the other mark_done tasks: the
        # accesses to the `progress` object must be coordinated by the
        # developer
        progress[step] = True

.. CAUTION::

  COMPSs does not manage the interaction with the objects used/modified
  concurrently. Taking care of the access/modification of the concurrent
  objects is responsibility of the developer. In particular, since each
  task receives the current version of the object, concurrent updates
  that are not coordinated can overwrite each other or lost.

Or even, the user can also define that the access to a parameter is
commutative with ``COMMUTATIVE`` (:numref:`task_commutative_python_object`).
Tasks that share a ``COMMUTATIVE`` parameter are mutually exclusive: the
runtime executes them one at a time, so they never access the object
simultaneously. However, contrary to ``INOUT``, the runtime can change
their execution order: whenever a task that uses the parameter becomes
ready, it can run immediately instead of waiting for the previously
submitted ones.

This is useful when many tasks update the same object and the final result
does not depend on the order in which the updates are applied. For
instance, :numref:`task_commutative_python_object` shows a set of tasks
that record measurements into a shared collection.

.. code-block:: python
    :name: task_commutative_python_object
    :caption: Python task example with ``COMMUTATIVE``

    from pycompss.api.task import task
    from pycompss.api.parameter import COMMUTATIVE
    from pycompss.api.api import compss_wait_on

    @task(measurements=COMMUTATIVE)
    def record_measurement(measurements, value):
        # Appending is order-independent: the final collection contains
        # all the measurements regardless of the execution order
        measurements.append(value)

    def main():
        measurements = []
        for sensor in range(10):
            record_measurement(measurements, sensor * 0.5)

        measurements = compss_wait_on(measurements)
        average = sum(measurements) / len(measurements)

.. NOTE::

  To choose the direction of a parameter shared by many tasks, consider
  how their accesses are:

  * ``INOUT``: the tasks must run in the submission order, so a task
    that is delayed blocks all the subsequent ones.
  * ``COMMUTATIVE``: the tasks run one at a time in any order; the
    runtime enforces the exclusion.
  * ``CONCURRENT``: the tasks run in parallel; the developer coordinates
    the accesses.

.. CAUTION::

  The result of the tasks that share a ``COMMUTATIVE`` parameter must not
  depend on their execution order. If the tasks must be applied in a
  specific order, use ``INOUT`` instead.


Files
^^^^^

It is possible to define that a parameter is a file (``FILE``), and its direction:

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``FILE/FILE_IN``
      - The parameter is a file. The direction is assumed to be ``IN``.
    * - ``FILE_INOUT``
      - The parameter is a read-write file.
    * - ``FILE_OUT``
      - The parameter is a write-only file.
    * - ``FILE_CONCURRENT``
      - The parameter is a concurrent read-write file.
    * - ``FILE_COMMUTATIVE``
      - The parameter is a commutative read-write file.


Continuing with the example, in :numref:`task_example_python` the decorator
specifies that ``foo`` has a parameter called ``f``, of type ``FILE`` and
``INOUT`` direction (``FILE_INOUT``).

.. code-block:: python
    :name: task_example_python
    :caption: Python task example with input output file (``FILE_INOUT``)

    from pycompss.api.task import task
    from pycompss.api.parameter import FILE_INOUT

    @task(f=FILE_INOUT)
    def foo(f):
        fd = open(f, 'a+')
        ...
        # append something to fd
        ...
        fd.close()

    def main():
        f = "/path/to/file.extension"
        # Populate f
        foo(f)

.. TIP::

    The value for a FILE (e.g. ``f``) is a string pointing to the file
    to be used at ``foo`` task. However, it can also be ``None`` if it is
    optional. Consequently, the user can define task that can receive a FILE
    or not, and act accordingly. For example (:numref:`task_example_python_optional`):

    .. code-block:: python
        :name: task_example_python_optional
        :caption: Python task example with optional input file (``FILE_IN``)

        from pycompss.api.task import task
        from pycompss.api.parameter import FILE_IN

        @task(f=FILE_IN)
        def foo(f):
            if f:
                # Do something with the file
                with open(f, 'r') as fd:
                    num_lines = len(rd.readlines())
                return num_lines
            else:
                # Do something when there is no input file
                return -1

        def main():
            f = "/path/to/file.extension"
            # Populate f
            num_lines_f = foo(f)  # num_lines_f == actual number of lines of file.extension
            g = None
            num_lines_g = foo(g)  # num_lines_g == -1

The user can also define that the access to a file parameter is concurrent
with ``FILE_CONCURRENT`` (:numref:`task_concurrent_python`). Tasks that
share a ``FILE_CONCURRENT`` parameter are executed in parallel (unless
other dependencies prevent it), and the runtime does not impose any
ordering between them: all the tasks may read and write the same file at
the same time. A typical use is a set of tasks that append entries to a
shared log file, as shown in :numref:`task_concurrent_python`.

.. code-block:: python
    :name: task_concurrent_python
    :caption: Python task example with ``FILE_CONCURRENT``

    from pycompss.api.task import task
    from pycompss.api.parameter import FILE_CONCURRENT
    from pycompss.api.api import compss_barrier

    @task(log_file=FILE_CONCURRENT)
    def log_result(log_file, result):
        # Appends one line: the tasks run in parallel, so the order of
        # the lines in the log is not defined
        with open(log_file, "a") as f:
            f.write("Result: {}\n".format(result))

    def main():
        log_file = "/path/to/results.log"
        open(log_file, "w").close()  # Create an empty log

        for i in range(10):
            log_result(log_file, i * i)

        compss_barrier()

.. CAUTION::

  COMPSs does not manage the interaction with the files used/modified
  concurrently. Taking care of the access/modification of
  the concurrent files is responsibility of the developer. For instance,
  in the example above each task appends a single line, which is
  typically safe, while rewriting the whole file from every task is not.


Or even, the user can also define that the access to a file parameter is
commutative with ``FILE_COMMUTATIVE`` (:numref:`task_commutative_python`).
It has the same semantics as ``COMMUTATIVE`` (see above): tasks that share
the file are mutually exclusive but can be executed in any order. This is
the right choice when each task reads and rewrites the whole file, which
is not safe to do in parallel, and the final content does not depend on
the order of the updates. For instance,
:numref:`task_commutative_python` accumulates partial results into a
counter file.

.. code-block:: python
    :name: task_commutative_python
    :caption: Python task example with ``FILE_COMMUTATIVE``

    from pycompss.api.task import task
    from pycompss.api.parameter import FILE_COMMUTATIVE
    from pycompss.api.api import compss_open

    @task(counter_file=FILE_COMMUTATIVE)
    def accumulate(counter_file, value):
        # Reads and rewrites the whole file: the runtime execute the
        # tasks in any order, so the final total is always correct
        with open(counter_file, "r") as f:
            total = int(f.read())
        with open(counter_file, "w") as f:
            f.write(str(total + value))

    def main():
        counter_file = "/path/to/total.txt"
        with open(counter_file, "w") as f:
            f.write("0")  # Initialize the counter

        for value in range(1, 11):
            accumulate(counter_file, value)

        with compss_open(counter_file, "r") as f:
            total = int(f.read())  # 55 = 1 + 2 + ... + 10


Directories
^^^^^^^^^^^

In addition to files, it is possible to define that a parameter is a directory
(``DIRECTORY``), and its direction:

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``DIRECTORY_IN``
      - The parameter is a read-only directory.
    * - ``DIRECTORY_INOUT``
      - The parameter is a read-write directory.
    * - ``DIRECTORY_OUT``
      - The parameter is a write-only directory.


The semantics of each direction are the same as for files:

* ``DIRECTORY_IN``: the directory is staged-in to the node executing the task,
  which can only read its contents.
* ``DIRECTORY_INOUT``: the directory is staged-in to the node executing the
  task, which can read and modify its contents.
* ``DIRECTORY_OUT``: the directory is **not** staged-in to the node executing
  the task. The task receives the path of the directory and is responsible
  for creating it and producing its contents.

The directory will be compressed before any transfer among nodes.

.. NOTE::

    Since a ``DIRECTORY_OUT`` parameter is not transferred to the worker
    before the task execution, the task must create the directory before
    writing files within it (e.g. with ``os.makedirs``); otherwise, opening
    a file inside a non-existing directory will raise an error.

The definition of a ``DIRECTORY`` parameter is shown in
:numref:`task_example_python_directory`. The decorator specifies that ``foo``
has a parameter called:

* ``d_in``, of type ``DIRECTORY`` and ``IN`` direction
* ``d_inout``, of type ``DIRECTORY`` and ``INOUT`` direction
* ``d_out``, of type ``DIRECTORY`` and ``OUT`` direction

And finally synchronizes the values of the ``d_inout`` and ``d_out`` directories.

.. code-block:: python
    :name: task_example_python_directory
    :caption: Python task example with directory (``DIRECTORY``)

    import os

    from pycompss.api.task import task
    from pycompss.api.parameter import DIRECTORY_IN
    from pycompss.api.parameter import DIRECTORY_INOUT
    from pycompss.api.parameter import DIRECTORY_OUT
    from pycompss.api.api import compss_wait_on_directory

    @task(d_in=DIRECTORY_IN, d_inout=DIRECTORY_INOUT, d_out=DIRECTORY_OUT)
    def foo(d_in, d_inout, d_out):
        # Read any file from d_in
        for file in os.listdir(d_in):
            with open(file, "r") as f:  # Open in read mode
                content = f.read()
            ...
        ...
        # Read and/or write files from/within d_inout
        for file in os.listdir(d_in):
            with open(file, "rw") as f:  # Open in read/write mode (could be "a" for append)
                content = f.read()
                # Update content
                f.write(content)
            ...
        ...
        # Create d_out and write the result files within it
        os.makedirs(d_out, exist_ok=True)
        for file in os.listdir(d_in):
            out_file = os.path.join(d_out, file)
            with open(out_file, "w") as f:  # Open in write mode
                f.write(new_content)
            ...
        ...

    def main():
        d_in="/path/to/in_directory/"
        d_inout="/path/to/inout_directory/"
        d_out="/path/to/out_directory/"

        foo(d_in, d_inout, d_out)

        compss_wait_on_directory(d_inout)
        # Now it is possible to access to 'd_inout' updated contents
        ...

        compss_wait_on_directory(d_out)
        # Now it is possible to access to 'd_out' new contents
        ...

    if __name__=="__main__":
        main()


Collections
^^^^^^^^^^^

It is possible to specify that a parameter is a collection of elements (e.g. list) and its direction.

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``COLLECTION_IN``
      - The parameter is read-only collection.
    * - ``COLLECTION_IN_DELETE``
      - The parameter is read-only collection for single usage (will be automatically removed after its usage).
    * - ``COLLECTION_INOUT``
      - The parameter is read-write collection.
    * - ``COLLECTION_OUT``
      - The parameter is write-only collection.

In this case (:numref:`task_collection_python`), the list may contain
sub-objects that will be handled automatically by the runtime.
It is important to annotate data structures as collections if in other tasks
there are accesses to individual elements of these collections as parameters.
Without this annotation, the runtime will not be able to identify data
dependencies between the collections and the individual elements.

.. code-block:: python
    :name: task_collection_python
    :caption: Python task example with ``COLLECTION`` (``IN``)

    from pycompss.api.task import task
    from pycompss.api.parameter import COLLECTION

    @task(my_collection=COLLECTION)
    def foo(my_collection):
         for element in my_collection:
             ...

.. CAUTION::

    The current support for collections is limited to **static number of
    elements** lists.

    Consequently, *the length of the collection must be kept* during the
    execution, and it is *NOT possible to append or delete elements* from
    the collection in the tasks (only to receive elements or to modify
    the existing if they are not primitives).

The sub-objects of the collection can be collections of elements (and
recursively). In this case, the runtime also keeps track of all elements
contained in all sub-collections. In order to improve the performance,
the depth of the sub-objects can be limited through the use of the
``depth`` parameter (:numref:`task_collection_depth_python`)

.. code-block:: python
    :name: task_collection_depth_python
    :caption: Python task example with ``COLLECTION_IN`` and ``Depth``

    from pycompss.api.task import task
    from pycompss.api.parameter import COLLECTION_IN

    @task(my_collection={Type:COLLECTION_IN, Depth:2})
    def foo(my_collection):
         for inner_collection in my_collection:
             for element in inner_collection:
                 # The contents of element will not be tracked
                 ...

.. TIP::

   A collection can contain dictionaries, and will be analyzed automatically.


.. TIP::

   If the collection is intended to be used only once with ``IN`` direction, the
   ``COLLECTION_IN_DELETE`` type is recommended, since it automatically removes
   the entire collection after the task. This enables to release as soon as
   possible memory and storage.


Collections of files
^^^^^^^^^^^^^^^^^^^^

It is also possible to specify that a parameter is a collection of
files (e.g. list) and its direction.

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``COLLECTION_FILE/COLLECTION_FILE_IN``
      - The parameter is read-only collection of files.
    * - ``COLLECTION_FILE_INOUT``
      - The parameter is read-write collection of files.
    * - ``COLLECTION_FILE_OUT``
      - The parameter is write-only collection of files.


In this case (:numref:`task_collection_file_python`), the list
may contain files that will be handled automatically by the runtime.
It is important to annotate data structures as collections if in other tasks
there are accesses to individual elements of these collections as parameters.
Without this annotation, the runtime will not be able to identify data
dependencies between the collections and the individual elements.

.. code-block:: python
    :name: task_collection_file_python
    :caption: Python task example with ``COLLECTION_FILE`` (``IN``)

    from pycompss.api.task import task
    from pycompss.api.parameter import COLLECTION_FILE

    @task(my_collection=COLLECTION_FILE)
    def foo(my_collection):
         for file in my_collection:
             ...

The file of the collection can be collections of elements (and
recursively). In this case, the runtime also keeps track of all files
contained in all sub-collections.
In order to improve the performance, the depth of the sub-files can be
limited through the use of the ``depth`` parameter as with objects
(:numref:`task_collection_depth_python`)

.. CAUTION::

    The current support for collections of files is also limited to a
    **static number of elements**, as with
    :ref:`Sections/02_app_development/02_python/01_Programming_model/01_Decorators/01_Task_decorator:Collections`.


Dictionaries
^^^^^^^^^^^^

It is possible to specify that a parameter is a dictionary of elements (e.g. dict) and its direction.

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``DICTIONARY_IN``
      - The parameter is read-only dictionary.
    * - ``DICTIONARY_IN_DELETE``
      - The parameter is read-only dictionary for single usage (will be automatically removed after its usage).
    * - ``DICTIONARY_INOUT``
      - The parameter is read-write dictionary.

As with the collections, it is possible to specify that a parameter is
a dictionary of elements (e.g. dict) and its direction (DICTIONARY_IN or
DICTIONARY_INOUT) (:numref:`task_dictionary_python`),
whose sub-objects will be handled automatically by the runtime.

.. code-block:: python
    :name: task_dictionary_python
    :caption: Python task example with ``DICTIONARY`` (``IN``)

    from pycompss.api.task import task
    from pycompss.api.parameter import DICTIONARY

    @task(my_dictionary=DICTIONARY)
    def foo(my_dictionary):
         for k, v in my_dictionary.items():
             ...

.. CAUTION::

   The current support for dictionaries is also limited to a
   **static number of elements**, as with
   :ref:`Sections/02_app_development/02_python/01_Programming_model/01_Decorators/01_Task_decorator:Collections`.


The sub-objects of the dictionary can be collections or dictionary of elements
(and recursively). In this case, the runtime also keeps track of all elements
contained in all sub-collections/sub-dictionaries.
In order to improve the performance, the depth of the sub-objects can be
limited through the use of the ``depth`` parameter
(:numref:`task_dictionary_depth_python`)

.. code-block:: python
    :name: task_dictionary_depth_python
    :caption: Python task example with ``DICTIONARY_IN`` and ``Depth``

    from pycompss.api.task import task
    from pycompss.api.parameter import DICTIONARY_IN

    @task(my_dictionary={Type:DICTIONARY_IN, Depth:2})
    def foo(my_dictionary):
         for key, inner_dictionary in my_dictionary.items():
             for sub_key, sub_value in inner_dictionary.items():
                 # The contents of element will not be tracked
                 ...

.. TIP::

    A dictionary can contain collections, and will be analyzed automatically.


.. TIP::

    If the dictionary is intended to be used only once with ``IN`` direction, the
    ``DICTIONARY_IN_DELETE`` type is recommended, since it automatically removes
    the entire dictionary after the task. This enables to release as soon as
    possible memory and storage.

Streams
^^^^^^^

It is possible to use streams as input or output of the tasks by defining
that a parameter is ``STREAM`` and its direction.

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``STREAM_IN``
      - The parameter is a read-only stream.
    * - ``STREAM_OUT``
      - The parameter is a write-only stream.

For example, :numref:`task_streams` shows an example using ``STREAM_IN`` or ``STREAM_OUT``
parameters
This parameters enable to mix a task-driven workflow with a data-driven workflow.


.. code-block:: python
    :name: task_streams
    :caption: Python task example with ``STREAM_IN`` and ``STREAM_OUT``

    from pycompss.api.task import task
    from pycompss.api.parameter import STREAM_IN
    from pycompss.api.parameter import STREAM_OUT

    @task(ods=STREAM_OUT)
    def write_objects(ods):
        ...
        for i in range(NUM_OBJECTS):
            # Build object
            obj = MyObject()
            # Publish object
            ods.publish(obj)
            ...
        ...
        # Mark the stream for closure
        ods.close()

    @task(ods=STREAM_IN, returns=int)
    def read_objects(ods):
        ...
        num_total = 0
        while not ods.is_closed():
            # Poll new objects
            new_objects = ods.poll()
            # Process files
            ...
            # Accumulate read files
            num_total += len(new_objects)
        ...
        # Return the number of processed files
        return num_total

The stream parameter also supports Files (:numref:`task_streams_files`).

.. code-block:: python
    :name: task_streams_files
    :caption: Python task example with ``STREAM_IN`` and ``STREAM_OUT`` for files

    from pycompss.api.task import task
    from pycompss.api.parameter import STREAM_IN
    from pycompss.api.parameter import STREAM_OUT

    @task(fds=STREAM_OUT)
    def write_files(fds):
        ...
        for i in range(NUM_FILES):
            file_name = str(uuid.uuid4())
            # Write file
            with open(file_path, 'w') as f:
                f.write("Test " + str(i))
            ...
        ...
        # Mark the stream for closure
        fds.close()

    @task(fds=STREAM_IN, returns=int)
    def read_files(fds):
        ...
        num_total = 0
        while not fds.is_closed():
            # Poll new files
            new_files = fds.poll()
            # Process files
            for nf in new_files:
                with open(nf, 'r') as f:
                    ...
            # Accumulate read files
            num_total += len(new_files)
            ...
        ...
        # Return the number of processed files
        return num_total

In addition, the stream parameter can also be defined for binary tasks
(:numref:`task_streams_binary`).

.. code-block:: python
    :name: task_streams_binary
    :caption: Python task example with ``STREAM_OUT`` for binaries

    from pycompss.api.task import task
    from pycompss.api.binary import binary
    from pycompss.api.parameter import STREAM_OUT

    @binary(binary="file_generator.sh")
    @task(fds=STREAM_OUT)
    def write_files(fds):
        # Equivalent to: ./file_generator.sh > fds
        pass

:numref:`task_streams_main` shows an example of how streams are used in the main code.
In this code snippet we can see how the object representing the data stream is
created how the a producer task is invoked and how the stream data generated
at tasks can be poll from the main code.

.. code-block:: python
    :name: task_streams_main
    :caption: Python task example using streams in the main code

    from pycompss.api.task import task
    from pycompss.api.parameter import STREAM_OUT
    from pycompss.streams.distro_stream import ObjectDistroStream

    @task(ods=STREAM_OUT)
    def write_objects(ods):
        ...
        for i in range(NUM_OBJECTS):
            # Build object
            obj = MyObject()
            # Publish object
            ods.publish(obj)
            ...
        ...
        # Mark the stream for closure
        ods.close()

    @task()
    def process_object(obj):
        ...
        # Do something with obj
        ...

    if __name__=='__main__':

        ods = ObjectDistroStream()

        # Create producers
        for _ in range(num_producers):
            write_objects(ods, producer_sleep)

        # Process stream
        while not ods.is_closed():
            # Poll new objects
            new_objects = ods.poll()

            # Process received objects
            for obj in new_objects:
                res = process_object(obj)
        ...

Standard Streams
^^^^^^^^^^^^^^^^

Finally, a parameter can also be defined as the standard input, standard
output, and standard error.

.. LIST-TABLE::
    :header-rows: 1

    * - PARAMETER
      - DESCRIPTION
    * - ``STDIN``
      - The parameter is a IO stream for standard input redirection.
    * - ``STDOUT``
      - The parameter is a IO stream for standard output redirection.
    * - ``STDERR``
      - The parameter is a IO stream for standard error redirection.

.. CAUTION::

    ``STDIN``, ``STDOUT`` and ``STDERR`` are only supported in binary tasks

This is particularly useful with binary tasks that consume/produce from standard
IO streams, and the user wants to redirect the standard input/output/error to a
particular file. :numref:`task_streams_binary_std` shows an example of a
binary task that invokes `output_generator.sh` which produces the result
in the standard output, and the task takes that output and stores it into `fds`.

.. code-block:: python
    :name: task_streams_binary_std
    :caption: Python task example with ``STDOUT`` for binaries

    from pycompss.api.task import task
    from pycompss.api.binary import binary
    from pycompss.api.parameter import STDOUT

    @binary(binary="output_generator.sh")
    @task(fds=STDOUT)
    def write_files(fds):
        # Equivalent to: ./file_generator.sh > fds
        pass
