---
description: >-
  Write dumps to and load them from Amazon S3 and S3-compatible object storage, such as MinIO, with the s3 options of the utilities.
---

# Amazon S3 and S3-Compatible Storage

<!--
  SYNCED: this page is maintained in mariadb-corporation/mariadb-shell, under docs-ref/content/,
  and copied one way into mariadb-docs (tools/community/mariadb-shell/).
  Make every change in mariadb-corporation/mariadb-shell. A change made in mariadb-docs or in the
  GitBook editor is overwritten by the next sync.
-->

<!-- help: Remote Storage > AWS S3 Object Storage Options .. Description -->

* `s3BucketName`: string (default: not set) - Name of the AWS S3 bucket to use. The bucket must already exist.
* `s3CredentialsFile`: string (default: not set) - Use the specified AWS `credentials` file.
* `s3ConfigFile`: string (default: not set) - Use the specified AWS `config` file.
* `s3Profile`: string (default: not set) - Use the specified AWS profile.
* `s3Region`: string (default: not set) - Use the specified AWS region.
* `s3EndpointOverride`: string (default: not set) - Use the specified AWS S3 API endpoint instead of the default one.

If the `s3BucketName` option is used, the specified AWS S3 bucket is used as the file storage. Connection is established using default local AWS configuration paths and profiles, unless overridden. The directory structure is simulated within the object name.

The `s3CredentialsFile`, `s3ConfigFile`, `s3Profile`, `s3Region` and `s3EndpointOverride` options cannot be used if the `s3BucketName` option is not set or set to an empty string.

All failed connections to AWS S3 are retried three times, with a 1 second delay between retries. If a failure occurs 10 minutes after the connection was created, the delay is changed to an exponential back-off strategy:

* first delay: 3-6 seconds
* second delay: 18-36 seconds
* third delay: 40-80 seconds

<!-- /help -->

For example:

```python
util.dump_instance("prod/2026-10-05", {
    "s3BucketName": "acme-db-backups",
    "s3Profile": "backup",
    "s3Region": "eu-central-1",
})
```

For an S3-compatible service, such as MinIO or the object storage of another cloud provider, set `s3EndpointOverride` to the service's endpoint:

```python
util.dump_instance("prod/2026-10-05", {
    "s3BucketName": "db-backups",
    "s3EndpointOverride": "https://minio.example.com:9000",
})
```

## Where S3 Settings Come From

<!-- help: Remote Storage > Handling of the AWS settings -->

The AWS options are evaluated in the order of precedence, the first available value is used.

1. Name of the AWS profile:
* the `s3Profile` option
* the `AWS_PROFILE` environment variable
* the `AWS_DEFAULT_PROFILE` environment variable
* the default value of `default`
2. Location of the `credentials` file:
* the `s3CredentialsFile` option
* the `AWS_SHARED_CREDENTIALS_FILE` environment variable
* the default value of `~/.aws/credentials`
3. Location of the `config` file:
* the `s3ConfigFile` option
* the `AWS_CONFIG_FILE` environment variable
* the default value of `~/.aws/config`
4. Name of the AWS region:
* the `s3Region` option
* the `AWS_REGION` environment variable
* the `AWS_DEFAULT_REGION` environment variable
* the `region` setting from the `config` file for the specified profile
* the default value of `us-east-1`
5. URI of AWS S3 API endpoint
* the `s3EndpointOverride` option
* the default value of `https://<s3BucketName>.s3.<region>.amazonaws.com`

The AWS credentials are fetched from the following providers, in the order of precedence:

1. Environment variables:
* `AWS_ACCESS_KEY_ID`
* `AWS_SECRET_ACCESS_KEY`
* `AWS_SESSION_TOKEN`
2. Assuming a role
3. Settings from the `credentials` file for the specified profile:
* `aws_access_key_id`
* `aws_secret_access_key`
* `aws_session_token`
4. Process specified by the `credential_process` setting from the `config` file for the specified profile
5. Settings from the `config` file for the specified profile:
* `aws_access_key_id`
* `aws_secret_access_key`
* `aws_session_token`
6. Amazon Elastic Container Service (Amazon ECS) credentials
7. Amazon Instance Metadata Service (Amazon IMDS) credentials

The items specified above correspond to the following credentials:

* the AWS access key
* the secret key associated with the AWS access key
* the AWS session token for the temporary security credentials

Role is assumed using the following settings from the AWS `config` file:

* `credential_source`
* `duration_seconds`
* `external_id`
* `role_arn`
* `role_session_name`
* `source_profile`

The multi-factor authentication is not supported. For more information on assuming a role, please consult the AWS documentation.

The process/command line specified by the `credential_process` setting must write a JSON object to the standard output in the following form:

```text
{
  "Version": 1,
  "AccessKeyId": "AWS access key",
  "SecretAccessKey": "secret key associated with the AWS access key",
  "SessionToken": "temporary AWS session token, optional",
  "Expiration": "RFC3339 timestamp, optional"
}
```

The Amazon ECS credentials are fetched from a URI specified by an environment variable `AWS_CONTAINER_CREDENTIALS_RELATIVE_URI` (its value is appended to '`http://169.254.170.2`'). If this environment variable is not set, the value of `AWS_CONTAINER_CREDENTIALS_FULL_URI` environment variable is used instead. If neither of these environment variables are set, ECS credentials are not used.

The request may optionally be sent with an 'Authorization' header. If the `AWS_CONTAINER_AUTHORIZATION_TOKEN_FILE` environment variable is set, its value should specify an absolute file path to a file that contains the authorization token. Alternatively, the `AWS_CONTAINER_AUTHORIZATION_TOKEN` environment variable should be used to explicitly specify that authorization token. If neither of these environment variables are set, the 'Authorization' header is not sent with the request.

The reply is expected to be a JSON object in the following form:

```text
{
  "AccessKeyId": "AWS access key",
  "SecretAccessKey": "secret key associated with the AWS access key",
  "Token": "temporary AWS session token",
  "Expiration": "RFC3339 timestamp"
}
```

The Amazon IMDS credential provider is configured using the following environment variables:

* `AWS_EC2_METADATA_DISABLED`
* `AWS_EC2_METADATA_SERVICE_ENDPOINT`
* `AWS_EC2_METADATA_SERVICE_ENDPOINT_MODE`
* `AWS_EC2_METADATA_V1_DISABLED`
* `AWS_METADATA_SERVICE_TIMEOUT`
* `AWS_METADATA_SERVICE_NUM_ATTEMPTS`

and the following settings from the AWS `config` file:

* `ec2_metadata_service_endpoint`
* `ec2_metadata_service_endpoint_mode`
* `ec2_metadata_v1_disabled`
* `metadata_service_timeout`
* `metadata_service_num_attempts`

For more information on IMDS, please consult the AWS documentation.

The **Expiration** value, if given, specifies when the credentials are going to expire, they will be automatically refreshed before this happens.

The following credential handling rules apply:

* If the `s3Profile` option is set to a non-empty string, the environment variables are not used as a potential credential provider.
* If either an access key or a secret key is available in a potential credential provider, it is selected as the credential provider.
* If either the access key or the secret key is missing in the selected credential provider, an exception is thrown.
* If the session token is missing in the selected credential provider, or if it is set to an empty string, it is not used to authenticate the user.

<!-- /help -->

The credential environment variables are skipped when `s3Profile` is set. If the selected provider has only one of the access key and the secret key, the operation fails.

<sub>_This page is licensed: GPLv2_</sub>

{% @marketo/form formId="4316" %}
