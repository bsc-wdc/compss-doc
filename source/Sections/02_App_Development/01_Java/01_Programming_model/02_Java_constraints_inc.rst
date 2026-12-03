The constraints are defined as key-value pairs, where the key
is the name of the constraint. :numref:`java_supported_constraints` details the
available constraints names for *Java*, its value type, its default value
and a brief description.

.. table:: Arguments of the `@Constraints` decorator
    :name: java_supported_constraints

    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | **Key**                       | **Value type**                           | **Default value**   | **Description**                                                                          |
    +===============================+==========================================+=====================+==========================================================================================+
    | computingUnits                | :math:`<`\ string\ :math:`>`             | "1"                 | Required number of computing units                                                       |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | isLocal                       | :math:`<`\ "true"\|"false"\ :math:`>`    | "false"             | The task must be executed in the node it's detected                                      |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorName                 | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required processor name                                                                  |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorSpeed                | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required processor speed                                                                 |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorArchitecture         | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required processor architecture                                                          |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorType                 | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required processor type                                                                  |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorPropertyName         | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required processor property                                                              |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorPropertyValue        | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required processor property value                                                        |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processorInternalMemorySize   | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required internal device memory                                                          |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | processors                    | List\ :math:`<`\ @Processor\ :math:`>`   | "{}"                | Required processors (check :numref:`java_processor_constraints` for Processor details)   |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | memorySize                    | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required memory size in GBs                                                              |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | memoryType                    | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required memory type (SRAM, DRAM, etc.)                                                  |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | storageSize                   | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required storage size in GBs                                                             |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | storageType                   | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required storage type (HDD, SSD, etc.)                                                   |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | operatingSystemType           | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required operating system type (Windows, MacOS, Linux, etc.)                             |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | operatingSystemDistribution   | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required operating system distribution (XP, Sierra, OpenSUSE, etc.)                      |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | operatingSystemVersion        | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required operating system version                                                        |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | wallClockLimit                | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Maximum wall clock time                                                                  |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | hostQueues                    | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required queues                                                                          |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+
    | appSoftware                   | :math:`<`\ string\ :math:`>`             | "[unassigned]"      | Required applications that must be available within the remote node for the task         |
    +-------------------------------+------------------------------------------+---------------------+------------------------------------------------------------------------------------------+

All constraints are defined with a simple value except the *HostQueues*
and *AppSoftware* constraints, which allow multiple values.

The *processors* constraint allows the users to define multiple
processors for a task execution. This constraint is specified as a list
of @Processor annotations that must be defined as shown in :numref:`java_processor_constraints`

.. table:: Arguments of the `@Processor` decorator
    :name: java_processor_constraints

    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | **Annotation**       | **Value type**                 | **Default value**   | **Description**                             |
    +======================+================================+=====================+=============================================+
    | processorType        | :math:`<`\ string\ :math:`>`   | "CPU"               | Required processor type (e.g. CPU or GPU)   |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | computingUnits       | :math:`<`\ string\ :math:`>`   | "1"                 | Required number of computing units          |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | name                 | :math:`<`\ string\ :math:`>`   | "[unassigned]"      | Required processor name                     |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | speed                | :math:`<`\ string\ :math:`>`   | "[unassigned]"      | Required processor speed                    |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | architecture         | :math:`<`\ string\ :math:`>`   | "[unassigned]"      | Required processor architecture             |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | propertyName         | :math:`<`\ string\ :math:`>`   | "[unassigned]"      | Required processor property                 |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | propertyValue        | :math:`<`\ string\ :math:`>`   | "[unassigned]"      | Required processor property value           |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+
    | internalMemorySize   | :math:`<`\ string\ :math:`>`   | "[unassigned]"      | Required internal device memory             |
    +----------------------+--------------------------------+---------------------+---------------------------------------------+

.. NOTE::

    *computingUnits* counts **cores** for a CPU processor, but whole
    **devices** for a GPU or FPGA processor (see :ref:`resources_file`).
