<!-- #include file="includes/header.asp" -->

<%
Dim query : query = Request.Form("query")
%>

<div class="container">
    <div class="row mb-4">
        <div class="col-12">
            <div class="card">
                <div class="card-header">
                    <h3>Search Confluence Documents</h3>
                </div>
                <div class="card-body">
                    <form id="searchForm">
                        <div class="row">
                            <div class="col-md-8">
                                <div class="form-group">
                                    <label for="searchQuery">Search Query:</label>
                                    <input type="text" id="searchQuery" name="query" class="form-control" placeholder="Enter search terms..." value="<%=query%>">
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="form-group">
                                    <label>&nbsp;</label>
                                    <button type="submit" class="btn btn-primary btn-block">
                                        <i class="fa fa-search"></i> Search
                                    </button>
                                </div>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>

    <div class="row" id="resultsSection" style="display: none;">
        <div class="col-12">
            <div class="card">
                <div class="card-header d-flex justify-content-between align-items-center">
                    <h3>Search Results</h3>
                    <div>
                        <button id="selectAllBtn" class="btn btn-sm btn-outline-primary">Select All</button>
                        <button id="deselectAllBtn" class="btn btn-sm btn-outline-secondary">Deselect All</button>
                        <button id="bulkEditTagsBtn" class="btn btn-sm btn-success" disabled>
                            <i class="fa fa-tags"></i> Edit Tags (Bulk)
                        </button>
                    </div>
                </div>
                <div class="card-body">
                    <div id="loadingIndicator" style="display: none;">
                        <div class="text-center">
                            <div class="spinner-border" role="status">
                                <span class="sr-only">Loading...</span>
                            </div>
                            <p>Searching documents...</p>
                        </div>
                    </div>
                    <table id="searchResultsTable" class="table table-striped table-bordered" style="width:100%">
                        <thead>
                            <tr>
                                <th width="50">
                                    <input type="checkbox" id="selectAllCheckbox">
                                </th>
                                <th>Title</th>
                                <th>Tags</th>
                                <th>Last Modified</th>
                                <th width="120">Actions</th>
                            </tr>
                        </thead>
                        <tbody></tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="confirmationModal" tabindex="-1" role="dialog" aria-labelledby="confirmationModalLabel" aria-hidden="true">
    <div class="modal-dialog" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="confirmationModalLabel">Confirm Action</h5>
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <div class="modal-body">
                <div class="d-flex align-items-center">
                    <i class="fa fa-exclamation-triangle text-warning mr-3" style="font-size: 1.5rem;"></i>
                    <div>
                        <p id="confirmationMessage" class="mb-0"></p>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Cancel</button>
                <button type="button" class="btn btn-danger" id="confirmActionBtn">Confirm</button>
            </div>
        </div>
    </div>
</div>

<div class="modal fade" id="tagEditModal" tabindex="-1" role="dialog" aria-labelledby="tagEditModalLabel" aria-hidden="true">
    <div class="modal-dialog modal-lg" role="document">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="tagEditModalLabel">Edit Tags</h5>
                <button type="button" class="close" data-dismiss="modal" aria-label="Close">
                    <span aria-hidden="true">&times;</span>
                </button>
            </div>
            <div class="modal-body">
                <div id="selectedDocuments" class="mb-3"></div>
                
                <div class="row">
                    <div class="col-md-6">
                        <h6>Add Tags</h6>
                        <div class="form-group">
                            <input type="text" id="newTags" class="form-control" placeholder="Enter tags separated by commas">
                            <small class="form-text text-muted">Enter new tags to add (separated by commas)</small>
                        </div>
                        <button type="button" id="addTagsBtn" class="btn btn-success btn-sm">
                            <i class="fa fa-plus"></i> Add Tags
                        </button>
                    </div>
                    <div class="col-md-6">
                        <h6>Remove Tags</h6>
                        <div id="existingTagsList" class="mb-3">
                            <!-- tags will populate here -->
                        </div>
                    </div>
                </div>
                
                <div class="mt-3">
                    <div id="tagOperationStatus"></div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>

<!-- #include file="includes/footer.asp" -->

<script src="/register/<%=AppRoot%>/assets/js/datatables.min.js"></script>

<script>
    const authorizationHeader = btoa("<%=CONFLUENCE_USERNAME%>:<%=CONFLUENCE_API_TOKEN%>");
    let searchResultsTable, nextLink, previousLink;
    let selectedDocuments = [];
    let confirmationCallback = null;

    $(document).ready(function() {
        searchResultsTable = $('#searchResultsTable').DataTable({
            "pageLength": 25,
            "lengthMenu": [[10, 25, 50, 100], [10, 25, 50, 100]],
            "order": [[1, "asc"]],
            "columnDefs": [
                { "orderable": false, "targets": [0, 4] }
            ]
        });

        $('#searchForm').on('submit', function(e) {
            e.preventDefault();
            performSearch();
        });

        $('#selectAllCheckbox').on('change', function() {
            const isChecked = $(this).is(':checked');
            $('.doc-checkbox').prop('checked', isChecked);
            updateSelectedDocuments();
        });

        $('#selectAllBtn').on('click', function() {
            $('.doc-checkbox').prop('checked', true);
            $('#selectAllCheckbox').prop('checked', true);
            updateSelectedDocuments();
        });

        $('#deselectAllBtn').on('click', function() {
            $('.doc-checkbox').prop('checked', false);
            $('#selectAllCheckbox').prop('checked', false);
            updateSelectedDocuments();
        });

        $('#bulkEditTagsBtn').on('click', function() {
            if (selectedDocuments.length > 0) {
                openTagEditModal(selectedDocuments);
            }
        });

        $('#addTagsBtn').on('click', function() {
            const newTags = $('#newTags').val().trim();
            if (newTags && selectedDocuments.length > 0) {
                addTagsToDocuments(selectedDocuments, newTags);
            }
        });

        $('#confirmActionBtn').on('click', function() {
            $('#confirmationModal').modal('hide');
            if (confirmationCallback) {
                confirmationCallback();
                confirmationCallback = null;
            }
        });
    });

    function performSearch() {
        const query = $('#searchQuery').val().trim();
        if (!query) {
            showToast('Please enter a search query', 'warning');
            return;
        }

        $('#loadingIndicator').show();
        $('#resultsSection').show();
        searchResultsTable.clear().draw();

        $.ajax({
            url: 'api/search.asp',
            method: 'POST',
            data: {
                query: query,
                authorizationHeader: authorizationHeader
            },
            dataType: 'json',
            success: function(response) {
                $('#loadingIndicator').hide();
                if (response && response.results) {
                    populateSearchResults(response.results);
                    nextLink = response._links && response._links.next ? response._links.next : null;
                    showToast(`Found ${response.results.length} documents`, 'success');
                } else {
                    showToast('No results found', 'info');
                }
            },
            error: function(xhr, status, error) {
                $('#loadingIndicator').hide();
                console.error('Search error:', error);
                showToast('Error performing search: ' + error, 'danger');
            }
        });
    }

    function populateSearchResults(results) {
        searchResultsTable.clear();
        
        results.forEach(function(item) {
            const content = item.content || item;
            const id = content.id;
            const title = content.title;
            const labels = content.metadata && content.metadata.labels ? 
                content.metadata.labels.results.map(label => label.name).join(', ') : 'No tags';
            const lastModified = content.version ? 
                new Date(content.version.when).toLocaleDateString() : 'Unknown';

            const row = [
                `<input type="checkbox" class="doc-checkbox" data-doc-id="${id}" data-doc-title="${title}">`,
                `<a href="${content._links.webui}" target="_blank">${title}</a>`,
                `<span class="tags-display" data-doc-id="${id}">${labels}</span>`,
                lastModified,
                `<button class="btn btn-sm btn-outline-primary edit-tags-btn" data-doc-id="${id}" data-doc-title="${title}">
                    <i class="fa fa-tags"></i> Edit Tags
                </button>`
            ];

            searchResultsTable.row.add(row);
        });

        searchResultsTable.draw();

        bindRowEvents();
    }

    function bindRowEvents() {
        $('.doc-checkbox').off('change').on('change', function() {
            updateSelectedDocuments();
        });

        $('.edit-tags-btn').off('click').on('click', function() {
            const docId = $(this).data('doc-id');
            const docTitle = $(this).data('doc-title');
            openTagEditModal([{id: docId, title: docTitle}]);
        });
    }

    function updateSelectedDocuments() {
        selectedDocuments = [];
        $('.doc-checkbox:checked').each(function() {
            selectedDocuments.push({
                id: $(this).data('doc-id'),
                title: $(this).data('doc-title')
            });
        });

        $('#bulkEditTagsBtn').prop('disabled', selectedDocuments.length === 0);
        
        const totalCheckboxes = $('.doc-checkbox').length;
        const checkedCheckboxes = $('.doc-checkbox:checked').length;
        
        if (checkedCheckboxes === 0) {
            $('#selectAllCheckbox').prop('indeterminate', false).prop('checked', false);
        } else if (checkedCheckboxes === totalCheckboxes) {
            $('#selectAllCheckbox').prop('indeterminate', false).prop('checked', true);
        } else {
            $('#selectAllCheckbox').prop('indeterminate', true);
        }
    }

    function openTagEditModal(documents) {
        selectedDocuments = documents;
        
        if (documents.length === 1) {
            $('#tagEditModalLabel').text(`Edit Tags - ${documents[0].title}`);
        } else {
            $('#tagEditModalLabel').text(`Edit Tags - ${documents.length} documents`);
        }

        let docListHtml = '<h6>Selected Documents:</h6><ul>';
        documents.forEach(function(doc) {
            docListHtml += `<li>${doc.title}</li>`;
        });
        docListHtml += '</ul>';
        $('#selectedDocuments').html(docListHtml);

        $('#newTags').val('');
        $('#tagOperationStatus').html('');

        loadExistingTags(documents);

        $('#tagEditModal').modal('show');
    }

    function loadExistingTags(documents) {
        $('#existingTagsList').html('<div class="spinner-border spinner-border-sm" role="status"></div> Loading existing tags...');

        if (documents.length > 0) {
            $.ajax({
                url: 'api/getTags.asp',
                method: 'POST',
                data: {
                    docid: documents[0].id,
                    authorizationHeader: authorizationHeader
                },
                dataType: 'json',
                success: function(response) {
                    displayExistingTags(response);
                },
                error: function(xhr, status, error) {
                    $('#existingTagsList').html('<div class="text-danger">Error loading tags</div>');
                }
            });
        }
    }

    function displayExistingTags(tagData) {
        let tagsHtml = '';
        
        if (tagData && tagData.results && tagData.results.length > 0) {
            tagData.results.forEach(function(tag) {
                tagsHtml += `
                    <div class="badge badge-secondary mr-1 mb-1">
                        ${tag.name}
                        <button type="button" class="btn btn-link btn-sm p-0 ml-1 remove-tag-btn" 
                                data-tag-name="${tag.name}" title="Remove tag">
                            <i class="fa fa-times text-white"></i>
                        </button>
                    </div>
                `;
            });
        } else {
            tagsHtml = '<p class="text-muted">No existing tags</p>';
        }

        $('#existingTagsList').html(tagsHtml);

        $('.remove-tag-btn').on('click', function() {
            const tagName = $(this).data('tag-name');
            removeTagFromDocuments(selectedDocuments, tagName);
        });
    }

    function addTagsToDocuments(documents, tagsString) {
        const tags = tagsString.split(',').map(tag => tag.trim()).filter(tag => tag);
        
        if (tags.length === 0) {
            showToast('Please enter valid tags', 'warning');
            return;
        }

        $('#tagOperationStatus').html('<div class="spinner-border spinner-border-sm" role="status"></div> Adding tags...');

        let completedRequests = 0;
        let errors = [];

        documents.forEach(function(doc) {
            $.ajax({
                url: 'api/addTags.asp',
                method: 'POST',
                data: {
                    docid: doc.id,
                    tags: tags.join(','),
                    authorizationHeader: authorizationHeader
                },
                success: function(response) {
                    completedRequests++;
                    checkAddTagsCompletion(completedRequests, documents.length, errors);
                },
                error: function(xhr, status, error) {
                    completedRequests++;
                    errors.push(`${doc.title}: ${error}`);
                    checkAddTagsCompletion(completedRequests, documents.length, errors);
                }
            });
        });
    }

    function checkAddTagsCompletion(completed, total, errors) {
        if (completed === total) {
            $('#newTags').val('');
            if (errors.length === 0) {
                $('#tagOperationStatus').html('<div class="alert alert-success">Tags added successfully!</div>');
                showToast('Tags added successfully', 'success');
                setTimeout(function() {
                    performSearch();
                }, 1000);
            } else {
                $('#tagOperationStatus').html(`<div class="alert alert-warning">Completed with errors:<br>${errors.join('<br>')}</div>`);
                showToast('Tags added with some errors', 'warning');
            }
            loadExistingTags(selectedDocuments);
        }
    }

    function removeTagFromDocuments(documents, tagName) {
        showConfirmation(
            `Remove tag "${tagName}" from ${documents.length} document(s)?`,
            function() {
                $('#tagOperationStatus').html('<div class="spinner-border spinner-border-sm" role="status"></div> Removing tag...');

                let completedRequests = 0;
                let errors = [];

                documents.forEach(function(doc) {
                    $.ajax({
                        url: 'api/removeTags.asp',
                        method: 'POST',
                        data: {
                            docid: doc.id,
                            tags: tagName,
                            authorizationHeader: authorizationHeader
                        },
                        success: function(response) {
                            completedRequests++;
                            checkRemoveTagsCompletion(completedRequests, documents.length, errors, tagName);
                        },
                        error: function(xhr, status, error) {
                            completedRequests++;
                            errors.push(`${doc.title}: ${error}`);
                            checkRemoveTagsCompletion(completedRequests, documents.length, errors, tagName);
                        }
                    });
                });
            }
        );
    }

    function checkRemoveTagsCompletion(completed, total, errors, tagName) {
        if (completed === total) {
            if (errors.length === 0) {
                $('#tagOperationStatus').html(`<div class="alert alert-success">Tag "${tagName}" removed successfully!</div>`);
                showToast('Tag removed successfully', 'success');
                setTimeout(function() {
                    performSearch();
                }, 1000);
            } else {
                $('#tagOperationStatus').html(`<div class="alert alert-warning">Completed with errors:<br>${errors.join('<br>')}</div>`);
                showToast('Tag removed with some errors', 'warning');
            }
            loadExistingTags(selectedDocuments);
        }
    }

    function showToast(message, type) {
        if (typeof showToastMessage === 'function') {
            showToastMessage(message, type);
        } else if (typeof addToastMsg === 'function') {
            const success = type === 'success' || type === 'info';
            addToastMsg(message, success);
        } else {
            console.log(`${type.toUpperCase()}: ${message}`);
            alert(message);
        }
    }

    function showConfirmation(message, callback) {
        confirmationCallback = callback;
        $('#confirmationMessage').text(message);
        $('#confirmationModal').modal('show');
    }
</script>
</body>
</html>