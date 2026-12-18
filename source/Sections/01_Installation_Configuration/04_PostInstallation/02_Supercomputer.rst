.. _post_install_for_supercomputer:

Supercomputer
^^^^^^^^^^^^^

To check that COMPSs Framework has been successfully installed you may
run:

.. code-block:: console

     $ # Check the COMPSs version
     $ enqueue_compss -v
     COMPSs version <version>

For queue system executions, COMPSs provides several prebuild queue
scripts than can be accessible through the *enqueue\_compss* command.
Users can check the available options by running:


.. code-block:: console

    $ enqueue_compss -h

    Usage: /opt/COMPSs/Runtime/scripts/user/enqueue_compss [queue_system_options] [COMPSs_options] application_name application_arguments

    * Options:

.. literalinclude:: ../../04_Ecosystem/09_CLI/enqueue_compss_args.txt


If none of the pre-built queue configurations adapts to your
infrastructure (LSF, PBS, SLURM, etc.) please check the :ref:`Sections/01_Installation_Configuration/03_Configuration/02_Supercomputer:Configuration`
Section or contact the COMPSs team at support-compss@bsc.es to find out a solution.
