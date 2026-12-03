.. tab-set::

    .. tab-item:: 24.04

        **Ubuntu 24.04** dependencies installation commands:

        .. literalinclude:: ./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_24_04.sh
            :language: bash

        :download:`this example script <./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_24_04.sh>`

        .. NOTE::

            Ubuntu 24.04 implements `PEP 668 <https://peps.python.org/pep-0668/>`_,
            which prevents ``pip`` from installing packages into the system
            Python. Please, use a virtual environment (e.g. ``python3 -m venv``
            or ``conda``) or add the ``--break-system-packages`` flag when
            installing Python packages with ``pip``.

    .. tab-item:: 22.04

        **Ubuntu 22.04** dependencies installation commands:

        .. literalinclude:: ./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_22_04.sh
            :language: bash

        :download:`this example script <./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_22_04.sh>`

    .. tab-item:: 20.04

        **Ubuntu 20.04** dependencies installation commands:

        .. literalinclude:: ./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_20_04.sh
            :language: bash

        :download:`this example script <./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_20_04.sh>`

        .. WARNING::

            Ubuntu 20.04 reached its End of Life in April 2025 (Extended
            Security Maintenance until April 2030). Please, consider using
            Ubuntu 24.04 or 22.04 for new installations.

    .. tab-item:: 18.04

        **Ubuntu 18.04** dependencies installation commands:

        .. literalinclude:: ./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_18_04.sh
            :language: bash

        :download:`this example script <./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_18_04.sh>`

        .. WARNING::

            Ubuntu 18.04 reached its End of Life in May 2023 (Extended
            Security Maintenance until April 2028). Please, consider using
            Ubuntu 24.04 or 22.04 for new installations.

    .. tab-item:: 16.04

        **Ubuntu 16.04** dependencies installation commands:

        .. literalinclude:: ./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_16_04.sh
            :language: bash

        :download:`this example script <./01_PC/01_Linux/01_Ubuntu/COMPSs_deps_Ubuntu_16_04.sh>`

        .. WARNING::

            Ubuntu 16.04 reached its End of Life in April 2021. Please, consider
            using Ubuntu 24.04 or 22.04 for new installations.

    .. tab-item:: Other

        .. include:: ./03_General/03_version_email_inc.rst
