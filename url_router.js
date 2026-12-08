function buildQueryString(querystring) {
    const parts = [];

    Object.keys(querystring).forEach(function (key) {
        const entry = querystring[key];
        const values = entry.multiValue ? entry.multiValue : [entry];

        values.forEach(function (v) {
            parts.push(v.value === '' ? key : key + '=' + v.value);
        });
    });

    return parts.length > 0 ? '?' + parts.join('&') : '';
}

async function handler(event) {
    const request = event.request;
    const uri = request.uri;
    const host = request.headers.host.value;

    if (host !== 'noiseoverip.com') {
        return {
            statusCode: 403,
            statusDescription: "Forbidden"
        };
    }

    if (uri.endsWith('/')) {
        request.uri += 'index.html';
    } else if (!(uri.split('/').slice(-1)[0].includes('.'))) {
        return {
            statusCode: 301,
            statusDescription: 'Moved Permanently',
            headers: {
                location: { value: 'https://' + host + uri + '/' + buildQueryString(request.querystring) }
            }
        };
    }

    return request;
}
