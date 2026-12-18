Programming Model
*****************

This section is the reference for the PyCOMPSs programming model: the
decorators that mark up tasks and their parameters, and the API calls
that steer and synchronize an execution.

Newcomers should start with the :ref:`PyCOMPSs in a Nutshell
<Sections/02_App_Development/02_Python/00_PyCOMPSs_Nutshell:PyCOMPSs in a Nutshell>`
page for the conceptual overview, or with the
:ref:`Quickstart <Sections/00_Quickstart:Write your first app>` if they
prefer a hands-on first application. A sensible reading path through
this reference is to begin with the ``@task`` decorator (task
selection, task parameters and task return), continue with the API
calls, and then read the remaining decorators as needed.

The programming model for Python is structured in the following sections:

.. grid:: 1 1 2 2
    :gutter: 2

    .. grid-item-card:: Decorators
        :link: 01_Programming_model/01_Decorators
        :link-type: doc
        :text-align: center

        :material-twotone:`alternate_email;3em;sd-text-success`

    .. grid-item-card:: API
        :link: 01_Programming_model/02_API
        :link-type: doc
        :text-align: center

        :material-twotone:`api;3em;sd-text-success`


.. raw:: html

   <iframe src="https://compss.bsc.es/repo/documents/COMPSs_Cheat_Sheet_Advanced_Features_v3.4.pdf" width="100%" height="600px">
       This web browser does not support PDF visualization.
       You can <a href="https://compss.bsc.es/repo/documents/COMPSs_Cheat_Sheet_Advanced_Features_v3.4.pdf" target="_blank">download the pdf here</a>.
   </iframe>


.. toctree::
    :hidden:
    :maxdepth: 4
    :caption: Table of Contents

    01_Programming_model/01_Decorators
    01_Programming_model/02_API
    01_Programming_model/03_Failures_and_exceptions
